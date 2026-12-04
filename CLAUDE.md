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
- **Git: NUNCA fazer commit sem perguntar antes.** Sugira o commit (com a mensagem) ao final de cada etapa e espere o "ok". **Quando o usuário pedir um commit, já fazer o push para o GitHub junto** (sem perguntar de novo).
- **Controles: nunca ler teclas diretamente no código** (`KEY_W` etc.). Sempre usar ações do Input Map (`Input.is_action_pressed("move_right")`), para que suporte a controle possa ser adicionado depois só no mapeamento.

## O jogo

Sidescroller 2D em **pixel art**. O personagem é um **boneco de neve que está derretendo** e precisa **deslizar pelo mapa coletando sorvetes para sobreviver**.

### História

Lore completa em [`docs/lore.md`](docs/lore.md). Resumo: Ms Snowman derrete no fim do inverno e diz que eles vão se reencontrar "no Polo Norte". Mr Snowman leva isso ao pé da letra e parte para lá antes de derreter, perseguido pela CIA, que quer levá-lo para a Área 51. Ele passa pelo Egito (pegou o avião errado), é capturado, foge da Área 51 com ajuda de alienígenas, atravessa as nuvens e reencontra Ms Snowman no Polo Norte no Natal.

### Fases do jogo (poucas fases)

O jogo terá **poucas fases**. As fases depois da 1 serão definidas conforme o projeto avança.

1. **Rua da casa da criança (tutorial):** Mr Snowman começa a andar, foge de **cachorros** e desliza nas **ladeiras da rua**. No final ele **pergunta a uma pessoa a direção do Polo Norte**, segue nessa direção, e **agentes da CIA o avistam e começam a persegui-lo**. Fim da fase.
   - **Roteiro completo:** [`docs/roteiro_fase1.md`](docs/roteiro_fase1.md) (abertura → chocolate → 1ª perseguição do cachorro → pessoa indica ônibus para o aeroporto → 2ª perseguição com placas e agentes da CIA no caminhão de sorvete → entra no ônibus → CIA chega e liga para o chefe).
   - **Obstáculos:** latas de lixo, carros, caixas de correio, churrasqueiras (estilo norte-americano) + **buracos** (cair = morrer).
   - **Abertura:** começa ao lado da **poça da Ms Snowman**.
   - **Foco atual:** só esta fase. Agentes da CIA aparecem só como **personagens do roteiro** (caminhão de sorvete e final), não como inimigos.
2. **Aeroporto:** chega de ônibus, pergunta o caminho do Polo Norte, os agentes aparecem e começa a perseguição (multidões, cadeiras, gente dormindo, malas, carrinhos); quiosques de sorvete = checkpoints; é encurralado e baleado (não se machuca, é de neve); embarca no avião errado, para o **Egito**.
   - **Roteiro:** [`docs/roteiro_fase2.md`](docs/roteiro_fase2.md). **Esboço do mapa:** `docs/mapa_fase2_esboco.png` (gerado por `tools/draw_level2_sketch.gd`).
   - **Primeira versão montada pelo Claude** a pedido do usuário (2026-12-02), seguindo o esboço: 3 andares em zigue-zague ligados por escadas rolantes (ladeiras de tile) e pelo alçapão + escorregador de bagagens. O usuário pode mexer/remontar à vontade.
3. *(a definir — candidatos pela lore: Egito, Área 51, nuvens, Polo Norte)*

### Design atual (resumo)

- **Ritmo:** gameplay rápido, inspirado em Sonic.
- **Progressão das fases:** linear (um caminho só) e a fase termina no final. A fase 1 faz **zigue-zague** (→ ← →) ligada por **loops** (ver esboço em `docs/mapa_fase1_esboco.png`).
- **Atropelar:** acima de 300 px/s, lata de lixo e caixa de correio são derrubadas (perde só 20% da velocidade). Mais devagar, bloqueiam.
- **Controles:**
  - **A / D** — andar para a esquerda / direita. O boneco **só anda quando o jogador aperta A ou D**, exceto em ladeiras, onde **desce sozinho**.
  - **W ou Espaço** — pular. **Shift** — dash na direção em que o boneco está olhando (não precisa de A/D). Sempre assim, sem esquemas.
  - **S** — abaixar; em ladeira, faz **descer mais rápido**.
  - Dash funciona **no chão e no ar**.
- **Resolução base:** **480x270** (pixel art), ampliada para a tela com escala inteira.
- **Câmera:** olha mais à frente quanto mais rápido (estilo Sonic; `camera_lookahead*` no `player.gd`). Segue o boneco, que fica livre para ir e voltar no mapa. Decidir depois, conforme o design das fases, se trava como no Metal Slug.
- **Movimento:** o boneco tem uma **velocidade base**. Ganha **boost de velocidade temporário (dura X segundos)** ao:
  - descer morros/rampas;
  - passar por certos terrenos (ex.: água congelada);
  - (a latinha de Soda dá **Sugar Rush** — ver "Coletáveis");
  - dar slide (S correndo).
  - O jogador precisa **se manter em movimento** para não perder a velocidade acumulada.
- **Dash:** custa **10% de vida** e **recarrega sozinho em 2 s** (não depende mais de sorvete). Um **indicador no HUD** mostra se o dash está disponível e a recarga.
- **Velocidade andando:** andando sempre na mesma direção, a velocidade **sobe aos poucos de 150 até 260** (~5 s). Parar, virar ou bater num obstáculo volta para 150.
- **Sem velocidade máxima:** ladeira + slide + dash se somam **sem limite**. **No chão**, sem usar essas coisas, a velocidade extra **vai caindo aos poucos** até a velocidade de corrida (~250–260). **No ar a velocidade não cai.**
- **Slide (estilo Apex Legends):** correndo, apertar **S** dá um **boost forte (+200) por ~0,4 s**; depois os +200 do slide somem rápido (o resto do embalo, ex.: da ladeira, continua). Só funciona correndo. **Recarga de 1,5 s.** **Gasta 10% de vida.**
- **Derretimento (= vida):** diminui sempre. **Parado, derrete por completo em 45 s.** **Toda ação gasta um pouquinho a mais** (andar/deslizar, pular, dash), então o jogador precisa pegar sorvetes constantemente. Ataques de inimigos fazem derreter mais rápido.
  - O efeito de derreter é **só visual** (não altera física/velocidade): o **boneco encolhe** conforme perde vida.
  - **HUD: termômetro** (canto superior esquerdo) mostra a vida como temperatura: começa embaixo/azul (gelado) e **sobe** conforme derrete.
- **Coletáveis:**
  - **Sorvete de chocolate** — o único que cura de verdade (reverte parte do derretimento). Conta no contador de sorvetes.
  - **Latinha de Soda** (vermelha, marca inventada — **nunca usar marcas reais** como Coca-Cola) — **Sugar Rush por 3 s** (+300% de aceleração, corrida até 400, golpes tiram vida mas não empurram, multidão não deixa lento, rastro vermelho e barrinha no HUD) **+ cura só 5%**. **Não conta** no contador de sorvetes.
  - (O sorvete de morango foi removido.)
- **Checkpoint:** **caminhão de sorvete**.
- **Cachorros (fase 1):** **perseguem** o Mr Snowman e **mordem**, fazendo ele **derreter** (perder vida). **Não dá para vencer o cachorro, só fugir.**
- **Cachorro:** um pouco **mais rápido que a velocidade base** — para despistar, o jogador precisa de embalo (ladeira, dash, morango).
  - **Despistar = ponto fixo da fase:** o cachorro persegue até um lugar específico (ex.: uma cerca) e para ali.
  - **Mordida:** ~10% de vida + **empurrão**; depois o boneco fica ~1 s **invulnerável (piscando)**.
