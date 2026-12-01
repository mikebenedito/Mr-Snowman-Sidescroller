# Roteiro — Fase 1: A Rua (Tutorial)

> Roteiro do usuário (2026-11-28). Itens marcados como **[sugestão]** ainda não foram aprovados.

## Sequência

1. **Abertura** — Mr Snowman sai da frente da casa da criança, onde morava com a falecida esposa (poça da Ms Snowman ao lado).
2. **Derretendo** — anda um pouco e sente que está derretendo.
3. **Primeiro sorvete** — come um **sorvete de chocolate** (coletável), recupera um pouco de vida e reverte um pouco o derretimento.
4. **Primeira perseguição** — um **cachorro** vem atrás dele; ele foge **deslizando e pulando obstáculos**.
5. **Despista o cachorro.**
6. **Pedindo informação** — encontra uma pessoa e pergunta para que lado fica o Polo Norte. A pessoa diz que é muito longe, que ele precisa ir de **avião**, que para isso precisa ir ao **aeroporto**, que também é longe, e que deve pegar um **ônibus** até lá.
7. **Segunda perseguição** — o cachorro aparece de novo e o persegue.
   - Durante a fuga, **placas** indicam a direção do ônibus para o aeroporto.
   - Passa por **dois agentes da CIA tomando sorvete num caminhão de sorvete**; eles acham estranho um boneco de neve andando por aí.
8. **Final** — despista o cachorro, chega ao **ponto de ônibus** a tempo e entra no ônibus para o aeroporto. O ônibus sai.
9. **Gancho** — logo depois os dois agentes da CIA chegam ao ponto e **ligam para o chefe**. Fim da fase.

## Implementação (2026-11-29)

Montada em `scenes/levels/street_level.tscn`. Falas em `localization/text.csv` (rascunho do Claude, a revisar).
- A "pessoa" que dá a direção é um **carteiro** **[sugestão]**.
- Os agentes da CIA se chamam **Jones** e **Brown** **[sugestão]**.
- Falas no caminhão da CIA aparecem **sem pausar** (o jogador está fugindo do cachorro).

## Elementos da fase

- **Obstáculos (estilo norte-americano):** latas de lixo, carros, caixas de correio, churrasqueiras.
- **Buracos** onde o Mr Snowman pode cair e morrer.
- **Cachorro** que persegue e morde (mordida = derrete).
- **Coletáveis:** sorvete de chocolate (cura); sorvete de morango (cura + boost).
- **Checkpoint:** caminhão de sorvete.

## [sugestão] Uma mecânica por trecho

| Trecho | Mecânica ensinada |
|---|---|
| Saindo de casa | Andar (A/D) |
| Derretendo + chocolate | Barra de vida, sorvete cura |
| 1ª perseguição (rua em descida) | Ladeira + segurar S |
| Latas de lixo / caixas de correio | Pular (W) |
| Primeiro buraco | Dash (Espaço + direção) |
| 2ª perseguição | Sorvete de morango (boost) para escapar |
| Caminhão de sorvete da CIA | Checkpoint |


## Mapa novo do usuário (2026-12-01)

Falas religadas no mapa montado pelo usuário com tiles:
- Abertura (poça) → **Derretendo** (x=270) → **1º cachorro** (x=520) → 1º sorvete depois da cerca do cachorro (fala automática) → caminhão 2 → **carteiro** (x=1790; no fim o cachorro late e o 2º cachorro aparece) → placas do ônibus pelo caminho → **agentes da CIA no último caminhão** (x≈100, linha de baixo, falas sem pausar) → **ponto de ônibus** no fim (x≈3330) → agentes chegam e ligam para o chefe.
