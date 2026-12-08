'use strict';

const flowForm = $('flow-form');
const flowSteps = [
  ['titulo', 'Gerar títulos'],
  ['boleto', 'Emissão de títulos'],
  ['nota', 'Emissão de nota fiscal mensal'],
  ['site', 'Publicar NFS-e'],
  ['remessa', 'Gerar remessas Sicoob']
];

let activeTask = null;
let flowAction = null;
let flowError = '';
const descriptionOverrides = new Map();
const todayParts = new Intl.DateTimeFormat('en-CA', {
  timeZone: 'America/Sao_Paulo', year: 'numeric', month: 'numeric', day: 'numeric'
});

function flowFeedback(message, tone = '') {
  $('flow-feedback').textContent = message;
  $('flow-feedback').dataset.tone = tone;
}

function suggestedMonth(now = new Date()) {
  const parts = Object.fromEntries(todayParts.formatToParts(now).map(part => [part.type, Number(part.value)]));
  const month = parts.month + (parts.day > 20 ? 1 : 0);
  return String(month === 13 ? 1 : month).padStart(2, '0') + '/' + (parts.year + (month === 13 ? 1 : 0));
}

function selectedGroups() {
  return new FormData(flowForm).getAll('group').filter(id => Object.hasOwn(billingGroups, id));
}

function fiscalModels(groups, date) {
  const sources = [...new Set(groups.map(id => billingGroups[id]).filter(group => group.fiscal).map(group => group.company))];
  return Object.fromEntries(sources.map(code => {
    const profile = companies[code].fiscal;
    return [code, { date, description: profile, text: (descriptionOverrides.get(code) ?? serviceText(profile, date)).trim() }];
  }));
}

function renderFiscalModels() {
  const groups = selectedGroups();
  const models = Object.entries(fiscalModels(groups, flowForm.elements.date.value.trim()));
  $('flow-models').innerHTML = models.length ? '<p>Os modelos usam o mês da emissão. Revise o texto se precisar ajustar.</p>' +
    models.map(([issuer, model]) => '<label>Discriminação da NFS-e · ' + esc(companies[issuer].name) +
      '<textarea data-issuer="' + esc(issuer) + '" rows="2">' + esc(model.text) + '</textarea></label>').join('') :
    groups.length ? '<p>O grupo de pessoa física segue sem emissão de NFS-e.</p>' : '';
}

function captureFlowSettings() {
  const groups = selectedGroups();
  const issuers = [...new Set(groups.map(id => billingGroups[id].company))];
  const { month, date, fine, interest, message } = Object.fromEntries(new FormData(flowForm));
  if (!groups.length || !month.trim()) return { prompt: 'Selecione os grupos para ver a prévia do mês.' };
  if (!/^(0[1-9]|1[0-2])\/20\d{2}$/.test(month.trim())) return { error: 'Informe o mês no formato MM/AAAA.' };
  if (!dateValid(date.trim())) return { error: 'Confira a data de emissão em Opções de emissão.' };
  if (!Number.isFinite(decimal(fine.trim())) || !Number.isFinite(decimal(interest.trim()))) {
    return { error: 'Confira a multa e a mora em Opções de emissão.' };
  }
  const fiscalByIssuer = fiscalModels(groups, date.trim());
  if (Object.values(fiscalByIssuer).some(model => !model.text)) return { error: 'Confira a discriminação da NFS-e em Opções de emissão.' };
  return {
    scope: { company: issuers[0], issuers, groups, month: month.trim(), date: date.trim(), person: 'todos', due: 'todos', includeFirst: true },
    charge: { fine: fine.trim(), interest: interest.trim(), message1: message.trim(), message2: '', message3: '' },
    fiscalByIssuer
  };
}

function refreshFlowPreview() {
  if (batch) return;
  const result = captureFlowSettings();
  preview = result.scope ? previewGroups(result.scope) : null;
  render();
}

function mergeFlowForm(config) {
  const groupIds = config.groups ?? (config.company === 'sistemas' && config.person === 'F' ? ['sistemas-pf'] : [config.company]);
  flowForm.querySelectorAll('[name="group"]').forEach(field => { field.checked = groupIds.includes(field.value); });
  setField(flowForm, 'month', config.month || suggestedMonth());
  setField(flowForm, 'date', config.date ?? brDate.format(new Date()));
  renderFiscalModels();
}