- **Checkpoint (caminhão de sorvete):** ao passar, **salva o checkpoint, enche a vida e deixa o dash pronto**.
- **Churrasqueira:** encostar tira **5% de vida + empurrão**.
- **Obstáculos:** latas de lixo e caixas de correio bloqueiam (pular); **carros servem de plataforma**; **churrasqueira queima** (encostar derrete mais rápido). **Buracos = bueiros abertos/obras.**
- **Tutorial:** cada trecho ensina uma mecânica (tabela em `docs/roteiro_fase1.md`), com **dicas de tecla na tela**.
- **Ao renascer no checkpoint:** os **sorvetes voltam**, o boneco **renasce com dash** e **todos os cachorros voltam para onde começaram**, esperando de novo (decisão de 2026-12-01; antes reapareciam atrás do jogador).
- **Fluidez:** obstáculos com espaço suficiente entre si; nada logo depois do fim de uma ladeira nem logo antes de um buraco.
- **Rampas (kicker):** descida → rampa para cima → buraco grande. Sair da rampa lança o boneco para cima; **rampa + pulo = pulo gigante**.
- **Vários caminhões de sorvete (checkpoints)** ao longo da fase; só o do meio tem os agentes da CIA.
- **Falas:** ficam como estão por enquanto. No futuro, o usuário quer cutscenes em algumas partes.
- **Morte:** cair em buraco ou derreter por completo → volta para o **último checkpoint**.
- **Inimigos:** sim. Atrapalham o movimento e alguns têm ataques que aceleram o derretimento.
- **Falas:** caixa de texto na parte de baixo da tela com **retrato** de quem fala; o jogo pausa e avança com Enter (ação `ui_accept`). Falas curtas durante a ação (ex.: CIA no caminhão) podem aparecer **sem pausar**, passando sozinhas.
- **Texto das falas:** Claude escreve o rascunho, usuário revisa. Ficam em `localization/text.csv`.
- **Idiomas:** **inglês é o idioma principal**; português e espanhol também. Escolha no menu inicial (fica salva). Texto novo precisa das 3 colunas no CSV (`en`, `pt_BR`, `es`). Todo texto visível do jogo usa **chaves de tradução** (ex.: `HINT_JUMP`), nunca texto fixo no código/cena.
- **Duração da fase 1 (tutorial):** ~3 a 4 minutos para quem joga bem.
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
  - **Objetos separados por fase (2026-12-03):** `scenes/level_1/` e `scenes/level_2/` têm a cena da fase (+ `.gd`) e as subpastas `obstacles/`, `enemies/`, `collectibles/`, `checkpoints/` e `parts/`, só com as **cenas** (`.tscn`) daquela fase. Objetos usados nas duas (sorvete, latinha, dica, kill zone, gatilho de fala, prop, npc) são **cópias independentes** em cada pasta. Os **scripts dos objetos continuam compartilhados** nas pastas antigas (`scenes/obstacles/obstacle.gd`, `scenes/enemies/dog.gd`, `scenes/collectibles/`, `scenes/level_parts/hint.gd`...). Player, UI, `rails/` e `levels/test_level` (usa os objetos da fase 1) ficam como estavam. Objeto novo de uma fase vai na pasta dela.
  - `scripts/` — scripts `.gd` que não pertencem a uma cena específica (ex.: autoloads)
  - `assets/` — sprites, sons, fontes (subpastas `sprites/`, `audio/`, `fonts/`)
- **Camadas de física:** 1 = mundo (chão, obstáculos), 2 = Player, 3 = inimigos (valor 4 no `collision_layer`). Player: layer 2, mask 1. Inimigos: layer 3, mask 1 (não empurram o Player fisicamente). Áreas que detectam o Player (sorvete, hazard, checkpoint): layer 0, mask 2. Camadas 5 e 6 (valores 16 e 32) = quartos de baixo do loop de tile; o Player liga/desliga na máscara conforme o lado para onde está virado.
- Nunca editar a pasta `.godot/` (é cache gerado pelo editor).
- Se o usuário estiver com uma cena aberta no editor enquanto o Claude edita o `.tscn`, avisar para ele recarregar a cena (o editor pode sobrescrever as mudanças).

## Arquivos principais

- `roteiros_originais.txt` — só os roteiros que o usuário escreveu (fases 1 e 2), sem sugestões do Claude (pedido do usuário, 2026-12-03).

