'use strict';

const $ = id => document.getElementById(id);
const titleForm = $('title-form');
const billForm = $('bill-form');
const fiscalForm = $('fiscal-form');
const money = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' });
const brDate = new Intl.DateTimeFormat('pt-BR', { timeZone: 'America/Sao_Paulo' });
const storageKey = 'sac-faturamento-simulacao-v1';

const companies = {
  sistemas: { name: 'SIAC Sistemas', accounts: { A: 'Sicoob · 000012-3', B: 'Sicoob · 000025-5' }, fiscal: 'siac', sequence: 2000 },
  host: { name: 'SIAC Host', accounts: { 'HOST-A': 'Sicoob · 000036-4' }, fiscal: 'host', sequence: 3000 },
  services: { name: 'SIAC Services', accounts: { 'SERVICES-A': 'Sicoob · 000049-6' }, fiscal: 'siac', sequence: 4000, rpsJump: 2 }
};
const billingGroups = {
  sistemas: { company: 'sistemas', name: 'SIAC Sistemas · Pessoa jurídica', people: ['JGO', 'JOU'], fiscal: true },
  'sistemas-pf': { company: 'sistemas', name: 'SIAC Sistemas · Pessoa física', people: ['F'], fiscal: false },
  host: { company: 'host', name: 'SIAC Host', people: ['JGO', 'JOU', 'F'], fiscal: true },
  services: { company: 'services', name: 'SIAC Services', people: ['JGO', 'JOU', 'F'], fiscal: true }
};
const descriptions = {
  siac: 'LOCAÇÃO DE SISTEMAS',
  host: 'SERVIÇOS PRESTADOS COM TRATAMENTO DE DADOS',
  kontrol: 'MANUT/ALUGUEL SISTEMAS - EM EQUIP. INFORMÁTICA'
};
const fixtures = {
  sistemas: [
    { client: 381, name: 'Oficina Bambu', person: 'JGO', day: 5, total: 135000, service: 135000, account: 'A', fiscal: true },
    { client: 402, name: 'Atlas Papelaria', person: 'JGO', day: 10, total: 98000, service: 100000, account: 'A', fiscal: true, noteFailure: true },
    { client: 443, name: 'Via Ipê Serviços', person: 'JOU', day: 12, total: 74000, service: 74000, account: 'B', fiscal: false },
    { client: 496, name: 'Mercado Cedro', person: 'JGO', day: 15, total: 56000, service: 56000, account: null, fiscal: true },
    { client: 538, name: 'Estúdio Norte', person: 'JGO', day: 20, total: 112000, service: 112000, account: 'A', fiscal: true, rejectOnce: true },
    { client: 572, name: 'Ponto Leste', person: 'JGO', day: 25, total: 89000, service: 89000, account: 'B', fiscal: true, billFailure: true, siteFailure: true },
    { client: 606, name: 'Clara Nunes', person: 'F', day: 28, total: 49000, service: 49000, account: 'B', fiscal: false }
  ],
  host: [
    { client: 705, name: 'Rede Girassol', person: 'JGO', day: 10, total: 89000, service: 89000, account: 'HOST-A', fiscal: true },
    { client: 756, name: 'Estação Oeste', person: 'JGO', day: 20, total: 57000, service: 57000, account: 'HOST-A', fiscal: true }
  ],
  services: [
    { client: 812, name: 'Vila Horizonte', person: 'JGO', day: 5, total: 123000, service: 123000, account: 'SERVICES-A', fiscal: true },
    { client: 837, name: 'Papelaria Horizonte', person: 'JOU', day: 15, total: 76000, service: 76000, account: 'SERVICES-A', fiscal: false }
  ]
};

const transitions = {
  titulo: {
    bloqueado: { corrigirConta: 'apto' },
    apto: { gerar: 'gerado' }
  },
  boleto: {
    pendente: { emitir: 'pronto', falharPdf: 'pdfPendente' },
    pdfPendente: { recuperarPdf: 'pronto' }
  },
  banco: {
    pendente: { gerarRemessa: 'remessaGerada' },
    remessaGerada: { confirmarEnvio: 'enviado' },
    enviado: { aceitar: 'aceito', rejeitar: 'rejeitado' },
    rejeitado: { corrigirRejeicao: 'pendente' }
  },
  nota: {
    pendente: { autorizar: 'pronta', autorizarSemPdf: 'pdfPendente' },
    pdfPendente: { recuperarXml: 'pronta' }
  },
  site: {
    pendente: { publicar: 'publicado', falharEnvio: 'envioPendente' },
    envioPendente: { reenviar: 'publicado' }
  }
};
const labels = {
  titulo: { bloqueado: 'Conta inválida', apto: 'Apto', gerado: 'Gerado' },
  boleto: { pendente: 'A emitir', pdfPendente: 'PDF pendente', pronto: 'PDF pronto' },
  banco: { pendente: 'Sem remessa', remessaGerada: 'Remessa gerada', enviado: 'Aguardando retorno', aceito: 'Aceito', rejeitado: 'Rejeitado' },
  nota: { fora: 'Fora da emissão automática', pendente: 'A emitir', pdfPendente: 'Autorizada · PDF pendente', pronta: 'Autorizada · PDF pronto' },
  site: { pendente: 'A enviar', envioPendente: 'Envio pendente', publicado: 'Publicado' }
};
const stateNames = { titulo: 'Título', boleto: 'Boleto', banco: 'Registro Sicoob', nota: 'NFS-e', siteBoleto: 'Boleto no site', siteNota: 'NFS-e no site' };
const done = new Set(['gerado', 'pronto', 'aceito', 'pronta', 'publicado']);
const attention = new Set(['bloqueado', 'pdfPendente', 'rejeitado', 'envioPendente']);