function approvedModel(issuer) {
  const approved = batch.guidedOptions;
  if (approved.fiscalByIssuer?.[issuer]) return approved.fiscalByIssuer[issuer];
  if (issuerCodes().length === 1 && approved.fiscal) return approved.fiscal;
  const profile = companies[issuer].fiscal;
  return batch.fiscalDefaultsByIssuer?.[issuer] ?? {
    date: batch.settings.date, description: profile, text: serviceText(profile, batch.settings.date)
  };
}

function flowJobs() {
  if (!batch) return [];
  const data = generated();
  const ready = documentList().filter(doc => doc.key === 'siteNota' && doc.ready);
  const pdfs = data.filter(row => row.boleto === 'pronto' && row.banco === 'pendente');
  const bills = data.filter(row => row.boleto === 'pendente');
  const recoverBills = data.filter(row => row.boleto === 'pdfPendente');
  const notes = data.filter(row => row.nota === 'pendente');
  const recoverNotes = data.filter(row => row.nota === 'pdfPendente');
  const publishable = ready.filter(doc => doc.row[doc.key] === 'pendente');
  const recoverSite = ready.filter(doc => doc.row[doc.key] === 'envioPendente');
  return [
    {
      key: 'titulo', open: rows().some(row => row.titulo === 'apto'), title: 'Gerando títulos',
      detail: 'Gravando os títulos aptos da empresa e do mês selecionados.', run: generatePendingTitles
    },
    {
      key: 'boleto', open: bills.length, title: 'Emitindo boletos em PDF',
      detail: 'Reservando os nossos números e gerando os PDFs dentro do SAC.',
      run: () => processBillRows(bills, batch.guidedOptions.charge)
    },
    {
      key: 'boleto', open: recoverBills.length, title: 'Recuperando PDFs dos boletos',
      detail: 'O SAC reaproveita os nossos números já reservados.',
      run: () => processBillRows(recoverBills, null, true)
    },
    {
      key: 'nota', open: notes.length, title: 'Emitindo as NFS-e',
      detail: 'Usando o texto e a sequência fiscal de cada empresa.',
      run: () => {
        for (const issuer of issuerCodes()) {
          const eligible = notes.filter(row => rowIssuer(row) === issuer);
          if (eligible.length) processNoteRows(eligible, approvedModel(issuer));
        }
      }
    },
    {
      key: 'nota', open: recoverNotes.length, title: 'Recuperando PDFs das NFS-e',
      detail: 'O SAC recupera o PDF pelo XML da nota já autorizada.',
      run: () => processNoteRows(recoverNotes, null, true)
    },
    {
      key: 'site', open: publishable.length, title: 'Publicando as NFS-e',
      detail: 'Enviando ao site as notas autorizadas com PDF pronto.',
      run: () => publishDocumentRows(publishable)
    },
    {
      key: 'site', open: recoverSite.length, title: 'Retomando envios ao site',
      detail: 'Reprocessando os arquivos que ainda aguardam confirmação.',
      run: () => publishDocumentRows(recoverSite, true)
    },
    {
      key: 'remessa', open: pdfs.length, title: 'Preparando remessas Sicoob',
      detail: 'Gerando os arquivos por empresa e conta para o envio manual pelo Sicoobnet.',
      run: () => {
        for (const account of Object.keys(accounts())) {
          const selected = pdfs.filter(row => row.account === account);
          if (selected.length) createRemittance(selected, account, $('bank-folder').value.trim() || 'Pasta de simulação');
        }
      }
    }
  ].filter(job => job.open);
}

function proceedFlow() {
  activeTask = flowJobs()[0] ?? null;
  render();
  if (!activeTask) return;
  setTimeout(() => {
    try {
      activeTask.run();
      persist();
      proceedFlow();
    } catch (error) {
      flowError = 'A simulação foi pausada. Revise os dados do lote antes de retomar.';
      activeTask = null;
      persist();
      render();
      console.error(error);
    }
  }, 620);
}