- `scenes/ui/main_menu.tscn` + `.gd` — **menu inicial (cena que abre com o jogo, `run/main_scene`)**: título, Jogar (abre `main.tscn`), **seletor de idioma** (Enter/clique = próximo; A/D ou setas = anterior/próximo) e Sair. W/S ou setas + Enter, ou mouse. Textos `GAME_TITLE`, `MENU_*`.
- `scenes/main.tscn` — o jogo; carrega a fase 1 (`street_level.tscn`). Aberta pelo botão Jogar.
- `scenes/level_1/street_level.tscn` + `.gd` — **Fase 1: A Rua (tutorial)**. Falas/cenas **ligadas** (ver decisão de 2026-12-01). `end_agents_walk`: quanto os agentes do final andam (negativo = vêm da direita). `camera_follow_everywhere` (Inspetor do nó StreetLevel, padrão ligado enquanto o usuário monta o mapa): câmera sem limites; desligar quando a fase estiver pronta. **O usuário monta o mapa sozinho** com tiles (decisão de 2026-11-30): cena nova com só o básico (céu, casa + poça, nó `Terrain` com um chão inicial, gavetas vazias `Rails/KillZones/Checkpoints/Obstacles/Enemies/NPCs/IceCreams/Triggers/Hints`, Player, HUD, EndScreen). O script se adapta ao mapa: limites da câmera e `death_y` saem de `Terrain.get_used_rect()`; abertura só se existir `Props/MsSnowmanPuddle`; final só se existir `BusStopTrigger` (+ `Props/Bus`, `EndAgents` opcionais). A versão antiga (polígonos, linha 1 do esboço) ficou só no Git (commit f8bbeee e anteriores; a linha 1 montada pelo Claude nunca foi commitada).
- `scenes/level_2/level_2.tscn` + `.gd` — **Fase 2: Aeroporto**. Abrir e apertar F6 (ainda não ligada ao fim da fase 1 nem ao menu). Script próprio (não usa o `street_level.gd`); as cenas estão explicadas no topo do `level_2.gd`: abertura (ônibus vai embora), `Triggers/Info` (atendente → agentes `Enemies/AgentsHall` aparecem e perseguem), `Triggers/Corner` (beco: `Enemies/AgentsGates` encurralam, tiro de piada, `Player.visual.wounded`; depois os blocos `chute_hatch` do Terrain somem = alçapão do escorregador, continua aberto ao morrer), `Triggers/Boarding` (portão 8, avião vai embora, `Enemies/AgentsBaggage` chegam atrasados, falas, tela de fim). Marcadores dos agentes em `Markers/`. 20 sorvetes, 3 latinhas, 3 quiosques. Terreno: andar 1 linha 12 (y=192), patamar linha 22, andar 2 linha 32 (y=512), andar 3 linha 52 (y=832); gerado uma vez por script do Claude (não há gerador no projeto).
- **Peças do aeroporto (fase 2):** `scenes/level_2/enemies/agent.tscn` + `scenes/enemies/agent.gd` (`Agent` extends `Chaser`, **script próprio** desde 2026-12-03 — ver decisão; `who` Jones/Brown, números em `AgentStats` (`scenes/enemies/agent_stats.gd`) nos arquivos `scenes/level_2/enemies/agent_jones.tres` / `agent_brown.tres`, `stats` vazio = o do tipo; estados WAITING/CHASING/RESTING/STOPPED; `stand_still()` para cenas; malas = `ThrownSuitcase` (`scenes/enemies/thrown_suitcase.gd`, Area2D criada por código, arco até o boneco, `take_hit` empurrando para onde a mala ia, some ao bater no mundo ou quando o boneco morre); desenho = `agent_visual.gd` (extends `Npc`, + `tired` suor e `holding_suitcase`)). **`Chaser`** (`scenes/enemies/chaser.gd`): base comum de `Dog` e `Agent` só com multidão (`limit_speed`), escada rolante (`enter/exit_escalator`, `move_chaser()`), `death_y` e `fell_in_hole()`; KillZone, Crowd e as fases usam `Chaser`, `scenes/level_2/obstacles/crowd.tscn` (`Crowd`: Area2D, chama `Player.limit_speed(max_speed)` a cada quadro; dash passa), `scenes/level_2/parts/walkway.tscn` (`Walkway`: leva o boneco com `move_and_collide` enquanto ele está no chão em cima), `scenes/level_2/checkpoints/ice_cream_kiosk.tscn` (`IceCreamTruck` com `style` = KIOSK), `Obstacle.Kind` novos SUITCASE (atropela), SUITCASE_PILE, SLEEPER, LUGGAGE_CART e CHAIRS (plataformas) com cenas em `scenes/level_2/obstacles/`, `Prop.Kind` novos AIRPORT_DOORS, INFO_DESK, GATE, SECURITY, JET_BRIDGE, PLANE, DEPARTURES_BOARD (painel de voos), `Npc.Kind.ATTENDANT` (+ retrato).
- `scenes/levels/test_level.tscn` — fase de teste/debug das mecânicas (abrir e apertar F6).
- `scenes/level_parts/escalator.gd` + `scenes/level_2/parts/escalator.tscn` — `Escalator` (StaticBody2D, camada 1): escada rolante de 45° com colisão própria (`steps`, `slope`, `direction`, `speed`). Uma Area2D (mask Player + inimigos) avisa quem encosta (`enter_escalator`/`exit_escalator`, no Player e no `Dog`); só conta como "na escada" se o chão tiver a inclinação dela (`Escalator.under_feet()`). Ser levado = `Escalator.carry(body, delta)`. **Agentes/cachorros também são levados** (mesmas regras) e em cima da escada não pulam (o sensor de buraco se confundia subindo a rampa; o pé da escada também não conta como parede). Na escada: **a ladeira não puxa** (tratada como chão plano), o boneco é levado com `move_and_collide(carry_velocity() * delta)` + `apply_floor_snap()` depois do `move_and_slide()` (somar na `velocity` deixava resíduo e o boneco disparava), não tem lançamento de rampa no topo, e **pular leva o empurrão horizontal** da escada. Simulação (120 px/s): parado 120 nos dois sentidos; a favor ~190–230; descendo contra uma que sobe ~90; **subindo contra uma que desce quase não sai do lugar** (~16 px/s para trás); velocidade 0 = fica parado, não escorrega.
- **Autoloads:** `Settings` (`scripts/settings.gd`: idioma — `LANGUAGES`, padrão `"en"`, `set_language()` só aplica, `cycle_language()` troca e salva em `user://settings.cfg`; opções de teste) e `Dialogue` (`scenes/ui/dialogue_box.tscn`).
- `scripts/dialogue_data.gd` — `DialogueData.LINES`: todas as conversas (`id` → lista de `[personagem, chave_texto]`). Uso: `await Dialogue.play("id", pausar)`.
- `scripts/dialogue_trigger.gd` — `DialogueTrigger` (Area2D): toca uma conversa quando o Player passa (uma vez).
- `localization/text.csv` — **todos os textos** (colunas `en`, `pt_BR`, `es`). O Godot gera os `.translation` ao importar (ignorados no git).
- `scenes/ui/pause_menu.tscn` + `.gd` — **autoload `PauseMenu`**: ESC (ação `pause`) abre/fecha. Continuar / voltar ao último checkpoint (`player.die()`, igual a morrer) / recomeçar do início (`reload_current_scene`). W/S (ações `menu_up`/`menu_down`) ou setas + Enter, ou mouse. Não abre se a árvore já está pausada (falas, tela de fim) nem com `controls_enabled` falso (cenas). Textos `PAUSE_*`.
- `scenes/ui/portrait.gd` — retratos provisórios por personagem. `scenes/ui/end_screen.tscn` + `.gd` — tela "Fase completa" com a pontuação (conta linha por linha; Enter pula a contagem e depois recomeça). **Regras dos pontos e notas em `scripts/score.gd` (`Score`).**
- `scenes/props/prop.gd` (`Prop`: casa, poça, ônibus, ponto, cone, placa) e `npc.gd` (`Npc`: carteiro, agentes Jones/Brown, motorista, churrasqueiro) — só visuais.
- `scenes/player/player.tscn` + `player.gd` — o Mr Snowman (CharacterBody2D). **Todos os números de ajuste do movimento são `@export`** no topo do `player.gd` (editáveis no Inspetor). API para as próximas fases: `apply_speed_boost(extra, duração)`, `respawn()`, `spawn_position`, sinal `dashed`.
- `scenes/player/snowman_visual.gd` — desenho provisório do boneco (substituir por sprite na Fase 6). Propriedade `flat_color` desenha o boneco como silhueta de uma cor (usada pelo rastro).
- `scenes/player/dash_trail.gd` — `DashTrail` (nó filho do Player): rastro de "fantasmas" coloridos durante o dash, estilo Celeste. Cores, intervalo e duração são `@export`. **Quando o sprite pixel art chegar, adaptar o rastro para copiar o sprite.**
- `scenes/player/melt.gd` — `Melt` (nó filho do Player): vida/derretimento. `spend()`, `heal()`, `reset()`, `ratio()`, sinais `health_changed` e `melted`. Custos são `@export`.
- `scenes/collectibles/pickup.gd` — `Pickup` (Area2D): base dos coletáveis (pegar, "pop", voltar ao morrer se pego depois do checkpoint). Cada tipo sobrescreve `_apply(player)`.
- `scenes/collectibles/ice_cream.tscn` + `ice_cream.gd` — `IceCream` (extends `Pickup`): sorvete de chocolate, cura e conta no contador.
- `scenes/collectibles/soda_can.tscn` + `soda_can.gd` — `SodaCan` (extends `Pickup`): latinha vermelha de Soda, `Player.start_sugar_rush(4.0, 3.0, 400)` + 5% de cura, não conta. Visual em `soda_can_visual.gd`.
- `scenes/collectibles/ice_cream_visual.gd` — `IceCreamVisual`: desenho provisório do sorvete de chocolate (usado também no HUD).
- `scenes/ui/hud.tscn` + `hud.gd` (`class_name Hud`) — HUD: termômetro (`thermometer.gd`), indicador de dash (`dash_indicator.gd`, floco de neve), contador de sorvetes, **tempo da fase e mortes** (canto superior direito; `elapsed_time`, `deaths`, `start_timer()`, `stop_timer()`, `Hud.format_time()`). Acha o Player pelo grupo `"player"`.
- `scripts/hazard.gd` — `Hazard` (Area2D): machuca o boneco ao encostar (`damage`, `knockback`), repete quando a invulnerabilidade acaba. Usado na mordida e na churrasqueira.
- `scripts/kill_zone.gd` — `KillZone` (Area2D, mask Player + inimigos): fundo de buraco. Player → `die()`; cachorro → `fell_in_hole()` (reaparece atrás). Necessário porque as linhas do mapa ficam empilhadas (cair não pode levar à linha de baixo).
- `scenes/enemies/dog.tscn` + `dog.gd` — `Dog`: espera → persegue 0,5 s depois que o Player passa do `start_marker` (ou do próprio cachorro, se vazio) → para no `stop_marker` (cerca) latindo. Pula obstáculos/buracos com 2 RayCasts. Quando o Player morre, volta para a posição inicial; se o cachorro cai num buraco, reaparece atrás do Player (ver "Derretimento e sorvetes"). **Linhas do zigue-zague:** o `start_marker` também só vale com o boneco até `notice_height` na vertical dele; perseguindo, se o boneco ficar a mais de `give_up_height` (400) na vertical, o cachorro desiste e volta ao início (e cair num buraco com o boneco em outra linha também só reseta). **`follow_up_platforms`** (grupo "Subir plataformas"): guarda as "pegadas" (onde o boneco aterrissou depois de o cachorro ser ativado) e pula para cada uma mais alta com pulo calculado (`_jump_to`, alcance `climb_jump_reach` 110); nesse modo o `stop_marker` é um Marker2D numa plataforma (para ao pisar perto dele, ±40 x / ±24 y, ou se estiver mais alto até 200 px dele).
- `scenes/obstacles/` — `obstacle.gd` (`Obstacle`, desenha pelo `kind`) + cenas `trash_can`, `mailbox`, `car` (plataforma), `grill` (com `Hazard` "Heat"). `fence.gd` = cerca visual usada como `stop_marker` do cachorro.
- `scenes/checkpoints/ice_cream_truck.tscn` + `.gd` — `IceCreamTruck`: checkpoint (`Player.set_checkpoint()`, enche vida, `refill_dash()`). Luz verde quando ativo.
- Player tem `take_hit(dano, from_x, knockback)` + invulnerabilidade piscando; sinal `hurt`.
- `scenes/rails/speed_loop.tscn` + `.gd` — `SpeedLoop`, trilho com dois formatos (`shape`):
  - **LOOP:** volta 360°. Origem = no chão, na entrada. `direction` (1 = entra indo para a direita, -1 = esquerda), `radius` (80), `min_speed` (380), `exit_shift`, `block_angle` (60°, parte sólida da entrada), `slide_back_speed` (220). Rápido o bastante → `Player.start_loop()` e o boneco segue a curva com a velocidade de entrada (`_process_loop`, sem física), sai do outro lado **mantendo a velocidade por `loop_exit_hold` (1 s), mesmo soltando A/D** (pedido do usuário; só freia se apertar para o lado contrário), depois o embalo normal. Lento → sobe um pedaço da parte sólida e é empurrado de volta.
  - **DROP_TURN (descida com curva):** liga uma linha à de baixo invertendo a direção: passa pela quina, desce pela parede (`drop_height`, 700) e a curva de baixo (`turn_radius`, 40) solta o boneco indo para o outro lado. Usar `min_speed` baixo (20) e `ride_min_speed` (420) para garantir o loop seguinte. Física não consegue fazer o boneco virar sozinho, por isso é trilho.
  - O caminho guarda o "para cima" do boneco em cada ponto (`up_at`); o visual gira suave (cambalhota na descida). `exit_direction()` diz para que lado ele sai. O chão antes/depois é da fase. Desenha a pista sozinho; `show_track = false` esconde a pista (para loop desenhado com tiles; no editor fica só uma linha guia).
