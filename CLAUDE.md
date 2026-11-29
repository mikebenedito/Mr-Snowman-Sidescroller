# Mr. Snowman — Sidescroller em Godot

> Este arquivo é a memória do projeto. O Claude é responsável por mantê-lo atualizado:
> **toda decisão tomada vai pra cá**, e ele deve ser consultado antes de qualquer tarefa.

## Como trabalhar neste projeto (regras para o Claude)

- **Leia este arquivo antes de cada tarefa** e siga as decisões registradas aqui.
- **Registre aqui toda decisão nova** (mecânica, estilo, controles, estrutura, etc.) assim que ela for tomada, na seção "Decisões tomadas", com a data.
- **Pergunte antes de agir quando o pedido estiver em aberto.** O usuário está começando a usar o Claude Code agora; quando houver mais de um jeito razoável de fazer algo, faça perguntas curtas e objetivas em vez de assumir.
- **Converse em português (BR).** Código, nomes de arquivos e de variáveis ficam em inglês.
- Explique o que foi feito de forma simples, e o que o usuário precisa fazer no editor do Godot (se houver algo).
- Trabalhe uma fase por vez (ver "Plano em fases") e atualize o status das fases ao concluir etapas.
- **Git: NUNCA fazer commit sem perguntar antes.** Sugira o commit (com a mensagem) ao final de cada etapa e espere o "ok".
- **Controles: nunca ler teclas diretamente no código** (`KEY_W` etc.). Sempre usar ações do Input Map (`Input.is_action_pressed("move_right")`), para que suporte a controle possa ser adicionado depois só no mapeamento.

## O jogo

Sidescroller 2D em **pixel art**. O personagem é um **boneco de neve que está derretendo** e precisa **deslizar pelo mapa coletando sorvetes para sobreviver**.

### História

Lore completa em [`docs/lore.md`](docs/lore.md). Resumo: Ms Snowman derrete no fim do inverno e diz que eles vão se reencontrar "no Polo Norte". Mr Snowman leva isso ao pé da letra e parte para lá antes de derreter, perseguido pela CIA, que quer levá-lo para a Área 51. Ele passa pelo Egito (pegou o avião errado), é capturado, foge da Área 51 com ajuda de alienígenas, atravessa as nuvens e reencontra Ms Snowman no Polo Norte no Natal.

### Fases do jogo (poucas fases)

O jogo terá **poucas fases**. As fases depois da 1 serão definidas conforme o projeto avança.

1. **Rua da casa da criança (tutorial):** Mr Snowman começa a andar, foge de **cachorros** e desliza nas **ladeiras da rua**. No final ele **pergunta a uma pessoa a direção do Polo Norte**, segue nessa direção, e **agentes da CIA o avistam e começam a persegui-lo**. Fim da fase.
   - **Abertura:** começa ao lado da **poça da Ms Snowman**.
   - **Foco atual:** só esta fase. **Sem agentes da CIA por enquanto**: apenas fugir dos cachorros e evitar derreter.
2. *(a definir — candidatos pela lore: Egito, Área 51, nuvens, Polo Norte)*

### Design atual (resumo)

- **Ritmo:** gameplay rápido, inspirado em Sonic.
- **Progressão das fases:** linear, estilo Metal Slug — o mapa vai em uma só direção e a fase termina no final.
- **Controles:**
  - **A / D** — andar para a esquerda / direita. O boneco **só anda quando o jogador aperta A ou D**, exceto em ladeiras, onde **desce sozinho**.
  - **W** — pular.
  - **S** — abaixar; em ladeira, faz **descer mais rápido**.
  - **Espaço + A ou D** — dash na direção escolhida. **Espaço sozinho não faz nada.** O dash funciona **no chão e no ar**.
- **Resolução base:** **480x270** (pixel art), ampliada para a tela com escala inteira.
- **Câmera:** por enquanto segue o boneco, que fica livre para ir e voltar no mapa. Decidir depois, conforme o design das fases, se trava como no Metal Slug.
- **Movimento:** o boneco tem uma **velocidade base**. Ganha **boost de velocidade temporário (dura X segundos)** ao:
  - descer morros/rampas;
  - passar por certos terrenos (ex.: água congelada);
  - coletar sorvetes de certos sabores.
  - O jogador precisa **se manter em movimento** para não perder a velocidade acumulada.
- **Dash:** o boneco pode dar dash, mas **cada dash custa um pouco de vida (derrete)**.
- **Derretimento (= vida):** diminui com o tempo. Ataques de inimigos fazem derreter mais rápido. O efeito de derreter é **só visual** (não altera física/velocidade).
- **Sorvetes (coletáveis):**
  - **Chocolate** — cura (reverte parte do derretimento).
  - **Morango** — cura e dá **boost de velocidade**.
- **Checkpoint:** **caminhão de sorvete**.
- **Inimigos:** sim. Atrapalham o movimento e alguns têm ataques que aceleram o derretimento.
- **Plataforma:** PC, teclado (controle pode vir depois — ver regra do Input Map).
- **Arte:** pixel art, nenhum sprite ainda (começar com formas simples/placeholders).

## Ambiente técnico

- **Engine:** Godot 4.7.2 (stable, win64)
- **Executável:** `C:\Users\Michael\Desktop\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe`
- **Console (linha de comando):** `C:\Users\Michael\Desktop\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- **Pasta do projeto Godot:** `Mr-Snowman-Sidescroller/` (é onde fica o `project.godot`). Esta pasta é também o **repositório Git**, com remoto no GitHub: `https://github.com/mikebenedito/Mr-Snowman-Sidescroller.git` (branch `main`). Este `CLAUDE.md` fica aqui; o `CLAUDE.md` da pasta acima é só um ponteiro para este.
- **Renderizador:** Compatibility (OpenGL) — leve e suficiente para 2D pixel art.
- **Sistema:** Windows 10

