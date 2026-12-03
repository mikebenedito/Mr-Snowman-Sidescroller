# Roteiro — Fase 2: O Aeroporto

> Roteiro do usuário (2026-12-02). Itens marcados como **[sugestão]** são do Claude e ainda não foram aprovados.
> Esboço do mapa: [`mapa_fase2_esboco.png`](mapa_fase2_esboco.png) (gerado por `tools/draw_level2_sketch.gd`).

## Sequência (do usuário)

1. **Chegada** — o ônibus da fase 1 chega na entrada do aeroporto; Mr Snowman desce. O aeroporto está **lotado de gente**.
2. **Pedindo informação** — anda um pouquinho e pergunta a alguém onde fica o Polo Norte. A pessoa diz que ele precisa ir para o **portão (plataforma) X**.
3. **Os agentes** — assim que a pessoa termina de falar, aparecem os dois agentes:
   "Ei, você, boneco! Você vem com a gente." — "Pro Polo Norte?" — "Não, cara. Pra Área 51."
   O boneco recusa; os agentes dizem que vão ter que usar a força. **Começa a perseguição.**
4. **Perseguição** — desviando de **multidões, cadeiras, gente dormindo no chão, malas e carrinhos de bagagem**.
   **Quiosques de sorvete = checkpoints.**
5. **Encurralado** — os agentes o encurralam e ameaçam atirar. Ele tenta fugir e **é baleado**: segura o lugar do tiro
   com a mãozinha de graveto, faz uma pausa, olha o ferimento... e percebe que não se machucou, porque é um boneco de neve.
   **Volta a fugir.**
6. **Embarque** — entra correndo num avião no **portão vizinho** ao que lhe indicaram no começo, deixando os agentes para trás.
7. **Gancho** — os agentes pedem reforço e dizem que o boneco embarcou para o **Egito**. Fim da fase.

## [sugestão] Mapa (ver o esboço)

Zigue-zague como na fase 1 (→ ← →), mas descendo de **andar em andar** do aeroporto — combina com o tema e troca os loops
por **escadas rolantes** (ladeiras longas, dão velocidade).

- **Andar 1 — Saguão de embarque (→):** ônibus (início) → portas automáticas → povo calmo (ainda sem perigo) →
  **balcão de informações** (fala 1: "Portão 7") → **agentes surgem nas portas, atrás dele** (fala 2) e ele foge para a direita →
  fila do check-in (multidão) → malas → **Quiosque 1** → fileira de cadeiras → carrinho → **esteira rolante** (boost) →
  **escada rolante descendo** para o andar 2.
- **Andar 2 — Área de espera dos portões (←):** gente dormindo no chão → cadeiras com gente dormindo → **Quiosque 2** →
  multidão andando → carrinho → esteira rolante → pilha de malas → gente dormindo → **beco sem saída** (segurança fechada):
  **cena do tiro** (fala 3) → ele pula no **escorregador de bagagens** para o andar 3.
- **Andar 3 — Bagagens e portões (→):** cai na **esteira de bagagens** → malas → carrinhos → **Quiosque 3** → multidão →
  esteira **contra** (atrasa) → gente dormindo → **Portão 7 "Polo Norte"** (o que indicaram) → **Portão 8 "Cairo"** →
  ponte de embarque → **avião** (fim, fala 4).
- Tamanho parecido com a fase 1 (3 linhas de ~3.000–3.500 px). Meta: **3–4 min**.

### Por que ele entra no portão errado? [sugestão — escolher uma]
- (a) Os agentes chegam pelo lado do Portão 7 e ele desvia para o 8, o único aberto.
- (b) Ele está tão rápido que **passa direto** do 7 e entra no 8 (piada: a placa "CAIRO" fica bem visível para o jogador).
- (c) No Portão 7 a placa diz "ATRASADO"; ele vê um avião saindo e entra.

## [sugestão] Elementos novos e como funcionam

| Elemento | Como funciona (proposta) | Parecido com |
|---|---|---|
| **Agentes perseguindo** | Correm atrás como o cachorro; encostar = ~10% + empurrão. Não dá para vencer, só fugir. Param nos pontos de cena. | Cachorro (`Dog`) |
| **Multidão** | Grupo de pessoas andando. Dá para **passar no meio, mas freia** (perde velocidade); ou pular por cima pelas cadeiras. | novo |
| **Gente dormindo no chão** | Obstáculo baixo: pular. | lata de lixo |
| **Malas** | Obstáculo baixo; atropela rápido (voa girando). | lata de lixo / caixa de correio |
| **Pilha de malas** | Obstáculo alto: pular ou usar de degrau. | — |
| **Carrinho de bagagem** | Plataforma (pisa em cima). | carro |
| **Fileira de cadeiras** | Plataforma baixa e comprida. | carro |
| **Esteira rolante** | Chão que empurra: a favor = boost, contra = atrasa. | novo |
| **Escada rolante** | Ladeira longa entre andares. | ladeiras de tile |
| **Escorregador / esteira de bagagens** | Descida rápida (ladeira ou trilho). | ladeira / `SpeedLoop` |
| **Quiosque de sorvete** | Checkpoint (mesma regra do caminhão). | `IceCreamTruck` |