function startFlow(event) {
  event.preventDefault();
  if (batch || activeTask) return;
  const input = captureFlowSettings();
  if (!input.scope || !preview?.rows.some(row => row.titulo === 'apto')) return;
  startBatch();
  batch.guidedOptions = { charge: input.charge, fiscalByIssuer: input.fiscalByIssuer };
  persist();
  proceedFlow();
  $('work-title').focus({ preventScroll: true });
}

function resumeFlow() {
  flowError = '';
  if (batch.guidedOptions) {
    proceedFlow();
    return;
  }
  showDialog('Retomar faturamento', '<p>Autorize a emissão e a publicação das NFS-e pendentes deste lote.</p>', 'Retomar', () => {
    batch.guidedOptions = {
      charge: batch.billDefaults ?? { fine: '0,00', interest: '0,00', message1: billForm.elements.message1.value, message2: '', message3: '' }
    };
    persist();
    proceedFlow();
  });
}

function issueItems() {
  return rows().flatMap(row => [
    ...(row.titulo === 'bloqueado' ? [{ row, kind: 'conta', detail: 'Conta de cobrança inválida' }] : []),
    ...(row.banco === 'rejeitado' ? [{ row, kind: 'rejeicao', detail: 'Registro rejeitado pelo banco · endereço incompleto' }] : [])
  ]);
}

function renderIssueList(issues) {
  return !issues.length ? '' : '<ul class="flow-list" aria-label="Pendências do lote">' + issues.map(({ row, kind, detail }) =>
    '<li><div><strong>' + esc(row.name) + '</strong><small>' + esc(detail) + '</small></div>' +
    '<button type="button" data-fix="' + kind + '" data-client="' + row.client + '" aria-label="' +
    esc('Simular correção de ' + row.name) + '">Simular correção</button></li>').join('') + '</ul>';
}

function flowView() {
  const issues = issueItems();
  if (activeTask) return { tone: 'ativo', label: 'Em processamento', title: activeTask.title, text: activeTask.detail };
  if (flowError) return { tone: 'espera', label: 'Ação necessária', title: 'Processamento pausado',
    text: flowError, action: ['Retomar processamento', resumeFlow] };
  if (flowJobs().length) return {
    tone: 'espera', label: 'Faturamento em andamento', title: 'Pronto para retomar',
    text: 'O SAC continua a partir dos documentos pendentes.', extra: renderIssueList(issues),
    action: ['Retomar processamento', resumeFlow]
  };
  const unsent = batch.remittances.filter(remittance => remittance.status === 'Gerada');
  const awaiting = batch.remittances.filter(remittance => remittance.status === 'Enviada');
  if (unsent.length) return {
    tone: 'feito', label: 'Processamento automático concluído', title: 'Remessas prontas para envio',
    text: 'Os arquivos foram separados por empresa e conta. A transmissão e a conferência do retorno são feitas manualmente pelo operador.',
    extra: '<ul class="flow-list" aria-label="Remessas geradas">' + unsent.map(remittance =>
      '<li><div><strong>' + esc(remittance.file) + '</strong><small>' + esc(accountName(remittance.account)) + ' · ' +
      esc(count(remittance.items.length, 'título', 'títulos')) + '</small></div><button type="button" data-original="' +
      esc(remittance.id) + '">Ver arquivo de exemplo</button></li>').join('') + '</ul>' + renderIssueList(issues),
    action: ['Abrir Cobrança Sicoob', () => openDetailed('sicoob')]
  };
  if (awaiting.length) return {
    tone: 'espera', label: 'Envio bancário manual', title: 'Aguardando retorno do Sicoob',
    text: 'Quando o retorno estiver disponível, use Cobrança Sicoob para conferir os aceites e as rejeições.',
    extra: renderIssueList(issues),
    action: ['Abrir Cobrança Sicoob', () => openDetailed('sicoob')]
  };
  const readyBills = documentList().filter(doc => doc.key === 'siteBoleto' && doc.ready && doc.row[doc.key] !== 'publicado');
  if (readyBills.length) return {
    tone: 'feito', label: 'Registro bancário conferido', title: 'Boletos liberados para o site',
    text: count(readyBills.length, 'boleto registrado pode ser publicado.', 'boletos registrados podem ser publicados.'),
    extra: renderIssueList(issues),
    action: ['Abrir Enviar para o site', () => openDetailed('site')]
  };
  if (issues.length) return {
    tone: 'espera', label: 'Sua ação', title: 'Faturamento com pendências',
    text: 'Os documentos liberados foram publicados. Corrija os casos abaixo e retome somente os pendentes.',
    extra: renderIssueList(issues)
  };
  return { tone: 'feito', label: 'Processamento concluído', title: 'Faturamento concluído',
    text: 'Todos os documentos previstos neste lote foram publicados.' };
}