- **Trechos para a esquerda (zigue-zague):** o `Dog` persegue na direção início → cerca (`_chase_direction()`), inclusive para começar a correr e para sentar olhando para o lado certo. `IceCreamTruck.facing` (-1 = virado para a esquerda). `Prop.flip_h` espelha qualquer prop (ex.: rampa para a esquerda). `Npc.facing`. O Player renasce olhando para o lado em que estava ao passar pelo checkpoint (`spawn_facing`). Dicas usam "A / D", servem nos dois sentidos.
- `scripts/terrain.gd` — `Terrain`: chão/plataforma que se desenha a partir do `CollisionPolygon2D` filho.
- **Tiles do terreno:** `assets/tiles/terrain_tiles.png` + `assets/tiles/terrain_tileset.tres` (16x16, camada de física 1 = mundo), **gerados** por `tools/generate_tiles.gd` (rodar `-- image`, depois `--import`, depois `-- tileset`; instruções no topo do arquivo). Cada peça é um perfil de altura, então desenho e colisão batem. Peças: cheio, plano, 45° (2 lados), teto 45° (2), suave 2x1 (2), bem suave 4x1 (2), vale côncavo 2x1 e 4x2 (plano → 45°, lança no topo), morro convexo 2x1 e 4x2 (45° → plano), **plataforma de mão única** (atlas (9,0), 5 px de espessura, `one_way`: atravessa pulando por baixo, pisa por cima; testado andando a 700), **versões de cabeça para baixo** (tetos) de todas as ladeiras e curvas, geradas por `_add_flipped()` (linhas do atlas: 2→1, 4→8, 6→10; atlas 16x12) + teto reto (10,0) + **loop com colisão em 4 quartos** (pedido do usuário em 2026-11-30, substituiu os anéis sem colisão): perfis de círculo de raio 80, 5x5 blocos cada — `loop_top_left` (0,12), `loop_top_right` (5,12) (tetos, camada 1), `loop_bottom_left` (0,17) na **camada de física 5** (valor 16) e `loop_bottom_right` (5,17) na **camada 6** (valor 32). **Troca de camada estilo Sonic:** `Player._update_loop_layers()` liga na máscara só a camada do quarto de baixo do lado para onde está virado (`facing`), então ele atravessa o de trás (entrada) e sobe pelo da frente. `SpeedLoop.spawn_from_terrain()` acha o bloco (5,21) com os outros 3 quartos no lugar certo (loop completo) e cria **dois** SpeedLoops invisíveis (um por sentido, `solid_entry` false = sem barreira, a colisão é dos tiles) no chão embaixo do centro. Pedaços soltos (half-pipe) não ganham trilho. Janela de entrada do trilho ≥ 24 px (parado no fundo, um dash já faz dar a volta). Testado: 450/700 dão a volta nos dois sentidos; 250 sobe e escorrega, para no fundo. Atlas 24x22. Cores bem diferentes por tipo (pedido do usuário). A colisão usa os pontos exatos onde a superfície cruza a borda do bloco (sem isso o boneco enganchava nas emendas). **Não editar o .tres/.png à mão: mudar o gerador e rodar de novo** (as coordenadas no atlas das peças existentes não podem mudar, senão o mapa pintado quebra).
- `scenes/level_parts/` — cenas prontas para arrastar na fase: `kill_zone`, `dialogue_trigger`, `hint`, `fence`, `prop`, `npc`, `griller`, `bus_stop_trigger`. Formas com `resource_local_to_scene` (cada cópia tem o seu tamanho).
- `docs/como_montar_fase.md` — **guia para o usuário** montar a fase no editor (pintar tiles, tabela de peças, onde arrastar cada objeto, cachorro passo a passo, buracos, loops, falas/dicas disponíveis, final, regras de fluidez). Manter atualizado quando surgir peça/objeto novo.
- `scenes/levels/test_level.tscn` — fase de teste do movimento, com painel de debug (velocidade, embalo, dash).

### Como o movimento funciona (Fase 1)
- **Embalo:** ao passar da velocidade base (ladeira, dash, boost), o boneco mantém a velocidade extra por `momentum_hold_time` (1,2 s) enquanto o jogador continuar segurando a direção; depois perde devagar. Soltar as teclas freia rápido.
- **Ladeira:** puxa o boneco para baixo mesmo sem input; segurar **S** multiplica a força (desce mais rápido).
- **Abaixar (S) no plano:** o boneco fica baixo (colisão menor) e desliza até parar, sem acelerar.
- **Pulo:** segurar W/Espaço = pulo completo (~68 px); toque rápido = pulo baixo (~32 px). Tem *coyote time* e *jump buffer*.
- **Dash:** 420 px/s por 0,16 s, sem gravidade. Recarga de 2 s (`dash_cooldown`); `refill_dash()` deixa pronto na hora (checkpoint, renascer). HUD lê `dash_ready_ratio()`.
- **Velocidade de corrida:** `_run_speed` sobe de `base_speed` (150) até `max_run_speed` (260) a `run_speed_gain` (22/s) enquanto anda para o mesmo lado no chão. Volta a 150 ao parar, virar, bater numa parede ou levar golpe.
- **Slide:** S apertado no **chão plano** (na ladeira S continua sendo "descer mais rápido", sem custo) com velocidade ≥ `slide_min_speed` (120): +`slide_boost` (200) por `slide_duration` (0,4 s), depois só esses +200 somem rápido (`slide_end_decay`, até `_pre_slide_speed`). Recarga `slide_cooldown` (1,5 s). Custa `melt.slide_cost` (10%). Mostra o rastro colorido (`DashTrail`) e emite `slid`.
- **Sem limite de velocidade:** `max_speed = 0` (= sem limite; `_cap()` aplica se for > 0). Velocidade acima da de corrida cai a `momentum_decay` (150/s) **só no chão** e só depois do `boost_timer`. No ar não cai. Teste: ladeira 862 + slide → 1062 + Soda → 1212; no chão volta a 260 em ~6 s.
- Custos: dash e slide 10% cada (`melt.dash_cost`, `melt.slide_cost`).
- **Abaixado (S) rápido no plano:** desliza mantendo o embalo (não freia).
- **Rampa:** subindo uma ladeira que termina num buraco, ao sair do topo o boneco é lançado (`ramp_launch_multiplier`). Pular na rampa soma a força dela ao pulo (`ramp_jump_bonus`) = pulo gigante. A rampa é "lembrada" por 0,12 s (na quina do topo o chão parece outro).
- **Lançamento da rampa natural:** `ramp_launch_multiplier` = 1.0 (antes 1.5; o usuário achava que o boneco "pulava" no fim da rampa que acaba no vazio). Sai na inclinação da rampa.
- **Curvas estilo Sonic (`_on_surface`):** subindo a ≥ `stick_min_speed` (200) uma curva do terreno (TileMapLayer) que vira "parede" (normal com y entre -0.7 e -0.05, ou seja, mais íngreme que ~45–50° e não vertical), `_try_stick_to_curve()` gruda o boneco. `_process_surface()` anda pela superfície (2 raios em `_probe_surface()` dão posição e inclinação), gravidade ao longo da tangente. Solta: sem superfície → voa com a velocidade (borda de half-pipe/meio-loop); teto (normal.y > 0.3) abaixo de `ceiling_min_speed` (250) → cai; inclinação < `surface_exit_angle` (40°) → física normal. Pular solta da curva, para fora dela. **Só gruda nas peças de loop** (atlas linha ≥ 12, `LOOP_ATLAS_FIRST_ROW`; o bloco é achado pelo ponto de contato, porque o Godot agrupa a colisão dos tiles) — sem isso grudava em quina de buraco. Ao descolar, `_leave_surface()` afasta o corpo da superfície (o corpo em pé entra na parede e o Godot empurrava para fora do loop). `spawn_from_terrain` exige as pontas dos 4 quartos (um bloco solto do quarto de baixo fazia um meio-loop virar "completo" e o trilho andava no ar). O loop completo continua usando o trilho (SpeedLoop pega antes, na entrada). Testado: meio-loop de 3 quartos passa pelo teto a ≥650; rampas de 45° e rampa contra parede não grudam; o quase-loop do usuário no começo da fase 1 passa a 700+.
- **Quina do topo:** a memória da rampa guarda o lançamento **mais forte** durante 0,12 s (na quina o chão parece plano e enfraquecia o lançamento — apareceu com os tiles).

### Regras de level design (fase 1)
- Depois do fim de uma ladeira: ≥ ~400 px livres. Antes de buraco: ≥ ~300 px livres. Obstáculos com ≥ ~300 px entre si.
- Rampa (kicker): descida 400×200 → plano 150 → rampa 90×45 → buraco de ~300–320 px → pouso ~20 px abaixo da base. Só passa com **rampa + pulo** (só a rampa não basta). Prop `RAMP` com `z_index = 1` para aparecer na frente do chão.
- Com velocidade sem limite, obstáculos logo depois do pouso de uma rampa ficam perigosos (o jogador chega a ~700 px/s): deixar ≥ ~500 px livres depois do pouso.
- Teste automático com "robô" (`sim_bot2.gd` em `%TEMP%\mr_snowman_sims`: segura D na linha 1 e A na linha 2, pula obstáculos/buracos/rampas): linha 1 completa em ~30 s de jogo, sem mortes. `sim_u.gd` testa o lançamento do U.
- **Zigue-zague:** linhas separadas por ~700 px na vertical; o fundo dos polígonos da linha 1 fica em y=1050. Todo buraco precisa de `KillZone`. Depois de um lançamento forte (U, rampa) a plataforma de pouso precisa ser longa (U + pulo a 600 px/s voa ~1.400 px).

