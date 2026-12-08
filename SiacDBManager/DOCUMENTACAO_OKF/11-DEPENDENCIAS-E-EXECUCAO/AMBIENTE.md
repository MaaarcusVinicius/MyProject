---
type: Dependency Reference
title: "AMBIENTE DE EXECUCAO - SIAC DBMANAGER"
description: "Requisitos de maquina, perfil do usuario, caminhos de runtime e limites observados para execucao do legado."
tags: [siac-dbmanager, 11-dependencias, ambiente]
status: stable
generated: { by: opencode-agent/okf-migration, at: 2026-11-23T00:00:00Z }
sources:
  - id: fontes
    resource: ../../Fontes/
    title: "Codigo-fonte e .dproj"
---

# AMBIENTE DE EXECUCAO - SIAC DBMANAGER

## 1. Requisitos (CONFIRMADO / DERIVADO)

| Item | Requisito | Evidencia |
|---|---|---|
| Sistema operacional | Windows (VCL, Win32) | `.dproj`, `Winapi.Windows`, `CreateProcess` |
| Plataforma | Win32 efetiva (Win64 declarado) | `.dproj`, `Win32\Debug`, `Win32\Release` |
| Oracle Client | ODAC em modo `Direct := True` (sem cliente completo para SQL); **CLI exige** `exp/imp/expdp/impdp` no PATH | `uDataModule.pas:43`, INT-000003 |
| Variaveis de ambiente | `TNS_ADMIN` ou `ORACLE_HOME` para aliases TNS | INT-000006 |
| Rede | HTTPS para `host.siacsistemas.com.br`; SMTP :587 para `smtp.kinghost.net` | INT-000001, INT-000004 |
| OpenSSL | `libssl-1_1.dll` + `libcrypto-1_1.dll` no diretorio do EXE | `Win32\Debug\` |
| Pasta gravavel | `C:\SiacDBManagerLogs\` (e `C:\` para a tela legada) | CFG-001..005 |
| Recursos relativos ao EXE | `Arquivos\icones\`, `Relatorios\` | CFG-006/007 |
| Privilegios Oracle | `DBA_*`, `V$*`, `CREATE USER`, `DROP USER`, `ALTER SYSTEM`, `ALTER ANY TABLE/TRIGGER` | SQL do projeto (**DERIVADO**: o usuario precisa ser altamente privilegiado) |

## 2. Perfil do usuario

Tecnico interno da SIAC Sistemas (9 logins na lista estatica). Opera sobre **bases de clientes** com acoes irreversiveis; cada acao dispara e-mail para suporte/implantacao/TI.

## 3. Artefatos de build presentes

| Artefato | Tamanho |
|---|---:|
| `Fontes\Win32\Debug\SiacDBManager.exe` | 52.251,8 KB |
| `Fontes\Win32\Release\SiacCleanBase.exe` | 14.726,5 KB |
| `Fontes\Win32\Debug\Relatorios\Old_RelatorioFichaCadastro.fr3` | 27,6 KB |
| `.res`/`.identcache`/`.dproj.local`/`.local` | presentes |

## 4. Riscos de ambiente

| # | Risco |
|---:|---|
| 1 | Caminhos absolutos em `C:\` impedem execucao em ambientes sem permissao de escrita na raiz |
| 2 | `cmd.exe /K` mantem consoles abertas apos cada exp/imp |
| 3 | Dependencia de ferramentas Oracle no PATH e de `tnsnames.ora` configurado |
| 4 | OpenSSL 1.1 desatualizado |
| 5 | Credenciais SMTP fixas no binario |
| 6 | Nenhum mecanismo de configuracao por ambiente (homologacao/producao) |
| 7 | Ausencia de log local de auditoria (depende apenas de e-mail) |
| 8 | Dois `.exe` versionados com nomes diferentes (`SiacDBManager` vs `SiacCleanBase`) |

## 5. NAO ACESSIVEL

Versao real do Oracle, politica de privilegios, topologia de rede, existencia do servico SOAP/SMTP em producao e execucao do sistema.

## 6. Evidencias

- `SiacDBManager.dproj`; `uDataModule.pas`; `Classe.OracleExp/Imp.pas`; `Classe.EmailLogs.pas`; listagem de arquivos do diretorio.
