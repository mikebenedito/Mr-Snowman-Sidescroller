# Como montar a fase no Godot

A fase 1 fica em `scenes/levels/street_level.tscn`. Abra ela no editor (clique duplo no painel **FileSystem**).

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

> O boneco não sobe paredes com mais de ~50°: use 45° no máximo.

### Loop pronto (anel cinza com setinha amarela) — é só pintar
Na paleta, embaixo de tudo, tem **dois anéis** de 11x11 blocos: seta → (loop para a **direita**) e seta ← (loop para a **esquerda**).
1. Na paleta, **clique e arraste por cima do anel inteiro** para pegar a peça toda.
2. Pinte no mapa de forma que o **fundo do anel encoste na linha do chão**: os blocos de chão (verdes) ficam logo embaixo da última linha da peça.
3. Deixe o chão **plano** embaixo do loop e um pouco antes/depois.
4. Pronto: quando o jogo começa, o loop passa a funcionar sozinho (não precisa colocar o `speed_loop.tscn`).
- O boneco precisa chegar a **380+** de velocidade; devagar ele sobe um pouco e escorrega de volta.
- O anel não tem colisão: o boneco passa "por dentro" da parte de trás, como no Sonic.

> **Loop com desenho próprio:** o boneco não corre de cabeça para baixo com a física normal — quem faz ele dar a volta é o nó **SpeedLoop**. Para um loop com outro formato/tamanho: pinte o loop com as peças (de chão embaixo, de teto em cima), coloque um `speed_loop.tscn` por cima e **desligue `show_track`** no Inspetor. No editor aparece uma linha amarela fina mostrando por onde o boneco passa (os pés): ajuste o `radius` e a posição até a linha encostar nos seus tiles. O loop do SpeedLoop é um círculo (raio padrão 80 px = 5 blocos).

## 2. Colocar objetos (arrastar e soltar)

No painel **FileSystem**, arraste a cena para a tela. Depois, no painel **Scene**, arraste o objeto para dentro da "gaveta" certa (só para organizar; funciona em qualquer lugar).

| O quê | Cena | Gaveta | Ajustes no Inspetor |
|---|---|---|---|
| Sorvete de chocolate | `scenes/collectibles/ice_cream.tscn` | IceCreams | — |
| Latinha de Soda | `scenes/collectibles/soda_can.tscn` | IceCreams | — |
| Caminhão (checkpoint) | `scenes/checkpoints/ice_cream_truck.tscn` | Checkpoints | `facing` (Direita/Esquerda) |
| Lata de lixo / caixa de correio | `scenes/obstacles/trash_can.tscn` / `mailbox.tscn` | Obstacles | — (atropela acima de 300 de velocidade) |
| Carro (plataforma) | `scenes/obstacles/car.tscn` | Obstacles | `car_color` |
| Churrasqueira | `scenes/obstacles/grill.tscn` | Obstacles | — |
| Loop | `scenes/rails/speed_loop.tscn` | Rails | `direction`, `radius`, `min_speed`, `show_track` |
| Descida com curva (liga linhas) | `scenes/rails/speed_loop.tscn` | Rails | `shape` = DROP_TURN, `drop_height`, `min_speed` 20, `ride_min_speed` 420 |
| Zona de queda (fundo de buraco) | `scenes/level_parts/kill_zone.tscn` | KillZones | tamanho no `CollisionShape2D` → `Shape` → `Size` |
| Fala quando passa | `scenes/level_parts/dialogue_trigger.tscn` | Triggers | `dialogue_id`, `pause_game` |
| Dica na tela | `scenes/level_parts/hint.tscn` | Hints | `text` = chave (ex.: `HINT_JUMP`) |
| Cachorro | `scenes/enemies/dog.tscn` | Enemies | `start_marker`, `stop_marker`, `hidden_until_start` |
| Cerca (onde o cachorro para) | `scenes/level_parts/fence.tscn` | Enemies | — |
| Cenário (casa, poça, placa, cone, rampa de madeira, ônibus, ponto) | `scenes/level_parts/prop.tscn` | Props | `kind`, `flip_h` |
| Pessoa (carteiro, agentes, motorista) | `scenes/level_parts/npc.tscn` | NPCs | `kind`, `facing`, `holding_ice_cream` |