### Derretimento e sorvetes (Fases 2–3) — valores iniciais
- Parado: 2,222%/s (45 s). Andando/deslizando: +1%/s (anda sem parar = 31 s). Pulo: 5%. Dash: 10%. Slide: 10%.
- Sorvete de chocolate: +20% de vida, conta no contador. Latinha de Soda: +5% de vida + Sugar Rush de 3 s, não conta.
- Contador de sorvetes no HUD mostra `pegos/total` (ex.: `0/41`); o total = quantos `IceCream` existem na fase (grupo `"ice_cream"`). Fase 1 montada pelo usuário tem 41.
- Boneco encolhe até 60% do tamanho (visual). Termômetro: vida cheia = líquido embaixo, azul; sobe → amarelo → vermelho, pisca abaixo de 25% de vida.
- Morrer (derreter ou cair) → renasce em `spawn_position` com vida cheia **e dash carregado**. Voltam **só os sorvetes pegos depois do último checkpoint** (os de antes ficam garantidos), e o **contador de sorvetes volta ao valor que tinha no checkpoint** (`Player.set_checkpoint()` salva posição + contagem e emite `checkpoint_reached`). Assim o total nunca passa do número de sorvetes do mapa (fase 1: 13). Vale para todos os coletáveis (`Pickup`).
- Cachorro quando o jogador morre: **sempre volta para a posição inicial e espera** (`Dog.reset()`), mesmo que já estivesse parado na cerca. Se o jogador renascer já depois do cachorro (na mesma altura), ele começa a correr 0,5 s depois. Se o cachorro cair num buraco, reaparece atrás do jogador.

## Plano em fases

Status: ⬜ não iniciada · 🟨 em andamento · ✅ concluída

| # | Fase | Objetivo | Status |
|---|------|----------|--------|
| 0 | Fundação | Criar o projeto Godot, estrutura de pastas, resolução da tela, mapeamento de controles | ✅ |
| 1 | Movimento | Boneco de neve deslizando (com inércia/embalo), pulo, gravidade, rampas, câmera seguindo. Formas simples no lugar da arte | ✅ |
| 2 | Derretimento | Barra de "gelo/vida" que cai com o tempo; o boneco encolhe visualmente; morte ao derreter por completo e reinício | ✅ |
| 3 | Sorvetes | Coletáveis que recuperam a vida; HUD mostrando vida e sorvetes coletados | ✅ |
| 4 | Fase jogável | Uma fase completa: tilemap, obstáculos/perigos, checkpoint e linha de chegada | 🟨 (fase da rua montada com roteiro, falas e cenas; testada por simulação; falta o usuário jogar, revisar as falas e ajustar dificuldade) |
| 5 | Loop do jogo | Menu inicial, pausa, tela de game over e de vitória, várias fases | 🟨 (menu inicial e pausa feitos) |
| 6 | Arte e som | Sprites/animações, cenário, efeitos sonoros e música | ⬜ |
| 7 | Polimento e exportação | Ajustes de dificuldade, efeitos visuais (partículas), exportar o executável | ⬜ |

## Para a próxima sessão

(Atualizado em 2026-11-30.)

- O **usuário está montando a fase 1 sozinho** com os tiles (guia em `docs/como_montar_fase.md`). Perguntar como está indo, se faltou alguma peça/objeto, e ajudar com problemas. Não remontar o mapa por ele.
- O usuário vai trazer **novas decisões/ideias** — ouvir antes de mexer em qualquer coisa.
- Meta de duração da fase: 3–4 min com falas.

## Perguntas em aberto

(Decisões que ainda precisam ser tomadas com o usuário. Ao serem respondidas, mover para "Decisões tomadas".)

- Travar a câmera estilo Metal Slug? (decidir junto com o design das fases)
- Quanto o sorvete cura e os valores do Sugar Rush? (ajustar jogando)
- Inimigos das próximas fases (CIA etc.) e seus ataques.
- Fase 2: o usuário jogar a primeira versão e dizer o que mudar; revisar as falas (rascunho do Claude); ligar o fim da fase 1 a ela (Enter na tela de fim / botão Jogar)?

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
- **2026-11-28** — Cachorros perseguem e mordem (mordida = derrete).
- **2026-11-28** — Dash com rastro estilo Celeste: silhuetas do boneco em tons de gelo (ciano, azul, lilás) que somem em 0,3 s.
- **2026-11-28** — Roteiro da fase 1 definido pelo usuário (`docs/roteiro_fase1.md`). Obstáculos: lixo, carros, caixas de correio, churrasqueiras; buracos mortais.
- **2026-11-28** — Ordem de trabalho: commit Fase 1 → Derretimento (Fase 2) → Sorvetes (Fase 3) → cachorro/obstáculos/buracos → montar a fase da rua com o roteiro, falas e cenas.
- **2026-11-28** — Cachorro não pode ser vencido, só despistado. Morte (buraco ou derreter) volta ao último checkpoint.
- **2026-11-28** — Sugestões aprovadas (provisório): cachorro mais rápido que a base, churrasqueira queima, carros = plataforma, buracos = bueiros/obras, dicas de tecla, uma mecânica por trecho.
- **2026-11-28** — Derretimento: 60 s parado até derreter; toda ação gasta um pouco a mais. Termômetro no HUD + boneco encolhe.
- **2026-11-28** — Dash: 3% de vida, precisa de carga dada por sorvete (máx. 1). Indicador de dash no HUD.
- **2026-11-28** — Cachorro para num ponto fixo (cerca). Mordida = ~10% + empurrão + invulnerável 1 s. Checkpoint = salva + cura tudo + dash. Churrasqueira = 5% + empurrão.
- **2026-11-29** — Falas em caixa embaixo + retrato (pausa). Claude rascunha os textos. Inglês principal + português, escolha no menu. Fase 1 com 3–4 min.
- **2026-11-29** — Falas aprovadas por enquanto (carteiro, agentes Jones/Brown). Cutscenes ficam para o futuro.
- **2026-11-29** — Renascer: sorvetes voltam, nasce com dash, cachorro volta a perseguir. Mais espaço entre obstáculos. Rampas com buraco grande. Mais caminhões de sorvete.
- **2026-11-29** — Bug corrigido: contador de sorvetes passava do total ao morrer. Agora volta ao valor do checkpoint e só voltam os sorvetes pegos depois dele.
- **2026-11-29** — Morango removido → latinha de **Soda** vermelha (boost + 5% de cura, não conta no contador). Só o chocolate cura de verdade.
- **2026-11-29** — Velocidade andando sobe de 150 até 260. Slide estilo Apex (S correndo: +200 por 0,4 s, recarga 1,5 s, sem custo).
- **2026-11-29** — Dash não depende mais de sorvete: recarrega em 2 s (continua custando 3%).
- **2026-11-29** — Repositório do GitHub está público; recomendado ao usuário deixar privado (ele mesmo muda nas Settings). Steam: Godot é MIT (sem royalties, só incluir o aviso de licença nos créditos).
- **2026-11-29** — Sem velocidade máxima (antes 480); velocidade extra cai aos poucos só no chão até a de corrida. Slide e dash gastam 10% de vida cada. Slide só no chão plano (sugestão do Claude, **aprovada pelo usuário**, para S na ladeira não gastar 10% sem querer). Câmera fica como está por enquanto. Churrasqueira após a rampa 2 movida para x=13150.
- **2026-11-30** — Repositório do GitHub fica **público** por enquanto (decisão do usuário; não lembrar mais).
- **2026-11-30** — Jogando, o usuário achou chato bater em obstáculos toda hora (vêm muito em cima, perde o embalo). Decidido:
  - **Câmera olha mais à frente quanto mais rápido** (estilo Sonic). Sem zoom out.
  - **Atropelar obstáculos pequenos** (lata de lixo, caixa de correio): rápido o suficiente → derruba e perde só um pouco de velocidade; devagar → bloqueia como hoje.
  - **Mapa da fase 1 ~2x maior** (~33.000 px), com **mais rampas** e **mais de um caminho** (pela rua e **por cima das casas**).
  - O usuário vai fazer um **esboço do mapa (imagem)** para um brainstorm antes de remontar a fase.
