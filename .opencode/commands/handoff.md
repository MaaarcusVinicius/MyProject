---
description: Salva o estado da sessão em HANDOFF.md para a próxima sessão continuar
---

Gere ou atualize o handoff desta sessão.

**Escopo:** $ARGUMENTS

## Regras

1. **Defina o escopo.** Se o escopo acima estiver vazio, deduza a pasta/feature em
   trabalho a partir desta sessão (arquivos lidos/editados, `git status`). Se houver
   mais de um escopo plausível que levaria a arquivos `HANDOFF.md` diferentes,
   pergunte antes de escrever.
2. **Reaproveite o handoff existente.** Procure `<escopo>/HANDOFF.md`. Se existir,
   leia-o inteiro e atualize-o em vez de criar outro. Preserve decisões e fatos ainda
   válidos; remova o que ficou obsoleto.
3. **Verifique antes de afirmar.** Rode `git status --short` e, quando aplicável, o
   build/teste do escopo. Nunca escreva "passa" ou "pronto" sem ter rodado o comando
   nesta sessão. O que não foi verificado deve ser marcado como não verificado.
4. **Formato do arquivo** (em português, seguindo o padrão já usado no projeto):
   - `# HANDOFF — <nome do escopo>`
   - Data e máquina
   - Objetivo
   - Estado atual (feito / pendente, com evidência)
   - Descobertas importantes
   - Arquitetura / arquivos tocados
   - Verificação já feita (comandos executados e resultado)
   - Limitações / riscos conhecidos
   - Próximos passos (numerados e acionáveis)
   - Comandos úteis
5. **Não commite, não altere código e não tente corrigir nada** nesta ação. Handoff
   apenas documenta. Se encontrar um problema, registre-o em "Limitações" ou
   "Próximos passos".
6. **Se a sessão não produziu trabalho relevante**, diga isso claramente em vez de
   inventar conteúdo.

## Resposta final

Informe: o caminho do arquivo escrito, um resumo de 3–5 linhas do estado e a lista de
próximos passos. Aponte explicitamente qualquer item não verificado.
