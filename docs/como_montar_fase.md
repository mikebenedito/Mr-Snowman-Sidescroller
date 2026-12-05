# Como montar a fase no Godot

A fase 1 fica em `scenes/level_1/street_level.tscn`. Abra ela no editor (clique duplo no painel **FileSystem**).

## 1. Pintar o terreno (tiles)

1. No painel **Scene** (à esquerda), clique no nó **Terrain**.
2. Embaixo da tela abre a aba **TileMap**. Ali aparece a paleta com os blocos coloridos.
3. Clique num bloco da paleta e pinte na tela com o **botão esquerdo**. O **botão direito** apaga.
4. Peças com mais de um bloco (ladeiras suaves, curvas): na paleta, **clique e arraste** por cima da peça inteira para pegar todos os blocos dela de uma vez, e aí clique uma vez na tela.

Ferramentas úteis (barra em cima da paleta): **Pintar** (D), **Linha** (L), **Retângulo** (R), **Balde** (B), **Conta-gotas** (P), **Borracha** (E).

Cada bloco tem **16x16 pixels**. A tela do jogo mostra **30 blocos de largura e ~17 de altura**.

### Os blocos (cores provisórias até a arte final)

| Cor | Peça | Tamanho | Para quê |
|---|---|---|---|
| Cinza escuro | Cheio | 1x1 | Preencher embaixo do chão (terra/asfalto) |
| Verde | Plano | 1x1 | Chão reto (o topo claro é onde o boneco pisa) |
| Laranja | Ladeira 45° | 1x1 | Ladeira íngreme (uma para cada lado) |
| Vermelho | Teto 45° | 1x1 | Teto inclinado (parte de baixo de algo) |
| Bege (fino) | Plataforma | 1x1 | **Mão única:** pulando por baixo, o boneco atravessa; por cima, ele pisa e anda. Pinte vários lado a lado. Não precisa de bloco cheio embaixo |
| Amarelo | Ladeira suave | 2x1 | Sobe 1 bloco a cada 2 |
| Azul claro | Ladeira bem suave | 4x1 | Sobe 1 bloco a cada 4 — embalo longo |
| Roxo | Vale pequeno | 2x1 | Curva côncava: começa plana e termina a 45° |
| Rosa | Vale grande | 4x2 | Igual, maior. **Sair do topo dela lança o boneco** |
| Verde-água | Morro pequeno | 2x1 | Curva convexa: começa a 45° e termina plana |
| Marrom | Morro grande | 4x2 | Igual, maior |
| Mesmas cores, mais escuras | **Versões de cabeça para baixo** | iguais às de cima | Tetos de todas as ladeiras e curvas (ficam logo acima/abaixo da peça original na paleta), mais o **teto reto** (verde-escuro). Para tetos, túneis, viradas e o visual de loops |

**Combinações:**
- **Descida suave e bonita:** morro (de cima) + vale (de baixo), ex.: marrom + rosa.
- **Vale em U:** vale descendo + chão plano + vale subindo.
- **Rampa que lança (kicker):** vale subindo e, logo depois do topo, um **buraco**. Rampa + W = pulo gigante.
- Sempre pinte **blocos cheios embaixo** das ladeiras e curvas, senão fica um "buraco" por baixo.

> **Curvas íngremes (estilo Sonic):** andando normal, o boneco sobe ladeiras até ~50°. Se ele chega **rápido (200+)** numa curva que fica mais íngreme que isso (os quartos de loop), ele **gruda** e segue a curva: parede, teto, meio-loop, half-pipe. A gravidade freia na subida e acelera na descida. Quando a curva acaba, ele voa na direção em que estava indo. No teto, se estiver devagar (menos de 250), descola e cai. Apertando W grudado, ele pula para fora da curva. Só gruda nas **peças de loop** (rampas, paredes e degraus normais não grudam).
> O trilho automático só liga com os **4 quartos inteiros**. Com um quarto faltando (meio-loop), quem faz a volta é a física de grudar.
> Ex.: meio-loop com 3 quartos (sem o de baixo de trás) precisa de ~650 de velocidade para passar pelo teto.