- **2026-11-30** — Câmera e atropelar implementados; usuário testou e **aprovou o atropelar**. Valores: atropela a partir de 300 px/s (`knock_min_speed`), perde 20% (`knock_speed_loss`); obstáculo voa girando e volta quando o boneco morre. Câmera: olha à frente `velocity * 0.25` (máx. 170 px) + compensa o atraso da suavização (a 500 px/s vê ~370 px à frente; antes ~270).
- **2026-11-30** — **Esboço do novo mapa da fase 1** (`docs/mapa_fase1_esboco.png`). Decidido:
  - Mapa em **zigue-zague** (→ ← →), ligado por **loops**. Continua um caminho só. Isso substitui a regra antiga de "sempre numa direção".
  - **Linha 1 (→):** início → 1º cachorro → descida com rampinha por cima de um buraco → trecho do carteiro com sobe e desce → "U" grande com rampa lançando para a plataforma do **1º caminhão** → buraco → **loop 1**, que desce na vertical para o **loop 2**.
  - **Linha 2 (←):** sai do loop 2 indo para a esquerda → **2º caminhão (com os agentes da CIA)** → descidinha → pulo por cima de buraco → **2º cachorro** → ladeira longa → **loop 3**.
  - **Linha 3 (→):** sai do loop 3 numa curva grande (half-pipe) para a direita → buraco → **3º caminhão** → buraco → penhasco com "U" fundo → rampa → **ônibus** (fim).
  - **Loops tipo "trilho":** entrando rápido o bastante, o boneco segue a curva sozinho sem perder velocidade; devagar, não sobe e escorrega de volta. (Antes: "Soda antes dos loops" para dar velocidade — a Soda agora só aumenta a aceleração.)
  - **Caminho por cima das casas:** fica para uma próxima versão (o usuário vai desenhar depois).
  - Ordem combinada: (1) loop trilho na `test_level` ✅ feito (testado por simulação: dá a volta a partir de 380 px/s, nas duas direções; lento escorrega de volta) → (2) adaptar cachorro/dicas/caminhão para a direção esquerda ✅ feito → (3) remontar a fase da rua seguindo o esboço, linha por linha: **linha 1 ✅ montada (falta o usuário jogar)**, linhas 2 e 3 ⬜.
