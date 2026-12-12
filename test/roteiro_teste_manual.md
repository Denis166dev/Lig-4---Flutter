# Roteiro de teste manual — Lig 4

Execute num emulador ou num celular real antes da entrega e registre o
resultado num comentário da issue #10 (modelo no fim deste arquivo).

## Preparação

1. Instalar uma versão limpa do app (ou limpar os dados dele), para o placar começar em 0 × 0:
   ```bash
   flutter run --release
   ```
2. Anotar o aparelho/emulador, a versão do Android/iOS e o commit testado (`git rev-parse --short HEAD`).

## Passos

| # | Passo | Esperado | OK? |
|---|-------|----------|-----|
| 1 | Abrir o app | Placar 0 × 0, indicador "Sua vez" (vermelho) | |
| 2 | Tocar uma coluna | Ficha vermelha cai na linha mais baixa livre | |
| 3 | Aguardar | Aparece "CPU pensando...", a CPU responde com azul; toques nesse intervalo são ignorados | |
| 4 | Encher uma coluna e tocar nela de novo | Ela não aceita mais jogadas (vibra e mostra "Coluna cheia") | |
| 5a | Vencer na horizontal | Linha vencedora destacada, diálogo "Você venceu!", placar do humano +1 | |
| 5b | Vencer na vertical | Idem | |
| 5c | Vencer na diagonal ↗ | Idem | |
| 5d | Vencer na diagonal ↘ | Idem | |
| 6 | Deixar a CPU vencer | Diálogo "A CPU venceu!", placar da CPU +1 | |
| 7 | Forçar empate (42 casas sem vencedor) | Diálogo "Empate!", contador de empates +1 | |
| 8 | Fechar o app por completo e reabrir | Placar igual ao de antes de fechar | |
| 9 | Tocar em "Nova partida" (no diálogo ou no botão fixo) | Tabuleiro vazio, humano (vermelho) começa | |
| 10 | Tocar em "Zerar placar" e confirmar | Pede confirmação; ao confirmar, volta a 0 × 0 e 0 empates | |
| 11 | Procurar o app no launcher do Android | Aparece como "Lig 4", com o ícone do tabuleiro; ao abrir, splash amarelo (azul-marinho no modo escuro) | |
| 12 | Trocar o sistema entre modo claro e escuro | Fundo e textos mudam e continuam legíveis; o tabuleiro mantém o contorno | |
| 13 | Girar o celular | A tela continua em retrato | |
| 14 | Ativar o TalkBack e passar o dedo pelo tabuleiro | Lê "Coluna N, X espaços livres" em cada coluna; tocar duas vezes joga nela | |

> Dica para os passos 5 a 7: a CPU usa minimax e é difícil de vencer. Se
> precisar, monte as jogadas com calma (por exemplo, criando duas ameaças ao
> mesmo tempo) ou jogue mal de propósito para o passo 6.

## Resultado registrado (comentário da issue #10)

- **Aparelho:** Google Chrome 153 (Flutter web, modo debug), Ubuntu 22.04
- **Commit:** 3a34dc0 + alterações locais da issue #10 (ainda sem commit)
- **Data:** 12/12/2026

| # | Passo | OK? | Observação |
|---|-------|-----|------------|
| 1 | Abrir o app | ✅ | |
| 2 | Tocar uma coluna | ✅ | |
| 3 | CPU responde / toques ignorados | ✅ | |
| 4 | Coluna cheia | ✅ | No navegador não há vibração; aparece o aviso "Coluna cheia" |
| 5a | Vitória horizontal | ✅ | |
| 5b | Vitória vertical | ✅ | |
| 5c | Vitória diagonal ↗ | ✅ | |
| 5d | Vitória diagonal ↘ | ✅ | |
| 6 | Vitória da CPU | ✅ | |
| 7 | Empate | ✅ | |
| 8 | Placar mantido após reabrir | ✅ | Testado recarregando a aba (F5); em modo debug o Chrome usa um perfil temporário |
| 9 | Nova partida | ✅ | |
| 10 | Zerar placar | ✅ | |

**Bug encontrado e corrigido:** na web os furos do tabuleiro não eram recortados e a moldura escondia as fichas. O `_BoardPainter` trocou `Path.combine` por um único path com `PathFillType.evenOdd`.

**Testes automatizados:** `flutter test` verde (76 testes), cobertura de `lib/core` = 98,1%.