### Loop com colisão (4 quartos de círculo, cinza-azulado)
Na paleta, embaixo de tudo, tem um **bloco 10x10 com um buraco redondo**, feito de **4 quartos** de 5x5 blocos (os de cima mais escuros). Todos têm colisão.
1. Pegue o loop inteiro (clique e arraste por cima dos 4 quartos) ou um quarto de cada vez, e pinte.
2. Os 4 quartos têm que ficar **na mesma posição da paleta** (formando o círculo).
3. O **chão (verde) fica logo embaixo** da última linha do loop, **plano**, e continua antes e depois dele.
4. **Não pinte nada** encostado nas laterais de baixo do loop (é por ali que o boneco entra e sai).
- **Funciona nos dois sentidos**, sozinho: com o loop completo, o jogo coloca o trilho (SpeedLoop) por cima quando começa.
- **Rápido (380+)** → dá a volta inteira com a própria velocidade e sai do outro lado.
- **Devagar** → sobe um pouco da curva e escorrega de volta. Se ficar parado no fundo, um **dash** (ou slide) já faz ele dar a volta.
- **Como ele entra:** o boneco **atravessa o quarto de baixo de trás** (o lado de onde veio) e **bate no da frente** (o lado para onde está indo), igual ao Sonic.
- **Pedaços soltos** (ex.: só os 2 de baixo = half-pipe; um quarto = parede curva) funcionam como chão normal, sem trilho. Atenção: os quartos de baixo seguem a mesma regra de "atravessa o de trás".

> **Loop com desenho próprio:** o boneco não corre de cabeça para baixo com a física normal — quem faz ele dar a volta é o nó **SpeedLoop**. Para um loop com outro formato/tamanho: pinte o loop com as peças (de chão embaixo, de teto em cima), coloque um `speed_loop.tscn` por cima e **desligue `show_track`** no Inspetor. No editor aparece uma linha amarela fina mostrando por onde o boneco passa (os pés): ajuste o `radius` e a posição até a linha encostar nos seus tiles. O loop do SpeedLoop é um círculo (raio padrão 80 px = 5 blocos).

## 2. Colocar objetos (arrastar e soltar)

Os objetos ficam separados por fase: `scenes/level_1/` (rua) e `scenes/level_2/` (aeroporto), cada uma com as subpastas `obstacles/`, `enemies/`, `collectibles/`, `checkpoints/` e `parts/`. Onde a tabela diz `level_N`, o objeto existe nas duas fases: use o da pasta da fase que você está montando (são cópias independentes).

No painel **FileSystem**, arraste a cena para a tela. Depois, no painel **Scene**, arraste o objeto para dentro da "gaveta" certa (só para organizar; funciona em qualquer lugar).