function renderTracker() {
  const data = generated();
  const processed = rows();
  const bills = data.filter(row => row.boleto === 'pronto').length;
  const expectedNotes = data.filter(row => row.fiscal).length;
  const notes = data.filter(row => row.nota === 'pronta').length;
  const docs = documentList();
  const fiscalPublished = docs.filter(doc => doc.key === 'siteNota' && doc.row[doc.key] === 'publicado').length;
  const remittances = batch?.remittances ?? [];
  const state = {
    titulo: [data.length > 0 && data.length === processed.length, data.length ? count(data.length, 'gerado', 'gerados') : '', processed.some(row => row.titulo === 'bloqueado')],
    boleto: [data.length > 0 && bills === data.length, bills ? count(bills, 'PDF', 'PDFs') : '', false],
    nota: [data.length > 0 && notes === expectedNotes, data.length && !expectedNotes ? 'Sem notas no lote' : notes ? count(notes, 'pronta', 'prontas') : '', false],
    site: [data.length > 0 && fiscalPublished === expectedNotes, data.length && !expectedNotes ? 'Sem notas no lote' :
      fiscalPublished ? count(fiscalPublished, 'publicada', 'publicadas') : '', false],
    remessa: [data.length > 0 && data.every(row => row.lastRemittance && row.banco !== 'pendente'),
      remittances.length ? count(remittances.length, 'arquivo', 'arquivos') : '', false]
  };
  const completed = Object.values(state).filter(item => item[0]).length;
  $('tracker-count').textContent = completed + ' de ' + flowSteps.length + ' concluídas';
  $('tracker-fill').style.width = (completed / flowSteps.length) * 100 + '%';
  $('tracker-fill').parentElement.setAttribute('aria-valuenow', completed);
  $('tracker-steps').innerHTML = flowSteps.map(([id, name]) => {
    const [finished, detail, waiting] = state[id];
    const active = activeTask?.key === id;
    const tone = active ? 'active' : finished ? 'done' : waiting ? 'waiting' : 'pending';
    const label = active ? 'Em andamento' : detail || (finished ? 'Concluída' : waiting ? 'Aguardando' : 'A iniciar');
    const glyph = active ? '•' : finished ? '✓' : waiting ? '!' : '·';
    return '<li class="tracker-step" data-state="' + tone + '"' + (active ? ' aria-current="step"' : '') +
      '><span class="dot" aria-hidden="true">' + glyph + '</span><strong>' + esc(name) + '</strong><small>' + esc(label) + '</small></li>';
  }).join('');
}

