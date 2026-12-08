---
type: Test Plan
title: "TESTES E QUALIDADE - SIAC DBMANAGER"
description: "Confirmacao de ausencia de testes automatizados no legado e 32 cenarios de aceitacao (PROPOSTA) para a migracao Go (Golang)."
tags: [siac-dbmanager, 14-testes]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Varredura de testes no projeto"
---

# TESTES E QUALIDADE - SIAC DBMANAGER

## 1. Situacao no legado (CONFIRMADO)

| Verificacao | Resultado |
|---|---|
| Projeto de testes (`.dproj` de teste, `DUnit`, `DUnitX`, `TestInsight`) | 0 |
| Arquivos com `[Test]`, `TTestCase`, `Assert` | 0 |
| Pipeline CI (`.github`, `.gitlab-ci.yml`, `Jenkinsfile`, `.yml` de build) | 0 no diretorio |
| Cobertura de codigo | 0 |
| Testes manuais documentados | 0 |
| Handlers de debug残留 | 4 (`btn_testeClick`, `btn_movimentacaoSiacClick`, `btn_transferirCadastrosClick`, `btn_addListaDeletarClick`) - TECH-019 |

## 2. Cenarios de aceitacao propostos (PROPOSTA, `status` do conteudo: draft)

Os cenarios abaixo **nao descrevem comportamento existente**: sao o minimo recomendado para a reimplementacao em Go (Golang). Classificacao: PROPOSTA.

### Autenticacao e permissoes (1-5)
1. Login com credencial valida retorna identity e aplica permissoes antes de qualquer tela.
2. Login com `<LoginTecnicoArqBaseResult>false</...>` e `<Ativo>True</Ativo>` **deve falhar** (correcao de BUG-002).
3. Login sem `<Ativo>` nao deve ser aceito nem rejeitado por default arbitrario.
4. Usuario fora da lista nao executa **nenhuma** acao destrutiva (correcao SEG-004).
5. Senha e armazenada com hash moderno (Argon2/bcrypt), nunca com a cifra SIAC (D4).

### Conexao e empresas (6-9)
6. Falha de conexao expoe mensagem tecnica (correcao TECH-016).
7. Listagem de empresas conta `CADASTROS` **por empresa** (correcao BUG-039).
8. Selecao de empresa define estado explicito, nao variaveis globais.
9. Operacao sem empresa/conexao e bloqueada **em todos** os fluxos (RN-000001).

### Scripts dinamicos (10-16)
10. Gerador de UPDATE usa binds no comando final (correcao SEG-011).
11. Gerador de DELETE usa binds e transacao unica (correcao BUG-038).
12. CNPJ validado por digito verificador e gravado **sem mascara** (correcao BUG-040).
13. `EMPRESA_PADRAO` reatribuida por criterio deterministico (correcao RN-000007).
14. `TransferirFuncionarios` atualiza linhas e reporta `RowsAffected` (correcao BUG-012).
15. Desativacao de objetos usa `USER` do Oracle e possui reativacao (correcao BUG-037).
16. Whitelist de tabelas protegidas e normalizada (sem espacos/duplicatas) e versionada (correcao BUG-008).

### Limpeza e financeiro (17-23)
17. `TRUNCATE` so executa em tabelas explicitamente autorizadas e dentro de uma lista revisada.
18. Erro em um `TRUNCATE` interrompe o lote e reporta (correcao `Classe.LimparMovimento.pas:344-347`).
19. Contagem de linhas nao usa concatenacao de nome de tabela (correcao SEG-010).
20. `TRUNCATE` nao e envolvido em transacao illusoria (correcao BUG-032).
21. Exclusao de creditos sem filtro exige confirmacao com **escopo explicito de todas as empresas** (SEG-017).
22. Alteracao em lote relanca excecoes para que a transacao faca rollback (correcao BUG-046).
23. Filtros de periodo aplicam **todos** os tipos selecionados ou recusam multiplos (RN-000013).

### Backup, relatorio e observabilidade (24-28)
24. Comando `expdp`/`impdp` e executado sem shell, com argumentos separados (correcao SEG-015).
25. Senha nunca aparece em log, preview ou linha de comando (correcao SEG-002).
26. Exportacao respeita o caminho escolhido pelo usuario (correcao BUG-023).
27. Relatorio falha graciosamente se o `.fr3` nao existir (correcao CFG-007/BUG-044).
28. Auditoria e gravada **localmente** antes de tentar e-mail (correcao `FUNC-000017`).

### Regressoes de codigo (29-32)
29. `KILL SESSION` executa ambos os comandos pretendidos (correcao BUG-006).
30. `FConsultaBD`/`ConsultaFinan`/`CDS` sao liberados (correcao BUG-010/016/017).
31. `fnc_proximo_codigo` nao e chamado antes de existir (correcao BUG-001).
32. Nenhum `cmd.exe /K` permanece aberto apos a operacao.

## 3. Estrategia sugerida (PROPOSTA)

| Camada | Tipo de teste |
|---|---|
| `internal/domain/` | table-driven unit tests puros (`go test`, sem banco): geradores de SQL, whitelist, validacao de CNPJ, cifra |
| `internal/db/` | testes com `go-sqlmock` e integracao contra Oracle de homologacao com schema minimo |
| `internal/infra/oracle_cli.go` | testes com comando fake (sem Oracle Client) |
| `internal/infra/soap_auth.go` | mock do SOAP via `net/http/httptest` |
| `internal/ui/` | testes de smoke (Wails/Fyne) ou TUI (Bubbletea `teatest`) |

## 4. Evidencias

- Varredura de testes no diretorio do projeto; `SiacDBManager.dproj` (sem projeto de teste).