let batch = null;
let preview = null;
let tab = 'titulos';
let bankSelection = new Set();
let pendingConfirmation = null;

function esc(value) {
  return String(value ?? '').replace(/[&<>"']/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
}

function price(cents) {
  return money.format(cents / 100);
}

function sum(rows, field = 'total') {
  return rows.reduce((total, row) => total + row[field], 0);
}

function count(total, singular, plural) {
  return total + ' ' + (total === 1 ? singular : plural);
}

function dateValid(value) {
  const match = /^(\d{2})\/(\d{2})\/(20\d{2})$/.exec(value);
  if (!match) return false;
  const [, day, month, year] = match.map(Number);
  return month >= 1 && month <= 12 && day >= 1 && day <= new Date(year, month, 0).getDate();
}

function decimal(value) {
  return /^\d+(?:[,.]\d{1,2})?$/.test(value) ? Number(value.replace(',', '.')) : NaN;
}

function displayDate(day, monthYear) {
  const [month, year] = monthYear.split('/').map(Number);
  return String(Math.min(day, new Date(year, month, 0).getDate())).padStart(2, '0') + '/' + monthYear;
}

function track(kind) {
  return kind.startsWith('site') ? 'site' : kind;
}

function stateLabel(kind, state) {
  return labels[track(kind)][state];
}

function change(row, kind, event, detail) {
  const before = row[kind];
  const after = transitions[track(kind)][before]?.[event];
  if (!after) throw new Error('Transição inválida: ' + kind + ' · ' + before + ' · ' + event);
  row[kind] = after;
  row.events.push({ kind, before, after, detail });
}

function rows() {
  return batch?.rows ?? [];
}

function generated() {
  return rows().filter(row => row.titulo === 'gerado');
}

function settings() {
  return batch?.settings ?? preview?.settings;
}

function issuerCodes(config = settings()) {
  return config?.issuers ?? (config?.company ? [config.company] : []);
}

function rowIssuer(row) {
  return row.company ?? settings()?.company;
}

function scopeName(config = settings()) {
  if (config?.groups?.length === 1) return billingGroups[config.groups[0]].name;
  if (config?.groups?.length > 1) {
    return config.groups.length + ' grupos · ' + count(issuerCodes(config).length, 'empresa', 'empresas');
  }
  return companies[config?.company]?.name ?? '—';
}

function accounts() {
  return Object.fromEntries(issuerCodes().flatMap(code => Object.entries(companies[code].accounts)));
}

function accountName(id) {
  const owner = issuerCodes().find(code => companies[code].accounts[id]);
  if (!owner) return 'Conta inválida';
  const name = companies[owner].accounts[id];
  return issuerCodes().length > 1 ? companies[owner].name + ' · ' + name : name;
}

function displayClient(row) {
  return settings()?.groups?.length > 1 && row.group ? row.name + ' · ' + billingGroups[row.group].name : row.name;
}

function notice(text, error = false) {
  $('status').textContent = text;
  $('status').classList.toggle('error', error);
}

function persist() {
  try {
    if (batch) sessionStorage.setItem(storageKey, JSON.stringify({ batch, tab }));
    else sessionStorage.removeItem(storageKey);
  } catch { /* O protótipo funciona em memória quando a sessão local está indisponível. */ }
}

function selectTab(value, focus = false) {
  tab = value;
  document.querySelectorAll('[data-panel]').forEach(panel => { panel.hidden = panel.dataset.panel !== value; });
  document.querySelectorAll('[data-tab]').forEach(button => {
    if (button.dataset.tab === value) {
      button.setAttribute('aria-current', 'page');
      if (focus) button.focus();
    } else button.removeAttribute('aria-current');
  });
  persist();
  render();
}

function showDialog(title, body, action, handler = null) {
  const dialog = $('operation-dialog');
  $('dialog-title').textContent = title;
  $('dialog-body').innerHTML = body;
  $('dialog-confirm').textContent = handler ? action : 'Fechar';
  $('dialog-cancel').hidden = !handler;
  pendingConfirmation = handler;
  dialog.returnValue = '';
  dialog.showModal();
  (handler ? $('dialog-cancel') : $('dialog-confirm')).focus();
}

function table(id, headers, values, emptyText, marked = () => false) {
  const container = $(id);
  const head = headers.map(header => '<th scope="col"' + (header.includes('(R$)') ? ' class="currency"' : '') + '>' + esc(header) + '</th>').join('');
  const body = values.map((cells, rowIndex) =>
    '<tr' + (marked(rowIndex) ? ' class="marked"' : '') + '>' +
    cells.map((cell, index) => '<td' + (headers[index].includes('(R$)') ? ' class="currency"' : '') + '>' + cell + '</td>').join('') + '</tr>'
  ).join('');
  container.innerHTML = values.length
    ? '<div class="grid-wrap"><table><thead><tr>' + head + '</tr></thead><tbody>' + body + '</tbody></table></div>'
    : '<p class="empty">' + esc(emptyText) + '</p>';
}

function optionList(element, items, placeholder) {
  const saved = element.value;
  const values = items.map(([value, text]) => new Option(text, value));
  element.replaceChildren(...(values.length ? values : [new Option(placeholder, '')]));
  if (items.some(([value]) => value === saved)) element.value = saved;
  element.disabled = !items.length;
}

function stateCell(kind, state) {
  return '<span' + (attention.has(state) ? ' class="warn"' : '') + '>' + esc(stateLabel(kind, state)) + '</span>';
}

function setField(form, key, value) {
  form.elements.namedItem(key).value = value;
}

function readTitleSettings() {
  const input = Object.fromEntries(new FormData(titleForm));
  const values = { ...input, includeFirst: input.includeFirst === 'on', month: input.month.trim(), date: input.date.trim() };
  if (!companies[values.company]) return { error: 'Selecione a empresa.', field: 'company' };
  if (!/^(0[1-9]|1[0-2])\/20\d{2}$/.test(values.month)) return { error: 'Informe o mês no formato MM/AAAA.', field: 'month' };
  if (!dateValid(values.date)) return { error: 'Informe uma data de emissão válida no formato DD/MM/AAAA.', field: 'date' };
  if (values.due === 'dia' && (!values.from || !values.to || Number(values.from) > Number(values.to))) {
    return { error: 'Informe uma faixa válida de dias de vencimento.', field: 'from' };
  }
  return values;
}

function findTitles(event) {
  event?.preventDefault();
  if (batch) return;
  const selection = readTitleSettings();
  if (selection.error) {
    titleForm.elements.namedItem(selection.field).focus();
    notice(selection.error, true);
    return;
  }
  preview = previewTitles(selection);
  render();
  notice(preview.rows.length ? 'Confira os títulos localizados. Apenas os aptos serão gerados.' : 'Nenhum título para os filtros informados.');
}

function previewTitles(selection) {
  const matched = fixtures[selection.company].filter(row => (
    (selection.person === 'todos' || row.person === selection.person) &&
    (selection.due === 'todos' || (row.day >= Number(selection.from) && row.day <= Number(selection.to))) &&
    (!selection.client || (selection.includeFirst ? row.client >= Number(selection.client) : row.client > Number(selection.client)))
  ));
  return { settings: selection, rows: matched.map(row => ({
    ...row, company: selection.company, fiscal: row.fiscal && row.person === 'JGO',
    dueDate: displayDate(row.day, selection.month), titulo: row.account ? 'apto' : 'bloqueado'
  })) };
}

function previewGroups(selection) {
  return {
    settings: selection,
    rows: selection.groups.flatMap(id => {
      const group = billingGroups[id];
      return previewTitles({ ...selection, company: group.company, person: 'todos' }).rows
        .filter(row => group.people.includes(row.person))
        .map(row => ({ ...row, group: id, fiscal: group.fiscal && row.fiscal }));
    })
  };
}

function fiscalSequence(company) {
  return batch?.fiscalSequences?.[company];
}

function fiscalIssuer() {
  return $('fiscal-issuer').value || settings()?.company;
}

function serviceText(profile, issueDate) {
  const date = dateValid(issueDate) ? issueDate : brDate.format(new Date());
  return descriptions[profile] + '. NO MÊS ' + date.slice(3);
}

function startBatch() {
  const company = companies[preview.settings.company];
  const issuers = issuerCodes(preview.settings);
  const accountIds = issuers.flatMap(code => Object.keys(companies[code].accounts));
  batch = {
    settings: preview.settings,
    rows: preview.rows.map(row => ({
      ...row, boleto: 'pendente', banco: 'pendente',
      nota: row.fiscal ? 'pendente' : 'fora', siteBoleto: 'pendente', siteNota: 'pendente', events: []
    })),
    remittances: [],
    boletoSequences: Object.fromEntries(accountIds.map((id, index) => [id, 82001 + index * 1000])),
    nextDoc: 1,
    fiscalSequences: Object.fromEntries(issuers.map(code => [code, {
      nextNote: companies[code].sequence + 1,
      nextRps: companies[code].sequence + (companies[code].rpsJump ?? 1)
    }]))
  };
  preview = null;
  setField(fiscalForm, 'date', batch.settings.date);
  setField(fiscalForm, 'description', company.fiscal);
  fillDescription();
}

function prepareTitles() {
  const candidates = (batch?.rows ?? preview?.rows ?? []).filter(row => row.titulo === 'apto');
  if (!candidates.length) return;
  showDialog('Gerar títulos', '<p>Gerar ' + candidates.length + ' título(s) em ' +
    esc(settings().month) + ', no total de <strong>' + esc(price(sum(candidates))) + '</strong>?</p>', 'Gerar', () => {
    const total = generatePendingTitles();
    update(total + ' título(s) gerado(s). Confira os dados na aba Emissão de títulos.');
  });
}

function generatePendingTitles() {
  if (!batch) startBatch();
  const pending = rows().filter(row => row.titulo === 'apto');
  for (const row of pending) {
    row.doc = 'DEMO-' + String(batch.nextDoc++).padStart(4, '0');
    change(row, 'titulo', 'gerar', row.doc + ' · ' + price(row.total));
  }
  return pending.length;
}

function emitBills(retry) {
  const candidates = generated().filter(row => row.boleto === (retry ? 'pdfPendente' : 'pendente'));
  if (!candidates.length) return;
  const charge = Object.fromEntries(new FormData(billForm));
  if (!retry && (!Number.isFinite(decimal(charge.fine.trim())) || !Number.isFinite(decimal(charge.interest.trim())))) {
    notice('Informe valores válidos para multa e mora.', true);
    billForm.elements.fine.focus();
    return;
  }
  const action = retry ? 'Recuperar PDFs' : 'Emitir boletos em PDF';
  const context = retry ? 'O SAC usa os mesmos dados e números dos boletos existentes.' :
    'Multa ' + esc(charge.fine) + '% · Mora ao dia R$ ' + esc(charge.interest) + '.';
  showDialog(action, '<p>' + candidates.length + ' título(s) · ' + esc(price(sum(candidates))) + '</p><p>' + context + '</p>', action, () => {
    processBillRows(candidates, charge, retry);
    update('PDFs processados. Os boletos prontos podem seguir para a Cobrança Sicoob.');
  });
}

function processBillRows(candidates, charge, retry = false) {
  for (const row of candidates) {
    if (!retry) {
      row.ourNumber = batch.boletoSequences[row.account]++;
      row.charge = charge;
      batch.billDefaults = charge;
    }
    const failure = !retry && row.billFailure;
    if (!failure) row.billFile = 'BOLETO-' + row.doc + '.pdf';
    change(row, 'boleto', retry ? 'recuperarPdf' : failure ? 'falharPdf' : 'emitir',
      failure ? 'Nosso número reservado. Falha ao gerar o PDF.' : row.billFile);
  }
}

function bankCandidates() {
  return generated().filter(row => row.account === $('bank-account').value && row.boleto === 'pronto' && row.banco === 'pendente');
}

function currentRemittance() {
  return batch?.remittances.find(record => record.id === $('remittance').value);
}

function makeRemittance() {
  const selected = bankCandidates().filter(row => bankSelection.has(row.client));
  const folder = $('bank-folder').value.trim();
  if (!selected.length) return;
  if (!folder) {
    $('bank-folder').focus();
    notice('Informe a pasta de destino da remessa.', true);
    return;
  }
  const account = $('bank-account').value;
  showDialog('Gerar remessa', '<p>' + esc(accountName(account)) + ' · ' + selected.length + ' título(s) · <strong>' +
    esc(price(sum(selected))) + '</strong></p><p>Pasta de destino: ' + esc(folder) + '</p>', 'Gerar remessa', () => {
    const record = createRemittance(selected, account, folder);
    bankSelection.clear();
    update('Remessa ' + record.id + ' registrada. Após o envio pelo Sicoobnet, confirme a transmissão.');
    $('remittance').value = record.id;
    renderBank();
  });
}

function createRemittance(selected, account, folder) {
  const sequence = batch.remittances.filter(record => record.account === account).length + 1;
  const id = account + '-' + String(sequence).padStart(4, '0');
  const record = {
    id, account, folder, file: 'REMESSA-DEMO-' + id + '.rem', status: 'Gerada',
    items: selected.map(row => ({ client: row.client, doc: row.doc, number: row.ourNumber, dueDate: row.dueDate, total: row.total }))
  };
  batch.remittances.push(record);
  for (const row of selected) {
    row.lastRemittance = id;
    change(row, 'banco', 'gerarRemessa', record.file);
  }
  return record;
}

function markSent() {
  const record = currentRemittance();
  if (record?.status !== 'Gerada') return;
  showDialog('Confirmar envio pelo Sicoobnet', '<p>Confirme o envio de exemplo do arquivo ' + esc(record.file) + '.</p>', 'Confirmar envio', () => {
    recordRemittanceSent(record);
    update('Envio confirmado. Selecione o retorno de exemplo e clique em Processar retorno.');
  });
}

function recordRemittanceSent(record) {
  record.status = 'Enviada';
  for (const item of record.items) {
    const row = rows().find(candidate => candidate.client === item.client);
    change(row, 'banco', 'confirmarEnvio', record.file);
  }
}

function processReturn() {
  const record = currentRemittance();
  if (record?.status !== 'Enviada') return;
  const useScenario = $('return-mode').value === 'scenario';
  showDialog('Processar retorno', '<p>Conferir o retorno de exemplo de ' + esc(record.file) + '?</p>', 'Processar', () => {
    const accepted = applyRemittanceReturn(record, useScenario);
    update(accepted + ' registro(s) aceito(s) e ' + (record.items.length - accepted) + ' rejeitado(s). Confira os documentos em Enviar para o site.');
  });
}

function applyRemittanceReturn(record, useScenario = true) {
  let accepted = 0;
  for (const item of record.items) {
    const row = rows().find(candidate => candidate.client === item.client);
    const rejected = useScenario && row.rejectOnce && !row.bankRepaired;
    item.result = rejected ? 'Rejeitado · endereço incompleto' : 'Aceito';
    if (!rejected) accepted++;
    change(row, 'banco', rejected ? 'rejeitar' : 'aceitar', item.result + ' · ' + record.id);
  }
  record.status = 'Retorno processado';
  return accepted;
}

function fillDescription() {
  const profile = fiscalForm.elements.description.value;
  fiscalForm.elements.text.value = serviceText(profile, fiscalForm.elements.date.value);
}

function fillIssuerSettings() {
  const issuer = fiscalIssuer();
  if (!batch || !issuer) return;
  const config = batch.fiscalDefaultsByIssuer?.[issuer] ?? batch.guidedOptions?.fiscalByIssuer?.[issuer];
  setField(fiscalForm, 'date', config?.date ?? batch.settings.date);
  setField(fiscalForm, 'description', config?.description ?? companies[issuer].fiscal);
  if (config?.text) setField(fiscalForm, 'text', config.text);
  else fillDescription();
}

function emitNotes(retry) {
  const issuer = fiscalIssuer();
  const candidates = generated().filter(row => rowIssuer(row) === issuer && row.nota === (retry ? 'pdfPendente' : 'pendente'));
  if (!candidates.length) return;
  const data = Object.fromEntries(new FormData(fiscalForm));
  if (!retry && (!dateValid(data.date.trim()) || !data.text.trim())) {
    const field = dateValid(data.date.trim()) ? 'text' : 'date';
    fiscalForm.elements.namedItem(field).focus();
    notice('Confira a data de emissão e a discriminação de serviços.', true);
    return;
  }
  const action = retry ? 'Recuperar PDF pelo XML' : 'Gerar notas';
  const sequence = fiscalSequence(issuer);
  showDialog(action, '<p>' + candidates.length + ' NFS-e · Valor de serviço <strong>' +
    esc(price(sum(candidates, 'service'))) + '</strong>.</p><p>' +
    (retry ? 'Serão usados os XMLs das notas já autorizadas.' :
      'Referência ' + esc(batch.settings.month) + ' · Emissão ' + esc(data.date) +
      ' · Número inicial ' + sequence.nextNote + ' · RPS ' + sequence.nextRps + '.') + '</p>', action, () => {
    processNoteRows(candidates, data, retry);
    update(retry ? 'PDFs recuperados pelo XML. Números de nota e RPS preservados.' :
      'Emissão simulada concluída. Confira as notas autorizadas e os PDFs pendentes.');
  });
}

function processNoteRows(candidates, data, retry = false) {
  for (const row of candidates) {
    if (!retry) {
      const issuer = rowIssuer(row);
      const sequence = fiscalSequence(issuer);
      row.invoice = { number: sequence.nextNote++, rps: sequence.nextRps++, date: data.date, description: data.text };
      row.invoice.xml = 'NFSE-DEMO-' + row.invoice.number + '.xml';
      batch.fiscalDefaultsByIssuer ??= {};
      batch.fiscalDefaultsByIssuer[issuer] = data;
    }
    const failure = !retry && row.noteFailure;
    if (!failure) row.invoice.pdf = 'NFSE-DEMO-' + row.invoice.number + '.pdf';
    change(row, 'nota', retry ? 'recuperarXml' : failure ? 'autorizarSemPdf' : 'autorizar',
      failure ? row.invoice.xml + ' · PDF pendente' : row.invoice.pdf);
  }
}

function documentList() {
  return generated().flatMap(row => [
    { row, key: 'siteBoleto', name: 'Boleto', file: row.billFile,
      ready: row.banco === 'aceito' && row.boleto === 'pronto',
      why: row.boleto !== 'pronto' ? 'Aguardando PDF do boleto' : row.banco === 'rejeitado' ? 'Registro rejeitado' : 'Aguardando aceite do banco' },
    ...(row.fiscal ? [{ row, key: 'siteNota', name: 'NFS-e', file: row.invoice?.pdf,
      ready: row.nota === 'pronta', why: row.nota === 'pdfPendente' ? 'Aguardando PDF da NFS-e' : 'Aguardando emissão fiscal' }] : [])
  ]);
}

function publish(retry) {
  const documents = documentList().filter(doc => doc.ready && doc.row[doc.key] === (retry ? 'envioPendente' : 'pendente'));
  if (!documents.length) return;
  showDialog('Enviar para o site', '<p>Enviar ' + documents.length + ' documento(s) de ' +
    esc(scopeName()) + ' · ' + esc(batch.settings.month) + '?</p><p>O resultado será registrado por documento.</p>', 'Iniciar envio', () => {
    publishDocumentRows(documents, retry);
    update('Envio simulado concluído. As falhas de publicação podem ser retomadas separadamente.');
  });
}

function publishDocumentRows(documents, retry = false) {
  for (const doc of documents) {
    const failure = !retry && doc.key === 'siteBoleto' && doc.row.siteFailure;
    change(doc.row, doc.key, retry ? 'reenviar' : failure ? 'falharEnvio' : 'publicar',
      failure ? 'Falha simulada na conferência do arquivo remoto.' : doc.file + ' · arquivo e cadastro conferidos');
  }
}

function update(text) {
  persist();
  render();
  notice(text);
}

function renderTitles() {
  const data = batch?.rows ?? preview?.rows ?? [];
  const candidates = data.filter(row => row.titulo === 'apto');
  const created = generated();
  const displayed = candidates.length ? candidates : created;
  const groups = batch?.settings.groups;
  titleForm.hidden = !!groups;
  $('title-groups').hidden = !groups;
  $('title-groups').textContent = groups ? groups.map(id => billingGroups[id].name).join(' · ') + '. Emissão ' + batch.settings.date + '.' : '';
  $('title-settings').disabled = !!batch;
  const byDay = titleForm.elements.due.value === 'dia';
  titleForm.elements.from.disabled = !byDay;
  titleForm.elements.to.disabled = !byDay;
  titleForm.elements.includeFirst.disabled = !titleForm.elements.client.value;
  $('generate').disabled = !candidates.length;
  $('generate').textContent = batch ? 'Gerar pendentes' : 'Gerar';
  $('title-count').textContent = candidates.length
    ? count(candidates.length, 'título apto', 'títulos aptos')
    : count(created.length, 'título gerado', 'títulos gerados');
  $('title-amount').textContent = price(sum(displayed));
  $('titles-note').textContent = data.some(row => row.titulo === 'bloqueado') ?
    'Os títulos com conta inválida ficam pendentes. Veja a causa em Estados do lote.' :
    batch ? 'A data e os filtros ficam vinculados aos títulos gerados.' : '';
  table('titles-grid', ['Cliente', 'Vencimento', 'Valor (R$)', 'Conta de cobrança', 'Documento', 'Validação'],
    data.map(row => [esc(row.client + ' · ' + displayClient(row)), esc(row.dueDate), esc(price(row.total)), esc(accountName(row.account)),
      esc(row.doc ?? '—'), stateCell('titulo', row.titulo)]), 'Preencha os filtros e clique em Buscar títulos.');
}

function renderBills() {
  const data = generated();
  const toEmit = data.filter(row => row.boleto === 'pendente').length;
  const toRecover = data.filter(row => row.boleto === 'pdfPendente').length;
  $('emit-bills').disabled = !toEmit;
  $('retry-bills').disabled = !toRecover;
  $('bill-settings').disabled = !toEmit;
  $('bill-count').textContent = toEmit + ' a emitir · ' + count(toRecover, 'PDF pendente', 'PDFs pendentes');
  $('bills-note').textContent = toRecover ? 'Recupere os PDFs pendentes usando os nossos números reservados.' : '';
  table('bills-grid', ['Documento', 'Cliente', 'Vencimento', 'Valor (R$)', 'Nosso número', 'Boleto'],
    data.map(row => [esc(row.doc), esc(displayClient(row)), esc(row.dueDate), esc(price(row.total)), esc(row.ourNumber ?? '—'),
      stateCell('boleto', row.boleto)]), 'Gere os títulos para emitir os boletos dentro do SAC.');
}

function renderBank() {
  optionList($('bank-account'), Object.entries(accounts()), 'Aguardando empresa');
  optionList($('remittance'), (batch?.remittances ?? []).map(record => [record.id, record.file]), 'Nenhuma remessa gerada');
  const data = generated().filter(row => row.account === $('bank-account').value && row.boleto === 'pronto');
  const eligible = bankCandidates();
  const selected = eligible.filter(row => bankSelection.has(row.client));
  $('select-all').disabled = !eligible.length;
  $('select-none').disabled = !selected.length;
  $('make-remittance').disabled = !selected.length;
  $('bank-count').textContent = count(selected.length, 'título selecionado', 'títulos selecionados');
  $('bank-amount').textContent = price(sum(selected));
  $('bank-note').textContent = data.length ? 'Marque os boletos prontos que devem entrar nesta remessa.' : '';
  table('bank-grid', ['Incluir', 'Documento', 'Cliente', 'Nosso número', 'Vencimento', 'Valor (R$)', 'Registro'],
    data.map(row => [
      '<input type="checkbox" aria-label="Incluir ' + esc(row.name) + '" data-client="' + row.client + '"' +
      (bankSelection.has(row.client) && row.banco === 'pendente' ? ' checked' : '') + (row.banco === 'pendente' ? '' : ' disabled') + '>',
      esc(row.doc), esc(displayClient(row)), esc(row.ourNumber), esc(row.dueDate), esc(price(row.total)), stateCell('banco', row.banco)
    ]), 'Aguardando boletos com PDF pronto nesta conta.', index => data[index].banco === 'pendente' && bankSelection.has(data[index].client));
  const record = currentRemittance();
  $('save-original').disabled = !record;
  $('mark-sent').disabled = record?.status !== 'Gerada';
  $('process-return').disabled = record?.status !== 'Enviada';
  $('return-mode').disabled = record?.status !== 'Enviada';
  table('remittances-grid', ['Remessa', 'Conta de cobrança', 'Títulos', 'Valor (R$)', 'Situação'],
    (batch?.remittances ?? []).map(item => [
      esc(item.file), esc(accountName(item.account)), esc(item.items.length), esc(price(sum(item.items))), esc(item.status)
    ]), 'As remessas geradas ficam disponíveis para conferência e recuperação.');
}

function renderFiscal() {
  const issuers = issuerCodes();
  optionList($('fiscal-issuer'), issuers.map(code => [code, companies[code].name]), 'Aguardando empresa');
  $('fiscal-issuer-field').hidden = issuers.length < 2;
  const issuer = fiscalIssuer();
  const data = generated().filter(row => rowIssuer(row) === issuer);
  const toEmit = data.filter(row => row.nota === 'pendente');
  const toRecover = data.filter(row => row.nota === 'pdfPendente');
  $('fiscal-month').value = settings()?.month ?? '';
  $('fiscal-next-note').value = fiscalSequence(issuer)?.nextNote ?? '';
  $('fiscal-next-rps').value = fiscalSequence(issuer)?.nextRps ?? '';
  for (const field of fiscalForm.querySelectorAll('[name]')) field.disabled = !toEmit.length;
  $('emit-notes').disabled = !toEmit.length;
  $('recover-notes').disabled = !toRecover.length;
  $('fiscal-count').textContent = count(toEmit.length, 'nota a emitir', 'notas a emitir') +
    ' · Valor de serviço ' + price(sum(toEmit, 'service'));
  $('fiscal-note').textContent = toRecover.length ? 'Há XML autorizado com PDF pendente. Use Recuperar PDF pelo XML.' : '';
  table('fiscal-grid', ['Documento', 'Cliente', 'Valor de serviço (R$)', 'Valor do título (R$)', 'Nota / RPS', 'Situação'],
    data.map(row => [esc(row.doc), esc(displayClient(row)), row.fiscal ? esc(price(row.service)) : '—', esc(price(row.total)),
      row.invoice ? esc(row.invoice.number + ' / ' + row.invoice.rps) : '—', stateCell('nota', row.nota)]),
  'Gere os títulos para preparar a emissão fiscal da referência.');
}

function renderSite() {
  const data = documentList();
  const ready = data.filter(doc => doc.ready && doc.row[doc.key] === 'pendente').length;
  const retry = data.filter(doc => doc.ready && doc.row[doc.key] === 'envioPendente').length;
  $('publish').disabled = !ready;
  $('retry-site').disabled = !retry;
  $('site-count').textContent = count(ready, 'documento apto', 'documentos aptos') + ' · ' +
    count(retry, 'envio pendente', 'envios pendentes');
  $('site-note').textContent = retry ? 'Reenvie os PDFs pendentes sem alterar os documentos publicados.' : '';
  table('site-grid', ['Documento', 'Cliente', 'Tipo', 'PDF', 'Publicação'],
    data.map(doc => [esc(doc.row.doc), esc(displayClient(doc.row)), esc(doc.name), esc(doc.file ?? '—'),
      doc.ready ? stateCell(doc.key, doc.row[doc.key]) : esc(doc.why)]), 'Aguardando documentos do lote.');
}

function selectedRecord() {
  return (batch?.rows ?? preview?.rows ?? []).find(row => String(row.client) === $('record').value);
}

function stateNode(kind, row, prerequisite, waiting = 'Aguardando etapa anterior') {
  const value = row[kind];
  const tone = prerequisite ? (attention.has(value) ? 'attention' : done.has(value) ? 'done' : 'waiting') : '';
  return '<div class="state-node" data-tone="' + tone + '"><strong>' + esc(stateNames[kind]) +
    '</strong><span>' + esc(prerequisite ? stateLabel(kind, value) : waiting) + '</span></div>';
}

function factsList(facts) {
  return '<dl class="facts">' + facts.map(([label, value]) =>
    '<div><dt>' + esc(label) + '</dt><dd>' + esc(value ?? '—') + '</dd></div>').join('') + '</dl>';
}

function renderStates() {
  const data = batch?.rows ?? preview?.rows ?? [];
  optionList($('record'), data.map(row => [String(row.client), displayClient(row) + ' · ' + (row.doc ?? 'Cliente ' + row.client)]),
    'Busque os títulos para acompanhar os estados');
  const row = selectedRecord();
  $('correct-account').hidden = !batch || row?.titulo !== 'bloqueado';
  $('correct-rejection').hidden = row?.banco !== 'rejeitado';
  $('state-issue-data').hidden = !row?.charge && !row?.invoice;
  for (const id of ['state-map', 'state-detail', 'state-history']) $(id).replaceChildren();
  if (!row) return;
  const created = row.titulo === 'gerado';
  const arrow = '<span class="state-link" aria-hidden="true">→</span>';
  $('state-map').innerHTML = '<div class="state-map" aria-label="Caminhos de cobrança e fiscal do título">' +
    '<div class="origin">' + stateNode('titulo', row, true) + '</div>' +
    '<div class="state-branches"><div class="state-branch">' + arrow + stateNode('boleto', row, created) +
    arrow + stateNode('banco', row, row.boleto === 'pronto') +
    arrow + stateNode('siteBoleto', row, row.banco === 'aceito') +
    '</div><div class="state-branch">' + arrow + stateNode('nota', row, created) + arrow +
    stateNode('siteNota', row, row.nota === 'pronta', row.nota === 'fora' ? 'Sem NFS-e automática' : undefined) + '</div></div></div>';
  const facts = [
    ['Empresa', companies[rowIssuer(row)].name], ['Conta de cobrança', accountName(row.account)], ['Valor do título', price(row.total)], ['Vencimento', row.dueDate],
    ['Nosso número', row.ourNumber], ['Última remessa', row.lastRemittance], ['PDF do boleto', row.billFile],
    ['Nota / RPS', row.invoice ? row.invoice.number + ' / ' + row.invoice.rps : '—'], ['XML de retorno', row.invoice?.xml]
  ];
  $('state-detail').innerHTML = factsList(facts);
  $('state-issue-values').innerHTML = factsList([
    ...(row.charge ? [['Multa', row.charge.fine + '%'], ['Mora ao dia', 'R$ ' + row.charge.interest],
      ['Mensagens do boleto', [row.charge.message1, row.charge.message2, row.charge.message3].filter(Boolean).join(' · ') || '—']] : []),
    ...(row.invoice ? [['Emissão fiscal', row.invoice.date], ['Valor do serviço', price(row.service)],
      ['Discriminação', row.invoice.description], ['PDF da nota', row.invoice.pdf]] : [])
  ]);
  table('state-history', ['Etapa', 'Estado anterior', 'Novo estado', 'Registro da operação'],
    (row.events ?? []).map(event => [esc(stateNames[event.kind]), esc(stateLabel(event.kind, event.before)),
      stateCell(event.kind, event.after), esc(event.detail)]), 'Aguardando a primeira ação neste título.');
}

function render() {
  const config = settings();
  $('context-company').textContent = scopeName(config);
  $('context-month').textContent = config?.month ?? '—';
  const allPublished = batch && rows().length > 0 && rows().every(row =>
    row.titulo === 'gerado' && row.siteBoleto === 'publicado' && (!row.fiscal || row.siteNota === 'publicado'));
  $('context-status').textContent = allPublished ? 'Concluído' : batch ? 'Em andamento' : preview ? 'Títulos localizados' : 'Dados a informar';
  renderTitles();
  renderBills();
  renderBank();
  renderFiscal();
  renderSite();
  renderStates();
  document.dispatchEvent(new Event('faturamento:render'));
}

function loadTitleForm(config) {
  titleForm.reset();
  for (const key of ['company', 'month', 'date', 'person', 'due', 'from', 'to', 'client']) {
    if (config[key] !== undefined) setField(titleForm, key, config[key]);
  }
  titleForm.elements.includeFirst.checked = config.includeFirst ?? true;
}

function loadExample() {
  if (batch) showDialog('Carregar exemplo', '<p>Reiniciar os dados fictícios desta sessão?</p>', 'Reiniciar', initializeExample);
  else initializeExample();
}

function initializeExample() {
  batch = null;
  preview = null;
  bankSelection.clear();
  billForm.reset();
  fiscalForm.reset();
  $('bank-folder').value = 'Pasta de simulação';
  $('return-mode').value = 'scenario';
  loadTitleForm({ company: 'sistemas', month: '12/2026', date: '26/11/2026', person: 'todos' });
  selectTab('titulos', true);
  notice('Exemplo preenchido. Confira os campos e clique em Buscar títulos.');
}

const dialog = $('operation-dialog');
dialog.querySelector('form').addEventListener('submit', event => {
  event.preventDefault();
  const action = pendingConfirmation;
  pendingConfirmation = null;
  dialog.close();
  if (event.submitter?.value === 'confirm') action?.();
});
dialog.addEventListener('cancel', () => { pendingConfirmation = null; });
document.querySelectorAll('[data-tab]').forEach(button => button.addEventListener('click', () => selectTab(button.dataset.tab)));
$('example').addEventListener('click', loadExample);
titleForm.addEventListener('submit', findTitles);
titleForm.addEventListener('input', () => {
  if (batch) return;
  preview = null;
  render();
  notice('Filtros alterados. Clique em Buscar títulos.');
});
$('generate').addEventListener('click', prepareTitles);
$('emit-bills').addEventListener('click', () => emitBills(false));
$('retry-bills').addEventListener('click', () => emitBills(true));

$('bank-account').addEventListener('change', () => { bankSelection.clear(); renderBank(); });
$('bank-grid').addEventListener('change', event => {
  const client = Number(event.target.dataset.client);
  if (!client) return;
  if (event.target.checked) bankSelection.add(client);
  else bankSelection.delete(client);
  renderBank();
  $('bank-grid').querySelector('[data-client="' + client + '"]')?.focus();
});
$('select-all').addEventListener('click', () => {
  bankSelection = new Set(bankCandidates().map(row => row.client));
  renderBank();
});
$('select-none').addEventListener('click', () => { bankSelection.clear(); renderBank(); });
$('make-remittance').addEventListener('click', makeRemittance);
$('remittance').addEventListener('change', renderBank);
$('mark-sent').addEventListener('click', markSent);
$('process-return').addEventListener('click', processReturn);
$('save-original').addEventListener('click', () => viewOriginal(currentRemittance()));

function viewOriginal(record) {
  if (!record) return;
  showDialog('Cópia original · ' + record.id,
    '<p>' + esc(record.file) + ' · ' + esc(accountName(record.account)) + '</p><div class="grid-wrap"><table>' +
    '<thead><tr><th>Documento</th><th>Nosso número</th><th>Vencimento</th><th>Valor (R$)</th></tr></thead><tbody>' +
    record.items.map(item => '<tr><td>' + esc(item.doc) + '</td><td>' + esc(item.number) + '</td><td>' +
      esc(item.dueDate) + '</td><td>' + esc(price(item.total)) + '</td></tr>').join('') + '</tbody></table></div>');
}

fiscalForm.elements.description.addEventListener('change', fillDescription);
$('fiscal-issuer').addEventListener('change', () => {
  fillIssuerSettings();
  renderFiscal();
});
$('emit-notes').addEventListener('click', () => emitNotes(false));
$('recover-notes').addEventListener('click', () => emitNotes(true));
$('publish').addEventListener('click', () => publish(false));
$('retry-site').addEventListener('click', () => publish(true));
$('record').addEventListener('change', renderStates);
$('correct-account').addEventListener('click', () => {
  const row = selectedRecord();
  if (!batch || row?.titulo !== 'bloqueado') return;
  repairAccount(row);
  update('Conta de exemplo corrigida. Use Gerar pendentes na aba Gerar títulos.');
});
$('correct-rejection').addEventListener('click', () => {
  const row = selectedRecord();
  if (row?.banco !== 'rejeitado') return;
  repairRejection(row);
  update('Correção registrada. O boleto pode entrar em nova remessa.');
});

function repairAccount(row) {
  row.account = Object.keys(companies[rowIssuer(row)].accounts)[0];
  change(row, 'titulo', 'corrigirConta', accountName(row.account));
}

function repairRejection(row) {
  row.bankRepaired = true;
  change(row, 'banco', 'corrigirRejeicao', 'Endereço de exemplo corrigido. Nosso número preservado.');
}

try {
  const restored = JSON.parse(sessionStorage.getItem(storageKey) ?? 'null');
  if (restored?.batch) {
    batch = restored.batch;
    tab = restored.tab;
    const issuer = batch.settings.company;
    if (!batch.fiscalSequences) {
      batch.fiscalSequences = { [issuer]: { nextNote: batch.nextNote, nextRps: batch.nextRps } };
      if (batch.fiscalDefaults) batch.fiscalDefaultsByIssuer = { [issuer]: batch.fiscalDefaults };
      const currentAccount = Object.keys(companies[issuer].accounts)[0];
      if (currentAccount !== 'A' && batch.boletoSequences.A) {
        batch.boletoSequences[currentAccount] = batch.boletoSequences.A;
        delete batch.boletoSequences.A;
        for (const row of batch.rows.filter(item => item.account === 'A')) row.account = currentAccount;
        for (const remittance of batch.remittances.filter(item => item.account === 'A')) remittance.account = currentAccount;
      }
    }
    loadTitleForm(batch.settings);
    for (const [key, value] of Object.entries(batch.billDefaults ?? {})) setField(billForm, key, value);
    fillIssuerSettings();
    notice('Simulação retomada. Confira as pendências do lote.');
  }
} catch { /* Inicia com os filtros vazios se a sessão não puder ser recuperada. */ }
if (!batch) setField(titleForm, 'date', brDate.format(new Date()));
selectTab(tab);