| O quê | Cena | Gaveta | Ajustes no Inspetor |
|---|---|---|---|
| Sorvete de chocolate | `scenes/level_N/collectibles/ice_cream.tscn` | IceCreams | — |
| Latinha de Soda | `scenes/level_N/collectibles/soda_can.tscn` | IceCreams | Sugar Rush: `rush_duration` (3 s), `acceleration_multiplier` (4), `rush_run_speed` (400) |
| Caminhão (checkpoint) | `scenes/level_1/checkpoints/ice_cream_truck.tscn` | Checkpoints | `facing` (Direita/Esquerda) |
| Lata de lixo / caixa de correio | `scenes/level_1/obstacles/trash_can.tscn` / `mailbox.tscn` | Obstacles | — (atropela acima de 300 de velocidade) |
| Carro (plataforma) | `scenes/level_1/obstacles/car.tscn` | Obstacles | `car_color` |
| Churrasqueira | `scenes/level_1/obstacles/grill.tscn` | Obstacles | — |
| Loop | `scenes/rails/speed_loop.tscn` | Rails | `direction`, `radius`, `min_speed`, `show_track` |
| Descida com curva (liga linhas) | `scenes/rails/speed_loop.tscn` | Rails | `shape` = DROP_TURN, `drop_height`, `min_speed` 20, `ride_min_speed` 420 |
| Zona de queda (fundo de buraco) | `scenes/level_N/parts/kill_zone.tscn` | KillZones | tamanho no `CollisionShape2D` → `Shape` → `Size` |
| Fala quando passa | `scenes/level_N/parts/dialogue_trigger.tscn` | Triggers | `dialogue_id`, `pause_game` |
| Dica na tela | `scenes/level_N/parts/hint.tscn` | Hints | `text` = chave (ex.: `HINT_JUMP`); `appear_distance` = só aparece com o boneco a essa distância (0 = sempre visível); `disappear_distance` = some de vez quando ele se afasta (0 = nunca some). O `disappear_distance` nunca pode ser menor que o `appear_distance`, senão a dica some assim que aparece |
| Cachorro | `scenes/level_1/enemies/dog.tscn` | Enemies | `start_marker`, `stop_marker`, `hidden_until_start`, `follow_up_platforms` |
| Cerca (onde o cachorro para) | `scenes/level_1/parts/fence.tscn` | Enemies | — |
| Cenário (casa, poça, placa, cone, rampa de madeira, ônibus, ponto) | `scenes/level_N/parts/prop.tscn` | Props | `kind`, `flip_h` |
| Churrasqueiro (vira o hambúrguer) | `scenes/level_1/parts/griller.tscn` | NPCs | `facing`; deixe os pés a **16 px** do meio da churrasqueira. `run_along_grills` = corre pela fileira de churrasqueiras em volta dele virando todos os hambúrgueres (`run_speed`). A fala aparece com o boneco a até `speech_distance` px |
| Pessoa (carteiro, agentes, motorista, atendente) | `scenes/level_N/parts/npc.tscn` | NPCs | `kind`, `facing`, `holding_ice_cream` |
| **Aeroporto (fase 2):** | | | |
| Quiosque de sorvete (checkpoint) | `scenes/level_2/checkpoints/ice_cream_kiosk.tscn` | Checkpoints | igual ao caminhão |
| Agente que persegue | `scenes/level_2/enemies/agent.tscn` | Enemies | `who` (Jones = rápido e cansa logo; Brown = mais lento e joga malas), `start_marker`, `stop_marker`, `hidden_until_start`. Grita "PARADO!" quando para no `stop_marker`; corre um tanto e para ofegante. **Números de todos os Jones / todos os Brown:** clique duplo em `scenes/level_2/enemies/agent_jones.tres` ou `agent_brown.tres` (velocidade, `run_blocks` = blocos que corre antes de cansar, `rest_time`, malas: intervalo, alcance, dano, empurrão). Para um agente diferente dos outros, ponha outro arquivo no campo `stats` dele |
| Multidão (freia o boneco) | `scenes/level_2/obstacles/crowd.tscn` | Obstacles | `width`, `max_speed` (90), `seed_value` (troca as pessoas; cada multidão já sai diferente pelo nome). Com o boneco perto, alguém comenta ("Nossa, mas que demora..."); só a multidão mais perto fala. `comments` desliga, `speech_distance` = distância. Dá para pular por cima ou passar de dash |
| Esteira rolante | `scenes/level_2/parts/walkway.tscn` | Obstacles | `width`, `speed` (+ = leva para a direita, − = para a esquerda). A origem é a ponta esquerda |
| Escada rolante (45°) | `scenes/level_2/parts/escalator.tscn` | Obstacles | A origem é o **pé da escada** (embaixo, no chão). `steps` = quantos degraus de 16 px (sobe `steps × 16` px), `slope` = lado do topo (RISES_RIGHT / RISES_LEFT), `direction` = UP (sobe) / DOWN (desce), `speed` (120). Tem chão próprio: não precisa pintar tile embaixo; o topo precisa de um chão (tile) na altura certa. Parado, a escada leva o boneco; andando a favor soma; contra, perde velocidade. Não escorrega; para descer mais rápido, só pulando. **Pessoas na escada:** `people` (-1 = sorteia 1 a 3; 0 = ninguém) e `people_seed` (troca quem aparece). Só desenho, não colidem; ao chegar no fim andam um pouco e ficam paradas; voltam quando o boneco morre |
| Esteira de malas | `scenes/level_2/parts/baggage_belt.tscn` | Obstacles | Reta, no nível do chão: a origem é a **ponta esquerda**, em cima do chão. `blocks` = comprimento (blocos de 16 px), `direction` (RIGHT/LEFT), `speed` (120). Mesmo movimento da escada rolante: parado é levado, a favor mais rápido, contra mais devagar (vale para agentes e bichos). Malas passando (só desenho, entram e saem pelas cortinas das pontas): `bags` (-1 = sorteio, ~1 a cada 4 blocos; 0 = nenhuma) e `bags_seed` |
| Mala (atropela) / pilha de malas / carrinho | `scenes/level_2/obstacles/suitcase.tscn` / `suitcase_pile.tscn` / `luggage_cart.tscn` | Obstacles | Cor e estilo (lisa, rígida, cinta, adesivos, faixa) **sorteados pelo nome do nó**: cada cópia sai diferente. `look` = escolha um número (0, 1, 2...) até gostar; `use_car_color` + `car_color` = cor fixa |
| Gente dormindo no chão (pular) | `scenes/level_2/obstacles/sleeper.tscn` | Obstacles | Pele, cabelo, roupa, travesseiro (mochila, travesseiro de pescoço, mala) e extra (boné, fone, cobertor, jornal na cara) sorteados; `look` e `use_car_color` iguais aos da mala |
| Rato (persegue e morde) | `scenes/level_2/enemies/rat.tscn` | Enemies | **Território:** arraste uma Area2D (máscara 2, com forma) cobrindo o lugar onde ele mora (ex.: `Triggers/RatDuct`, o duto) e ligue no campo `chase_area`: ele só persegue com o boneco dentro dela e volta para casa quando o boneco sai. Sem área: **mesma lógica do cachorro** (mesmos campos: `start_marker`, `stop_marker`, `hidden_until_start`, `follow_up_platforms`...). Mais rápido (220), pula menos, mordida mais fraca (6% + empurrão). Esperando, fica em pé cheirando o ar; grita "IIC IIC!" ao parar |
| Painel de voos (partidas) | `scenes/level_2/parts/departures_board.tscn` | Props | Só visual, atrás do boneco. Mostra "CAIRO — AGORA (pisca) — portão 8" e "POLO NORTE — 10 MIN — portão 7" no idioma do jogo. Origem no chão (pé do poste), painel ~110 px acima |
| Carrinho de bagagem / fileira de cadeiras (plataformas) | `scenes/level_2/obstacles/luggage_cart.tscn` / `chairs.tscn` | Obstacles | — |
| Cenário do aeroporto | `scenes/level_2/parts/prop.tscn` | Props | `kind` = AIRPORT_DOORS, INFO_DESK, GATE (placa com Label filho), SECURITY, JET_BRIDGE, PLANE |