- **2026-11-30** — Opção de teste no menu de pausa: **derretimento ligado/desligado** (desligado = não perde vida por nada; buraco ainda mata; continua desligado ao recomeçar). Opções de teste ficam em `static var` de `GameSettings` (`scripts/settings.gd`, class_name diferente do autoload `Settings`) porque os testes automáticos (`-s`) compilam o Player antes dos autoloads existirem.
- **2026-11-30** — **Falas e cenas desligadas** a pedido do usuário (`GameSettings.cutscenes_enabled = false`: `Dialogue.play` retorna na hora, sem abertura, ponto de ônibus vai direto para a tela de fim). Religar mudando para `true`. **Peças de loop completas** (anel 11x11) que funcionam só de pintar (`SpeedLoop.spawn_from_terrain`). Testado por simulação nas duas direções (rápido dá a volta, lento escorrega) e com foto (pés no anel).
- **2026-11-30** — Menu de pausa com ESC (continuar, último checkpoint, recomeçar). Peças de tile de cabeça para baixo (para tetos e loops desenhados). Explicado ao usuário que loop só com tiles não funciona (física não anda de cabeça para baixo): desenhar com tiles + SpeedLoop com `show_track` desligado por cima.
- **2026-11-30** — Usuário achou o mapa da linha 1 "estranho" (não era o que imaginava) e decidiu **montar o mapa ele mesmo com tiles**. Claude criou: tiles 16x16 com todos os tipos de ladeira/curva (cores bem diferentes), fase nova do zero, cenas de objetos para arrastar e o guia `docs/como_montar_fase.md`. Testado por simulação: pista com todas as peças sem enganchar (maior perda num quadro: 9), vale grande lança o boneco por cima de um buraco de 128 px. A linha 1 montada pelo Claude foi descartada. **Papel do Claude agora:** dar suporte (peças/objetos novos, ajustes, bugs) enquanto o usuário monta.
- **2026-11-30** — Usuário montou a primeira parte do mapa (commit b8ffe65). Pediu **loop feito tile por tile com colisão**, dando a volta com a própria velocidade + SpeedLoop para completar: os anéis de loop automático sem colisão foram **apagados** e trocados pelos 4 quartos com colisão (ver "Tiles do terreno"). Camadas de física 5 e 6 = quartos de baixo do loop.
- **2026-11-30** — Pulinho no fim da rampa = lançamento 1,5x da rampa que acaba no vazio → agora natural (1,0), escolha do usuário. Usuário quer **meio-loops** e curvas livres: escolheu **física estilo Sonic** (gruda em curvas íngremes com velocidade) em vez de só trilho.
- **2026-12-01** — Usuário terminou de montar a fase 1. Claude testou trecho por trecho por simulação: dá para chegar ao ônibus. Três descidas só passam segurando **S** (rampa do topo → caixa das churrasqueiras, rampa → telhado na linha 2, última rampa → ônibus). Pendências sugeridas: dicas "segure S", quina que prende em x≈500 (linha 2), testar com derretimento e cachorros.
- **2026-12-01** — Cachorros param nas cercas (pedido do usuário). Cada `Dog` tem `stop_marker` ligado a uma cerca (`DogStopFence1..4`); posições das cercas 1, 3 e 4 escolhidas pelo Claude (780, 2010 e 550), o usuário pode arrastar. Ao ligar no `.tscn` à mão, o nó precisa de `node_paths=PackedStringArray("stop_marker")`.
- **2026-12-01** — Quando o jogador morre, os cachorros sempre voltam para a posição inicial (pedido do usuário).
- **2026-12-01** — Cachorro só começa a perseguir **0,5 s depois que o boneco passa por ele** (`start_delay`). Sem `start_marker`, "passar" = cruzar o x do cachorro no sentido da perseguição, estando até `notice_height` (150 px) na vertical (senão disparava quando o boneco passava numa linha de cima). Substituiu o `activation_distance` (250 px).
- **2026-12-01** — **Tempo da fase e contador de mortes** no HUD (canto superior direito) e na tela de fim. Só zeram ao recomeçar a fase (recarregar a cena) ou completar. O tempo não conta com o jogo pausado (menu, falas) e para ao chegar no ponto de ônibus. "Voltar ao último checkpoint" no menu de pausa conta como morte (chama `die()`). Textos `STATS_TIME`, `STATS_DEATHS`.
- **2026-12-01** — Contador de sorvetes mostra **pegos/total** (ex.: `0/41`). **Latinha de Soda** não dá mais +150 de velocidade: agora **aumenta a aceleração do boneco em 50% por 1 s** (chega mais rápido na velocidade de corrida e ela sobe mais rápido). Pedido do usuário.
- **2026-12-01** — Usuário decidiu **manter o mapa da fase 1 como está**. Cachorros sobem plataformas (`follow_up_platforms`): o **1º cachorro** (`Dog`) continua parando na cerca `DogStopFence1` (x=780; usuário preferiu assim, desistiu da 4ª plataforma); o **2º cachorro** (nó `Dog3`) fica invisível e só aparece **depois de o boneco passar do carteiro** (`DogStartAfterMailman`, x=1860) e persegue até a **5ª plataforma branca** antes do caminhão seguinte (`DogStopPlatform2`, 2248,-240). Plataformas contadas de baixo para cima. Cerca `DogStopFence3` removida (não serviam mais). Testado por simulação.
- **2026-12-01** — **Último cachorro** (`Dog4`, x=239 na linha de baixo): o usuário depois **tirou a cerca** (`stop_marker` vazio) e pôs `run_speed` 180 — ele persegue até o fim da fase. O usuário também moveu o `DogStopPlatform2` para (2146,-36).
- **2026-12-01** — Usuário aprovou o mapa e pediu: **religar falas/cenas**, colocar as falas onde fizer sentido, **agentes da CIA no último caminhão** (`IceCreamTruck4`, x=45 na linha de baixo) e **ônibus no fim da fase**. Feito pelo Claude: `GameSettings.cutscenes_enabled = true`; gatilhos em `Triggers/` — `Melting` (x=270), `Dog1` (x=520, logo depois do 1º cachorro), `Mailman` (x=1790, antes do carteiro; termina com o cachorro latindo e o `Dog3` aparece logo depois), `CiaTruck` (área larga 260x100 em x=150, linha de baixo, **sem pausar**); fala do 1º sorvete: **só no primeiro sorvete pego depois de passar da cerca do 1º cachorro** (`StreetLevel.first_ice_cream_after` = `DogStopFence1`; ordem pedida pelo usuário: poça → derretendo → foge do cachorro → sorvete). Os 2 sorvetes antes do cachorro (x=372 e 610) não têm fala. Agentes `NPCs/AgentJonesTruck` (96) e `AgentBrownTruck` (116) tomando sorvete ao lado do caminhão 4. Placas `Props/SignBus1..4` (→ 1975,-32; ← 2600,336; ← 700,528; → 1700,1056; texto novo `SIGN_BUS_LEFT`). Fim: `Props/BusStop` (3330,1008), `Props/Bus` (3420,1008), `EndAgents` (3210,1008) — os agentes **aparecem com fade** no canto da plataforma (à esquerda tem um vão) e andam `end_agents_walk` = 90 px (export novo no `StreetLevel`). **Durante cenas o boneco não leva golpe** (`take_hit` ignora com `controls_enabled` falso), para o `Dog4` não empurrá-lo para o vão no final. Testado por simulação: todas as 21 falas, final e tela de fim.
- **2026-12-02** — Bug: cachorro "nascia do nada" na rampa laranja da linha do meio. Causa: o `Dog3` (linha de cima, `start_marker` em x=1860) disparava só pelo x — ao renascer no caminhão da linha do meio (x=2314) ele começava a correr lá em cima e caía na linha do meio. Corrigido no `dog.gd` (ver `Dog` em "Arquivos principais"). Testado por simulação.
- **2026-12-02** — Testadores acharam pular no W estranho. **Opção de controles no menu de pausa**: Espaço pula + Shift dash (**padrão**, escolha do Claude — fácil de trocar em `DEFAULT_CONTROL_SCHEME`) ou W pula + Espaço dash. *(Substituída no mesmo dia pelos controles únicos, abaixo.)*
- **2026-12-02** — **Dicas de tecla no começo da fase 1** (pedido do usuário): `Hints/HintMove` aparece assim que acaba a conversa da abertura; `Hints/HintJump` aparece quando o boneco chega a 50 px da 1ª lata de lixo (`Hint.appear_distance`, export novo; 0 = sempre visível). As duas **somem de vez quando o boneco se afasta 120 px** (`Hint.disappear_distance`; 0 = nunca some; pedido do usuário).
- **2026-12-02** — Mais duas dicas na fase 1 (pedido do usuário): `Hints/HintSlope` (segure S para descer a rampa mais rápido) em cima do `IceCreamTruck3` e `Hints/HintDash` (aperte SHIFT para dar um dash) em cima do `IceCream18`.
- **2026-12-02** — **Controles únicos** (pedido do usuário): W **ou** Espaço pula, Shift sozinho = dash para onde o boneco olha (`facing`). Removidos: opção de controles do menu de pausa, esquemas no `settings.gd`, textos `PAUSE_CONTROLS`/`KEY_NAME_*` e `{jump}`/`{dash}` nas dicas (o texto das teclas é fixo). Teclas só no Input Map.
- **2026-12-02** — Bug: `HintSlope` não aparecia. Pulando nas plataformas embaixo do caminhão, ela aparecia e já sumia de vez (mesmo limite vertical de 200 px para os dois). Agora aparece a até 110 px na vertical e só some a mais de 300 px (`APPEAR_HEIGHT` / `DISAPPEAR_HEIGHT` no `hint.gd`).
- **2026-12-02** — **Tempo da fase só começa depois da conversa da Ms Snowman** (`hud.start_timer()` no fim da abertura; sem abertura, conta desde o início). **Opção de derretimento removida do menu de pausa**; `GameSettings.melting_enabled` continua no código só para testes. Pedidos do usuário.
- **2026-12-02** — **Seletor de idioma no menu inicial**: inglês, português e espanhol (pedido do usuário). Espanhol traduzido pelo Claude (latino neutro, "tú"); falta alguém revisar. A escolha fica salva (decisão do Claude).
- **2026-12-02** — Mr Snowman sempre passa **na frente dos caminhões de sorvete** (pedido do usuário): `z_index = -1` na raiz de `ice_cream_truck.tscn`.
- **2026-12-02** — **Churrasqueiro** (`griller.tscn` = `Npc` com `Kind.GRILLER`): só visual, com avental, chapéu e espátula, vira um hambúrguer a cada 2,4 s. O usuário posiciona no mapa (16 px do meio da churrasqueira).
- **2026-12-02** — **Pontuação no fim da fase** (sugestão do Claude, usuário pediu para implementar e testar): sorvete 100 cada; tempo 10 por segundo abaixo de 8:00; mortes 2.000 − 50 por morte (mínimo 0) — valores afrouxados no mesmo dia (eram 20/s abaixo de 5:00 e −400), porque a partida do usuário (31 sorvetes, 5:33, 35 mortes) zerava tempo e mortes. Nota: S 8.500+ (era 8.000; o usuário tirou S com 12 mortes e pediu para subir), A 6.500+, B 5.000+, C 3.500+, D. Valores a ajustar jogando. **Recorde salvo: ainda não feito** (esperando o usuário decidir).
- **2026-12-02** — **Churrasqueiro corredor** (pedido do usuário): `Npc.run_along_grills` acha sozinho a fileira de churrasqueiras em volta e corre de uma ponta à outra, jogando o hambúrguer de cada uma para o alto. Ligado no `GrillerKing` (caixa das 21 churrasqueiras). Só visual; no editor fica parado.
- **2026-12-02** — Churrasqueiros dizem "Just grilling, man..." em texto simples em cima da cabeça, igual ao latido dos cachorros (`SpeechLabel` em `griller.tscn`, textos `GRILLER_1` a `GRILLER_8`, sorteados cada vez que o boneco chega perto, sem repetir o último; `SPEECH_COUNT` no `npc.gd`). **A fala aparece com o boneco a até 160 px (`speech_distance`) e some quando ele passa**; volta se ele voltar. Usuário testou e aprovou o corredor, que se chama **`GrillerKing`** (antes `Griller2`).
- **2026-12-02** — **Soda = Sugar Rush** (ideia do usuário; a aceleração de +50% por 1 s não fazia diferença): 3 s com aceleração 4x, velocidade de corrida até **400** (normal 260; ao acabar, cai aos poucos no chão), **imune a knockback mas ainda toma dano** (`take_hit` não mexe na velocidade), rastro vermelho (`DashTrail.rush_colors`) e barrinha no HUD (`sugar_rush_bar.gd`). Churrasqueira continua sólida. As 3 latinhas do mapa voltaram aos valores padrão.
- **2026-12-02** — **Termômetro agora sobe conforme esquenta** (pedido do usuário; antes descia junto com a vida). Foi testado ao lado do boneco e o usuário **não gostou** (tira a atenção): continua no canto superior esquerdo. **Derrete parado em 45 s** (antes 60).
- **2026-12-02** — **Derretimento mais perigoso** (mudança feita pelo usuário: o jogo é sobre derreter e não dava perigo): andar 0,5 → **1%/s**, pulo 1 → **5%**. Dash e slide continuam 10%, sorvete 20%. Usuário também tirou a `SodaCan` (368,155) e pôs a `TrashCan5` (319,527) na fase 1.
- **2026-12-02** — Usuário achou a **fase 1 pronta** ("tá top"; jogou: nota S, 8.775 pontos, 1:57, 7 mortes) e pediu para **começar a fase 2**: cena `level_2.tscn` com terreno simples e o básico para jogar (criada pelo Claude).
- **2026-12-02** — **Roteiro da fase 2 (aeroporto)** passado pelo usuário → `docs/roteiro_fase2.md`. Claude fez o **esboço do mapa** (zigue-zague descendo 3 andares por escadas rolantes, 3 quiosques, beco da cena do tiro, portões 7 e 8) e rascunhos das falas — tudo a aprovar.
- **2026-12-02** — Respostas do usuário sobre a fase 2: os agentes são **os mesmos Jones e Brown** da fase 1 (ficam como CIA, igual à lore); ele entra no portão errado porque está **rápido demais e não sabe ler**; o **tiro é só piada** (não tira vida); os agentes **perseguem em trechos, igual ao cachorro**. Usuário pediu para o Claude **tentar montar a fase** com isso: feita (ver `level_2` em "Arquivos principais"). Testada por simulação: robô chega ao avião em ~50 s de relógio sem morrer (com derretimento: termina com 91% de vida); multidão segura em ~105 px/s; esteira a favor ~2x mais rápido, contra bem devagar; agente alcança e machuca o boneco parado; alçapão abre e continua aberto ao morrer. Sorvetes reduzidos de 27 para 20 (o derretimento não pesava).
- **2026-12-02** — **Pedido de commit = commit + push** para o GitHub (pedido do usuário). Continua não commitando sem ele pedir/autorizar.
- **2026-12-03** — **Cenas dos objetos separadas por fase** (`scenes/level_1/`, `scenes/level_2/`, com subpastas), pedido do usuário; os compartilhados foram duplicados e os scripts continuam únicos. Arquivo `roteiros_originais.txt` com os roteiros do usuário.
- **2026-12-03** — **Escada rolante** (pedido do usuário; o `Walkway` girado escorregava): objeto `Escalator`, não tiles (sugestão do Claude, aprovada). Regras do usuário: parado, a escada leva o boneco; andando a favor, mais rápido; contra, perde velocidade. **Não desliza nem "surfa"**: S não faz nada especial; para descer mais rápido, só pulando. Velocidade padrão 120 (ajustar jogando). `Walkway1` da fase 2 trocado por `Escalator1` (1216,192, 14 degraus, sobe para a direita); os tiles de 45° que o usuário pintou embaixo continuam lá (não atrapalham, podem ser apagados).
- **2026-12-03** — **Agentes seguem as regras do boneco** (pedido do usuário): ficam lentos na **multidão** (`Crowd` chama `Dog.limit_speed()`, mesmo `max_speed` do boneco, 90) e são **levados pela escada rolante** (parado = levado, a favor = mais rápido, contra = mais lento). Fica no `Dog`, então vale para os cachorros também (a fase 1 não tem multidão nem escada). Simulação (escada a 120, agente a 200): subindo — escada parada 140, a favor 260, contra 20 px/s; descendo — parada 285, a favor ~340, contra 165; na multidão ~90.
- **2026-12-03** — **Agentes com script próprio** (pedido do usuário; antes eram o script do cachorro). Regras do usuário: **correm X blocos e param para descansar X segundos**; **um corre um pouco mais rápido mas cansa mais rápido** (Jones); **o mais lento joga malas** no boneco (Brown; a mala dá knockback). Números escolhidos pelo Claude, a ajustar jogando: Jones 235 px/s, 18 blocos, descansa 1,4 s; Brown 195 px/s, 32 blocos, descansa 1,1 s, mala a cada 1,8 s com o boneco a 70–260 px na horizontal (e até 96 na vertical), voo 0,65 s mirando um pouco à frente, 5% de vida + empurrão (240,170), levanta a mala 0,3 s antes (aviso) e também joga descansando. Descansando: para, suor e "*arf* *arf*" (`AGENT_TIRED`). Simulação: Jones corre ~2 s e descansa 1,4 s em ciclo; a mala do Brown acerta o boneco parado e empurra.
- **2026-12-03** — Agentes cansavam rápido demais (usuário): agora **correm ~6 s e descansam 1,4 s** os dois. Como o cansaço conta blocos: Jones **88 blocos** (235 px/s × 6 s), Brown **73 blocos** (195 px/s × 6 s), `rest_time` 1,4 nos dois. Na multidão/contra a escada demoram mais de 6 s para cansar (contam distância, não tempo).
- **2026-12-03** — **Dois eventos novos na fase 2** (pedido do usuário, que está remontando o mapa). Feitos só no `level_2.gd` (grupo "Eventos" no Inspetor do nó Level2), sem mexer no `.tscn`, porque o editor estava aberto:
  - **Agentes desistem** ao boneco entrar na `Obstacles/CrowdCheckIn5` (`give_up_area`): os do saguão (`AgentsHall`) **correm até a própria CrowdCheckIn5** (meio dela + `give_up_offset`, o segundo 24 px atrás, `give_up_spacing`) e **ficam lá parados de vez** pegando fôlego (suor + "*arf*"), sem machucar nem jogar mala (`Agent.give_up(x)`; ajuste do usuário: antes paravam onde estavam e sumiam). Não voltam a perseguir ao morrer, **a não ser que o boneco morra antes de passar por um checkpoint novo** (aí `Agent.come_back()` e o evento pode acontecer de novo; decisão do Claude).
  - **Janela** ao chegar no quiosque `Checkpoints/Kiosk2` (`window_area`): o boneco anda sozinho até `window_x` (3612, a parede cinza da direita), olha 1 s e fala `airport_window` (`WINDOW_1/2`, rascunho do Claude: "passarões de metal", "um deles deve voar pro Polo Norte"). Uma vez só; não roda com as cenas desligadas. **Depois da cena, a `Escalator2` vira só desenho** (`window_opens_escalator`, `Escalator.set_solid(false)`): o boneco atravessa ela para o outro lado (pedido do usuário; antes da cena é sólida, é por onde ele desce). Com as cenas desligadas, abre ao passar no quiosque. Continua aberta ao morrer (renasce no quiosque).