function renderGuided() {
  const draft = !batch;
  $('flow-setup').hidden = !draft;
  $('flow-work').hidden = draft;
  $('guided-example').disabled = !!activeTask;
  $('open-details').disabled = !!activeTask;
  $('flow-subtitle').textContent = draft ? 'Selecione os grupos que deseja faturar. O SAC sugere o mês e prepara os documentos do lote.' :
    scopeName() + ' · Vencimento ' + batch.settings.month + ' · Emissão ' + batch.settings.date;
  if (draft) {
    const input = captureFlowSettings();
    const list = preview?.rows ?? [];
    const ready = list.filter(row => row.titulo === 'apto');
    const blocked = list.length - ready.length;
    const defaultMonth = suggestedMonth();
    $('month-suggestion').textContent = flowForm.elements.month.value.trim() === defaultMonth ?
      'Sugestão editável. Após o dia 20, o SAC sugere o mês seguinte.' : 'Mês sugerido pelo SAC: ' + defaultMonth + '.';
    const allSelected = selectedGroups().length === Object.keys(billingGroups).length;
    $('flow-select-all').textContent = allSelected ? 'Limpar seleção' : 'Selecionar todos';
    $('start-flow').disabled = !ready.length || !input.scope;
    $('setup-titles').textContent = preview ? ready.length : '—';
    $('setup-amount').textContent = preview ? price(sum(ready)) : '—';
    $('setup-notes').textContent = preview ? ready.filter(row => row.fiscal).length : '—';
    if (input.error) flowFeedback(input.error, 'error');
    else if (input.prompt) flowFeedback(input.prompt);
    else if (!ready.length) flowFeedback('Nenhum título apto para os dados informados.', 'attention');
    else if (blocked) flowFeedback(count(blocked, 'título ficará pendente', 'títulos ficarão pendentes') + ' por conta de cobrança inválida.', 'attention');
    else flowFeedback('');
  } else {
    const view = flowView();
    $('work-banner').dataset.tone = view.tone;
    $('work-glyph').textContent = view.tone === 'ativo' ? '' : view.tone === 'feito' ? '✓' : '!';
    $('work-label').textContent = view.label;
    $('work-title').textContent = view.title;
    $('work-text').textContent = view.text;
    $('work-titles').textContent = generated().length;
    $('work-amount').textContent = price(sum(generated()));
    $('work-published').textContent = documentList().filter(doc => doc.row[doc.key] === 'publicado').length;
    $('work-extra').innerHTML = view.extra ?? '';
    $('work-actions').hidden = !view.action;
    $('work-action').textContent = view.action?.[0] ?? '';
    flowAction = view.action?.[1] ?? null;
  }
  renderTracker();
}

flowForm.addEventListener('input', event => {
  if (event.target.dataset.issuer) descriptionOverrides.set(event.target.dataset.issuer, event.target.value);
  if (event.target.name === 'group' || event.target.name === 'date') renderFiscalModels();
  refreshFlowPreview();
});
$('flow-select-all').addEventListener('click', () => {
  const mark = selectedGroups().length !== Object.keys(billingGroups).length;
  flowForm.querySelectorAll('[name="group"]').forEach(checkbox => { checkbox.checked = mark; });
  renderFiscalModels();
  refreshFlowPreview();
});
flowForm.addEventListener('submit', startFlow);
$('work-action').addEventListener('click', () => {
  flowAction?.();
  if (!$('guided').hidden) $('work-title').focus({ preventScroll: true });
});
$('work-extra').addEventListener('click', event => {
  const button = event.target.closest('button');
  if (!button || activeTask) return;
  if (button.dataset.original) {
    viewOriginal(batch.remittances.find(item => item.id === button.dataset.original));
    return;
  }
  const row = rows().find(item => item.client === Number(button.dataset.client));
  if (button.dataset.fix === 'conta' && row?.titulo === 'bloqueado') repairAccount(row);
  else if (button.dataset.fix === 'rejeicao' && row?.banco === 'rejeitado') repairRejection(row);
  persist();
  render();
  $('work-action').focus();
});

$('guided-example').addEventListener('click', () => {
  const start = () => {
    flowError = '';
    descriptionOverrides.clear();
    flowForm.reset();
    initializeExample();
    mergeFlowForm({ groups: Object.keys(billingGroups), month: suggestedMonth(), date: brDate.format(new Date()) });
    refreshFlowPreview();
    $('start-flow').focus();
  };
  if (batch) showDialog('Carregar exemplo', '<p>Reiniciar os dados fictícios desta sessão?</p>', 'Reiniciar', start);
  else start();
});
function openDetailed(target) {
  const setup = captureFlowSettings();
  if (!batch && setup.scope) loadTitleForm(preview?.settings ?? setup.scope);
  $('guided').hidden = true;
  $('detailed').hidden = false;
  selectTab(target ?? (batch ? 'estados' : 'titulos'), true);
}

$('open-details').addEventListener('click', () => openDetailed());
$('back-to-flow').addEventListener('click', () => {
  $('detailed').hidden = true;
  $('guided').hidden = false;
  if (!batch) {
    mergeFlowForm(preview?.settings ?? Object.fromEntries(new FormData(titleForm)));
    if (!preview) refreshFlowPreview();
  }
  render();
  $('open-details').focus();
});

$('work-title').tabIndex = -1;
document.addEventListener('faturamento:render', renderGuided);
mergeFlowForm(batch?.settings ?? { date: brDate.format(new Date()) });
renderGuided();