**Origem dos objetos = no chão:** posicione a base do objeto em cima da linha do chão.

### Cachorro, passo a passo
1. Arraste o `dog.tscn` para onde ele fica esperando.
2. Crie o ponto de início: clique com o botão direito na gaveta **Enemies** → *Add Child Node* → **Marker2D**. Posicione onde o boneco tem que passar para o cachorro começar a correr.
3. Arraste a `fence.tscn` para onde ele deve parar.
4. Selecione o cachorro e, no Inspetor, ligue `start_marker` no Marker2D e `stop_marker` na cerca.
Funciona para a direita e para a esquerda (o cachorro corre do início em direção à cerca).

**Cachorro que sobe atrás do boneco:** no Inspetor, em *Subir plataformas*, ligue `follow_up_platforms`. Ele guarda onde o boneco pisou e pula de plataforma em plataforma pelo mesmo caminho. Nesse modo o `stop_marker` pode ser um **Marker2D em cima de uma plataforma** (no lugar da cerca): o cachorro para ao pisar nela (ou se chegar mais alto, perto dela). Ex.: `Dog3` aparece depois do carteiro (`DogStartAfterMailman` + `hidden_until_start`) e para em `DogStopPlatform2`.

### Buracos
Embaixo de todo buraco, coloque uma **zona de queda** (`kill_zone.tscn`) cobrindo a largura do buraco, um pouco abaixo do chão.
É obrigatório se tiver outra parte do mapa embaixo (zigue-zague). Num mapa de uma linha só, quem cair para fora do mapa morre sozinho.

### Loop e descida com curva
- **Loop:** a origem (bolinha amarela no editor) fica **no chão, na entrada**. O chão embaixo do loop é você que pinta (plano).
- **Descida com curva:** a origem fica no chão da linha de cima, logo antes da quina. O chão da linha de cima deve **acabar** ~40 px depois da origem. A linha de baixo fica `drop_height` pixels abaixo, e o boneco sai indo para o **outro lado**. Coloque um **Loop** virado para esse lado logo na saída (ex.: descida para a direita → loop com `direction` Esquerda).

### Falas disponíveis (`dialogue_id`)
`melting` (derretendo), `dog1` (primeiro cachorro), `mailman` (carteiro), `cia_truck` (agentes no caminhão, use `pause_game` desligado).
Automáticas (não precisa gatilho): `intro` (começo, se existir a poça), `first_ice_cream` (primeiro sorvete), `bus` e `cia_call` (final).
Fase 2: `airport_info` (atendente, gatilho `Triggers/Info`); automáticas: `airport_agents`, `corner_threat`, `corner_shot`, `board`, `airport_end` (ver o topo do `level_2.gd`).

### Dicas disponíveis (`text`)
`HINT_MOVE`, `HINT_JUMP`, `HINT_SLOPE`, `HINT_SLIDE`, `HINT_DASH`, `HINT_SODA`, `HINT_RAMP`, `HINT_KEEP_MOVING`, `HINT_LOOP`, `HINT_CROWD`, `HINT_WALKWAY`, `HINT_CHUTE`.
(As dicas com tecla — mover, pular, descer, dash, slide, rampa — mostram sozinhas as teclas do esquema de controles que o jogador escolheu.)