- **2026-12-03** — **Mais variedade no aeroporto** (pedido do usuário, feito pelo Claude sozinho enquanto ele estava fora):
  - **Malas, pilhas, carrinhos e gente dormindo** (`obstacle.gd`): cores e detalhes **sorteados pelo nome do nó** (cada cópia sai diferente sem mexer na cena). Malas: 16 cores, 5 estilos (lisa, rígida com frisos, cinta, adesivos, faixa) + etiqueta. Dormindo: pele, cabelo, roupa, calça, travesseiro (mochila / de pescoço / mala) e extra (boné, fone, cobertor, jornal na cara). `look` (-1 = pelo nome; 0+ = escolhido) e `use_car_color` (usa `car_color`). As cores fixas que estavam na fase (`car_color` de 3 objetos) deixaram de valer: agora tudo é sorteado.
  - **Multidões** (`crowd.gd`): sorteio pelo nome + `seed_value`; cabelo (curto, comprido, careca, boné), calça, mochila, mala de mão, celular, criança.
  - **O povo comenta** (pedido do usuário: "nossa mas que demora", "meu deus quanta gente"): texto em cima da multidão quando o boneco chega perto (`speech_distance` 100 além da borda, até 120 na vertical), sorteado entre `CROWD_1..10` sem repetir o último; só a multidão mais perto fala. `comments` desliga. Falas 3–10 são rascunho do Claude.
  - **Rato** (`scenes/level_2/enemies/rat.tscn`): usa o **script do cachorro** por enquanto (pedido do usuário), com desenho próprio (`scenes/enemies/rat_visual.gd`), corpo menor, 220 px/s, pulo -320, mordida 6% + empurrão (200,160), grito `RAT_SQUEAK`. **Não foi colocado na fase** (o editor estava aberto): o usuário arrasta onde quiser. Testado: persegue e morde.
- **2026-12-03** — **Sugar Rush (latinha de Soda) também passa pela multidão sem ficar lento** (pedido do usuário): `Player.limit_speed()` ignora durante o rush, igual ao dash. Simulação: sem rush ~105 px/s no meio do povo; com rush não freia.
- **2026-12-03** — **Rato no duto** (pedido do usuário): o rato que ele pôs na fase 2 (2847,30) mora no "duto" (vão entre o chão de cima, y=-32, e as plataformas de mão única, y=32, de x≈2400 a 3056). Opção nova no `Dog` (vale para cachorro e rato), grupo "Território": **`chase_area`** (Area2D). Com ela, só persegue com o boneco **dentro** da área; se ele sai, o bicho volta andando para o lugar dele e espera (caiu para outro andar = volta na hora); marcadores de início/fim não valem. Área `Triggers/RatDuct` (656x50 em 2728,9; desenhada em marrom no editor) criada pelo Claude, o usuário pode ajustar. Rato com `start_delay` 0,25. Simulação: boneco em cima ou embaixo do duto = rato parado; entrou = persegue; saiu = volta e senta.
- **2026-12-03** — **Painel de voos** (pedido do usuário: "CAIRO - AGORA" e "POLO NORTE - 10MIN"): `Prop.Kind.DEPARTURES_BOARD`, cena `scenes/level_2/parts/departures_board.tscn` (`z_index` -1). Painel num poste, título PARTIDAS / PORTÃO, linhas CAIRO — AGORA (vermelho, piscando) — 8 e POLO NORTE — 10 MIN (verde) — 7 (portões batem com o roteiro: ele entra no 8 por engano). Textos `BOARD_*` nos 3 idiomas. **4 painéis colocados pelo Claude** (pedido do usuário, só até o 2º checkpoint, `Kiosk3`; dali para frente nada): `Props/DeparturesBoard1` (760,192, saguão perto da atendente), `2` (1560,-32, topo da escada 1), `3` (2290,-32, andar de cima), `4` (2340,192, corredor de volta para o Kiosk3).
- **2026-12-03** — **Pessoas nas escadas rolantes** (pedido do usuário): cada `Escalator` leva **1 a 3 pessoas** (sorteado pelo nome; `people` -1 = sorteio, 0 = ninguém, 1–3 = fixo; `people_seed` troca o sorteio). Só desenho (não colidem com boneco nem agentes), paradas nos degraus no sentido da escada; no fim **andam 14–40 px e ficam paradas**. Voltam às posições iniciais quando o boneco morre (decisão do Claude). O desenho das pessoas virou `scripts/airport_person.gd` (`AirportPerson`), usado também pela multidão.
- **2026-12-03** — **Esteira de malas** (pedido do usuário): `BaggageBelt` (`scenes/level_parts/baggage_belt.gd` + `scenes/level_2/parts/baggage_belt.tscn`), reta, no nível do chão, **mesmo movimento da escada rolante** (parado = levado, a favor soma, contra perde; agentes/bichos também). Malas sorteadas passando (só desenho; `bags`, `bags_seed`), entram e saem por cortinas de borracha nas pontas. Para isso a escada e a esteira passaram a ter uma base comum **`Conveyor`** (`scenes/level_parts/conveyor.gd`: `carry`, `under_feet`, `set_solid`, sensor); Player/Chaser guardam `Array[Conveyor]` (os métodos continuam `enter_escalator`/`exit_escalator`). `Obstacle.draw_bag()` virou estática. Simulação (120): parado 120, a favor 278, contra ~40 (avança devagar), escada continua igual. A esteira antiga (`Walkway`, Area2D) continua existindo; não foi colocada nenhuma esteira nova na fase.
- **2026-12-02** — **Menu inicial** simples, só com Jogar e Sair (pedido do usuário). Visual provisório (fundo liso + título).
- **2026-11-28** — Câmera segue o boneco, movimento livre nas duas direções (provisório).
- **2026-11-28** — Git: o repositório é `Mr-Snowman-Sidescroller/` (clonado do GitHub pelo usuário, branch `main`). Commits e pushes só com autorização do usuário.