### Limitações do Claude
- Não vê nem controla a interface do editor e não vê o jogo rodando. Cria/edita arquivos (`.gd`, `.tscn`, `project.godot`) e pode rodar o Godot pela linha de comando para checar erros.
- Desenhar tilemaps, posicionar objetos visualmente e testar a jogabilidade fica com o usuário, que reporta o resultado.

## Convenções de código

- Linguagem: **GDScript** com tipagem estática sempre que possível (`var speed: float = 200.0`).
- Nomes: `snake_case` para arquivos, variáveis e funções; `PascalCase` para `class_name` e nós.
- Estrutura de pastas (dentro de `Mr-Snowman-Sidescroller/`):
  - `scenes/` — cenas `.tscn` (subpastas: `player/`, `levels/`, `collectibles/`, `ui/`...)
  - `scripts/` — scripts `.gd` que não pertencem a uma cena específica (ex.: autoloads)
  - `assets/` — sprites, sons, fontes (subpastas `sprites/`, `audio/`, `fonts/`)
- Nunca editar a pasta `.godot/` (é cache gerado pelo editor).
- Se o usuário estiver com uma cena aberta no editor enquanto o Claude edita o `.tscn`, avisar para ele recarregar a cena (o editor pode sobrescrever as mudanças).

## Plano em fases

Status: ⬜ não iniciada · 🟨 em andamento · ✅ concluída

| # | Fase | Objetivo | Status |
|---|------|----------|--------|
| 0 | Fundação | Criar o projeto Godot, estrutura de pastas, resolução da tela, mapeamento de controles | ✅ |
| 1 | Movimento | Boneco de neve deslizando (com inércia/embalo), pulo, gravidade, rampas, câmera seguindo. Formas simples no lugar da arte | ⬜ |
| 2 | Derretimento | Barra de "gelo/vida" que cai com o tempo; o boneco encolhe visualmente; morte ao derreter por completo e reinício | ⬜ |
| 3 | Sorvetes | Coletáveis que recuperam a vida; HUD mostrando vida e sorvetes coletados | ⬜ |
| 4 | Fase jogável | Uma fase completa: tilemap, obstáculos/perigos, checkpoint e linha de chegada | ⬜ |
| 5 | Loop do jogo | Menu inicial, pausa, tela de game over e de vitória, várias fases | ⬜ |
| 6 | Arte e som | Sprites/animações, cenário, efeitos sonoros e música | ⬜ |
| 7 | Polimento e exportação | Ajustes de dificuldade, efeitos visuais (partículas), exportar o executável | ⬜ |

## Perguntas em aberto

(Decisões que ainda precisam ser tomadas com o usuário. Ao serem respondidas, mover para "Decisões tomadas".)

- Travar a câmera estilo Metal Slug? (decidir junto com o design das fases)
- Cachorros: como atrapalham? (empurram, mordem e derretem, perseguem?)
- Quanto cada sorvete cura e quanto dura o boost do morango? (ajustar jogando)
- Inimigos das próximas fases (CIA etc.) e seus ataques.
- Lore do jogo (o usuário vai mandar).

## Decisões tomadas

- **2026-11-28** — Engine Godot 4.7.2, linguagem GDScript.
- **2026-11-28** — Conceito: boneco de neve derretendo que desliza pelo mapa coletando sorvetes para sobreviver.
- **2026-11-28** — Desenvolvimento em fases (ver tabela acima). Plano aprovado pelo usuário.
- **2026-11-28** — Gameplay rápido (inspiração Sonic) com fases lineares de uma direção (inspiração Metal Slug).
- **2026-11-28** — Movimento WASD com velocidade base + boosts temporários (morros, água congelada, sorvetes de certos sabores).
- **2026-11-28** — Derrete com o tempo; ataques inimigos aceleram; derretimento é só visual.
- **2026-11-28** — Dash existe e custa vida.
- **2026-11-28** — Pixel art, sem sprites por enquanto.
- **2026-11-28** — Só PC/teclado por enquanto; usar Input Map para facilitar controle no futuro.
- **2026-11-28** — Controles: A/D andam (só com tecla pressionada, exceto ladeira que desce sozinho), W pula, S abaixa/acelera descida em ladeira, Espaço + A/D = dash.
- **2026-11-28** — Resolução base 480x270.
- **2026-11-28** — Dash: Espaço sozinho não faz nada; dash permitido no chão e no ar.
- **2026-11-28** — Dash começa com valores provisórios: 1 dash por pulo, custo pequeno de vida. Ajustar jogando.
- **2026-11-28** — Lore registrada em `docs/lore.md`. Poucas fases; fase 1 = rua da criança (tutorial, cachorros, ladeiras, CIA aparece no final).
- **2026-11-28** — Fase 0 concluída e confirmada pelo usuário no editor.
- **2026-11-28** — Foco só na fase 1 do jogo, sem CIA: fugir de cachorros e não derreter.
- **2026-11-28** — Sorvetes: chocolate (cura) e morango (cura + boost). Caminhão de sorvete = checkpoint. Abertura ao lado da poça da Ms Snowman.
- **2026-11-28** — Câmera segue o boneco, movimento livre nas duas direções (provisório).
- **2026-11-28** — Git: o repositório é `Mr-Snowman-Sidescroller/` (clonado do GitHub pelo usuário, branch `main`). Commits e pushes só com autorização do usuário.