### Final da fase (ônibus)
- Em **Props**: um `prop.tscn` com `kind` = BUS chamado **Bus**, e outro com `kind` = BUS_STOP.
- Na raiz da cena (fora das gavetas): `scenes/level_1/parts/bus_stop_trigger.tscn`, com o nome **BusStopTrigger**, no ponto de ônibus.
- Opcional: um Node2D chamado **EndAgents** (na raiz) com dois `npc.tscn` dentro (agentes Jones e Brown), um pouco antes do ponto. Eles aparecem no final e ligam para o chefe.

## 3. Testar
Aperte **F6** (roda a cena aberta) ou **F5** (roda o jogo todo). Salve com **Ctrl+S** antes.

## Regras que ajudam o jogo a ficar fluido
- Depois do fim de uma descida: ~400 px (25 blocos) livres antes de obstáculos.
- Antes de buraco: ~300 px (19 blocos) livres.
- Obstáculos com ~300 px entre si.
- Depois do pouso de uma rampa: ~500 px livres (o boneco chega muito rápido).
- Para o loop: o boneco precisa chegar a **380+** de velocidade (descida antes, slide ou dash).

## Menu de pausa (ESC)
Durante o jogo, **ESC** abre o menu: continuar, **derretimento ligado/desligado** (só para testar o mapa: desligado, o boneco não perde vida; buraco continua matando), **voltar ao último checkpoint** (igual a morrer: sorvetes, cachorros e obstáculos voltam como estavam no checkpoint) ou **recomeçar do início**. Escolhe com W/S ou setas + Enter, ou com o mouse.

## Falas e cenas desligadas
Por enquanto as falas e cenas estão **desligadas** (o jogo começa direto e o ponto de ônibus vai direto para a tela de fim).
Para religar: em `scripts/settings.gd`, mude `cutscenes_enabled` para `true`.

## Câmera
Os limites da câmera saem do tamanho do que você pintou. Enquanto monta, a opção **`camera_follow_everywhere`** (selecione o nó **StreetLevel**, a raiz da cena, e veja no Inspetor) fica **ligada**: a câmera segue o boneco para qualquer lugar, mesmo fora do mapa. Quando a fase estiver pronta, **desligue**: a câmera para nas bordas e não mostra o "vazio" de fora.

## Andar de baixo
- Quem cair do mapa morre **300 px abaixo do bloco mais baixo pintado**. Ao pintar o andar de baixo, isso desce junto, sozinho.
- Buraco no andar de cima que **leva** ao andar de baixo: não coloque zona de queda. Buraco que **mata**: coloque uma `kill_zone.tscn` embaixo dele (senão o boneco só cai no andar de baixo).

## Cenário do aeroporto (fase 2)
Arrastar da pasta `scenes/level_2/` para dentro da cena (ex.: na gaveta `Props` ou `NPCs`):
- **Pessoas** (só cenário, o boneco passa por elas): `parts/person.tscn` (1), `parts/people_pair.tscn` (2), `parts/people_trio.tscn` (3). No Inspetor: `mode` = parados conversando ou andando de um lado para o outro (`walk_range`, `walk_speed`); `seed_value` troca as roupas; `count` 0 = sorteia 1 a 3.
- **Zelador**: `parts/janitor.tscn`, passando o mop. O **balde** vem junto (filho `Bucket`) e é obstáculo: rápido o boneco derruba, devagar bloqueia. Para mexer o balde separado: botão direito no zelador > "Filhos Editáveis". `walk_range` > 0 faz ele andar devagar enquanto passa o mop. Balde sozinho: `obstacles/bucket.tscn`.
- **Porta** (só cenário): `parts/door.tscn`. `door_style` = funcionários, banheiro ou vidro; `door_open` = aberta.
- **Zelador com vassoura** (sem balde): `parts/janitor_broom.tscn`. `working` desligado = parado segurando a vassoura.
- **Placa de chão molhado** (`obstacles/wet_floor_sign.tscn`) e **cone** (`obstacles/cone.tscn`): obstáculos que o boneco derruba se estiver rápido (devagar, bloqueiam).

### Emboscada dos agentes (fase 2)
Um agente pode sair de uma porta na frente do boneco: coloque uma porta (`parts/door.tscn`), um agente
(`enemies/agent.tscn`, `who` = Extra para ter outra cara) com `hidden_until_start` ligado, um gatilho
(`start_area`) antes da porta e, no Inspetor do agente (grupo "Perigo"), ligue `ambush_door` nessa porta.
Quando o boneco passa pelo gatilho, a porta abre e o agente sai correndo atrás dele.