**Origem dos objetos = no chão:** posicione a base do objeto em cima da linha do chão.

### Cachorro, passo a passo
1. Arraste o `dog.tscn` para onde ele fica esperando.
2. Crie o ponto de início: clique com o botão direito na gaveta **Enemies** → *Add Child Node* → **Marker2D**. Posicione onde o boneco tem que passar para o cachorro começar a correr.
3. Arraste a `fence.tscn` para onde ele deve parar.
4. Selecione o cachorro e, no Inspetor, ligue `start_marker` no Marker2D e `stop_marker` na cerca.
Funciona para a direita e para a esquerda (o cachorro corre do início em direção à cerca).

### Buracos
Embaixo de todo buraco, coloque uma **zona de queda** (`kill_zone.tscn`) cobrindo a largura do buraco, um pouco abaixo do chão.
É obrigatório se tiver outra parte do mapa embaixo (zigue-zague). Num mapa de uma linha só, quem cair para fora do mapa morre sozinho.

### Loop e descida com curva
- **Loop:** a origem (bolinha amarela no editor) fica **no chão, na entrada**. O chão embaixo do loop é você que pinta (plano).
- **Descida com curva:** a origem fica no chão da linha de cima, logo antes da quina. O chão da linha de cima deve **acabar** ~40 px depois da origem. A linha de baixo fica `drop_height` pixels abaixo, e o boneco sai indo para o **outro lado**. Coloque um **Loop** virado para esse lado logo na saída (ex.: descida para a direita → loop com `direction` Esquerda).

### Falas disponíveis (`dialogue_id`)
`melting` (derretendo), `dog1` (primeiro cachorro), `mailman` (carteiro), `cia_truck` (agentes no caminhão, use `pause_game` desligado).
Automáticas (não precisa gatilho): `intro` (começo, se existir a poça), `first_ice_cream` (primeiro sorvete), `bus` e `cia_call` (final).

### Dicas disponíveis (`text`)
`HINT_MOVE`, `HINT_JUMP`, `HINT_SLOPE`, `HINT_SLIDE`, `HINT_DASH`, `HINT_SODA`, `HINT_RAMP`, `HINT_KEEP_MOVING`, `HINT_LOOP`.

### Final da fase (ônibus)
- Em **Props**: um `prop.tscn` com `kind` = BUS chamado **Bus**, e outro com `kind` = BUS_STOP.
- Na raiz da cena (fora das gavetas): `scenes/level_parts/bus_stop_trigger.tscn`, com o nome **BusStopTrigger**, no ponto de ônibus.
- Opcional: um Node2D chamado **EndAgents** (na raiz) com dois `npc.tscn` dentro (agentes Jones e Brown), um pouco antes do ponto. Eles aparecem no final e ligam para o chefe.

## 3. Testar
Aperte **F6** (roda a cena aberta) ou **F5** (roda o jogo todo). Salve com **Ctrl+S** antes.

## Regras que ajudam o jogo a ficar fluido
- Depois do fim de uma descida: ~400 px (25 blocos) livres antes de obstáculos.
- Antes de buraco: ~300 px (19 blocos) livres.
- Obstáculos com ~300 px entre si.
- Depois do pouso de uma rampa: ~500 px livres (o boneco chega muito rápido).
- Para o loop: o boneco precisa chegar a **380+** de velocidade (descida antes e/ou Soda).

## Menu de pausa (ESC)
Durante o jogo, **ESC** abre o menu: continuar, **derretimento ligado/desligado** (só para testar o mapa: desligado, o boneco não perde vida; buraco continua matando), **voltar ao último checkpoint** (igual a morrer: sorvetes, cachorros e obstáculos voltam como estavam no checkpoint) ou **recomeçar do início**. Escolhe com W/S ou setas + Enter, ou com o mouse.

## Falas e cenas desligadas
Por enquanto as falas e cenas estão **desligadas** (o jogo começa direto e o ponto de ônibus vai direto para a tela de fim).
Para religar: em `scripts/settings.gd`, mude `cutscenes_enabled` para `true`.