## [sugestão] Uma mecânica por trecho

| Trecho | O que pratica |
|---|---|
| Saguão calmo | Andar no meio do povo (sem perigo) |
| Fuga no andar 1 | Perseguição dos agentes + pular malas + esteira (boost) |
| Escada rolante | Ladeira + S para descer rápido |
| Andar 2 | Multidão (passar sem frear demais), plataformas de cadeiras |
| Andar 3 | Esteira contra (usar dash/slide para compensar) |

## [sugestão] Falas (rascunho do Claude — revisar)

Personagens: **Viajante** (ou atendente do balcão), **Agente Jones**, **Agente Brown**, **Mr Snowman**.

**1. Balcão de informações**
- Mr Snowman: "Com licença! Como eu chego no Polo Norte?"
- Viajante: "Polo Norte? Hã... Portão 7, eu acho. Lá no fim."

**2. Os agentes**
- Agente Jones: "Ei, você! O boneco de neve!"
- Agente Brown: "Você vem com a gente."
- Mr Snowman: "Pro Polo Norte?"
- Agente Jones: "Não, cara. Pra Área 51."
- Mr Snowman: "Nem pensar. Tô com pressa... e derretendo."
- Agente Brown: "Então vai ser do jeito difícil."

**3. Encurralado (cena do tiro)**
- Agente Jones: "Parado! Mãos pra cima!"
- Mr Snowman: "...Eu tenho gravetos."
- Agente Brown: "Gravetos pra cima!"
- *(ele tenta fugir — BANG — segura o peito com a mãozinha de graveto, pausa, olha o buraco...)*
- Mr Snowman: "...Eu sou de neve."
- Agente Jones: "Ele é de neve."
- Agente Brown: "Ele é de neve."
- *(ele volta a fugir e pula no escorregador de bagagens)*

**4. Final**
- Agente Brown (no rádio): "Central, precisamos de reforço."
- Agente Jones: "O boneco embarcou. Portão 8... voo para o Cairo."
- Agente Brown: "Egito? Ele não ia pro Polo Norte?"

## Respostas do usuário (2026-12-02)

- Os agentes são **os mesmos Jones e Brown** da fase 1 (CIA).
- Entra no portão errado porque está **muito rápido e não sabe ler**.
- O **tiro é só piada** (não tira vida).
- Os agentes **perseguem em trechos, igual ao cachorro**.

## Implementação (2026-12-02)

Montada pelo Claude em `scenes/levels/level_2.tscn` seguindo o esboço (detalhes no topo do `level_2.gd`).
- Andar 1: ônibus vai embora → multidão calma (dica) → balcão de informações (fala com a atendente) → agentes aparecem atrás e perseguem até antes da escada → fila do check-in → mala → **Quiosque 1** → cadeiras → carrinho → latinha → mala → esteira (dica) → gente dormindo → escada rolante → patamar → poço → escada rolante para a esquerda.
- Andar 2: agentes aparecem atrás → gente dormindo → cadeiras com gente dormindo → **Quiosque 2** → multidão → carrinho → esteira para a esquerda → latinha → pilha de malas → gente dormindo → **beco (segurança fechada)**: cena do tiro → alçapão abre (dica) → escorregador.
- Andar 3: esteira de bagagens → agentes aparecem atrás → mala → carrinho → **Quiosque 3** → multidão → esteira contra → latinha → gente dormindo → **Portão 7 (Polo Norte)** → **Portão 8 (Cairo)**: embarca, avião vai embora, agentes chegam e pedem reforço → fim.
- A fala final ganhou "...Acho que ele não sabe ler." (resposta 2).

## Perguntas em aberto (antigas)

- **FBI ou CIA?** No roteiro estão como "FBI"; na lore e na fase 1 os agentes Jones e Brown são da **CIA**. São os mesmos dois?
- Qual o número do portão indicado (7?) e por que ele entra no vizinho (ver opções acima)?
- A cena do tiro: o tiro faz **dano de verdade** (perde vida) ou é só piada? **[sugestão: só piada, não perde vida]**
- Os agentes perseguem a fase inteira ou só em trechos (como os cachorros, com pontos de parada)?
