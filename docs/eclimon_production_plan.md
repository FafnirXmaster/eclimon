# ECLIMON: Eclipse Realms — Plano de Produção (Godot 4, data-driven)

## 1) Escopo e padrões base

### 1.1 Padrão técnico visual (GBA-like)
- **Resolução alvo interna**: `320x180` (16:9 moderno com look retro).
- **Escala de viewport recomendada**: 4x, 5x ou escala inteira dinâmica.
- **Tile size**: `16x16`.
- **Sprites**:
  - Player/NPC overworld: `16x24` (com pivot no chão) ou `16x16` simplificado.
  - Eclimon batalha: front `64x64`, back `64x64` (ou `56x56` se quiser ainda mais GBA-like).
  - Ícones de eclimon/UI: `16x16` e `32x32`.
- **Paleta**:
  - Paleta por asset com limite sugerido de **16 a 32 cores**.
  - Saturação moderada e contraste alto para leitura em telas pequenas.
  - Evitar gradientes suaves longos; priorizar dither leve.
- **Limitações GBA-like intencionais**:
  - Animações curtas (2–4 frames no overworld, 2–3 impactos em batalha).
  - UI em pixel-perfect, sem antialiasing.
  - Efeitos visuais simples (flash, shake, slide, fade, scanline opcional).

### 1.2 Convenções de nomes e IDs
- Tudo em **snake_case**.
- IDs estáveis e imutáveis:
  - `eclimon_id` (ex: `eclimon_001_pyrel`)
  - `move_id` (ex: `move_014_ember`)
  - `item_id`, `ability_id`, `trainer_id`, `map_id`, `encounter_table_id`, `type_id`.
- Arquivos JSON:
  - `data/eclimons.json`, `data/moves.json`, etc.
- Cenas:
  - `Player.tscn`, `BattleScene.tscn`, `MapRoute01.tscn`.
- Scripts:
  - `player_controller.gd`, `battle_controller.gd`, `save_manager.gd`.

### 1.3 Definition of Done (DoD) por sistema
- **DataDB**: carrega todos JSON sem erro, valida refs cruzadas, loga erros claros, cache funcional, testes de schema passando.
- **Overworld**: player move em 8 direções (ou 4), colisão sólida, trigger de transição e diálogo funcionando sem softlock.
- **Encounter**: encontro por tabela de mapa, chance aplicada, níveis válidos, seed reproduzível em debug.
- **Battle**: loop completo turno-a-turno até vitória/derrota/fuga/captura, sem travamento.
- **Captura**: fórmula aplicada, feedback visual, item consumido corretamente.
- **Party/Storage**: adicionar/remover, limite de party, envio para storage automático.
- **Itens**: uso em batalha e fora, valida contexto e decrementa inventário.
- **Save/Load**: salvar/restaurar estado fiel + versionamento de save com migração mínima.
- **UI**: navegável por teclado/controle, foco consistente, textos sem overflow crítico.
- **Áudio**: troca de música por área, SFX prioritário, volumes configuráveis.

### 1.4 Guia de performance
- Carregar dados JSON uma vez no boot (DataDB), com cache em memória.
- Não instanciar cenas pesadas em tempo de batalha sem preload.
- Preload de sprites críticos de batalha antes da transição.
- Evitar parsing JSON durante combate.
- Usar object pooling para efeitos repetidos (hit sparks, popups).
- Limitar logs em runtime release.
- Medir frame-time com overlay debug e corrigir stutter >16ms.

---

## 2) Roadmap completo por fases

## Fase 0 — Pré-produção (semana 1)
**Objetivo**: definir padrão técnico + pilares de design.

**Entregáveis**
- GDD enxuto (core loop + metas do vertical slice).
- Tech Design Doc (arquitetura e data schemas v1).
- Guia visual (paleta, grid, UI).

**Tarefas técnicas**
- Config projeto Godot 4 (pixel snap, viewport).
- Criar estrutura de pastas e autoloads vazios.

**Conteúdo**
- Definir 3 eclimons iniciais e 10 moves canônicos do slice.

**Testes mínimos**
- Projeto abre sem warnings críticos.

**Riscos + mitigação**
- Escopo inflado → congelar escopo do vertical slice por escrito.

## Fase 1 — Fundação data-driven (semana 2)
**Objetivo**: pipeline de dados confiável.

**Entregáveis**
- JSONs base + validador CLI.
- DataDB com cache + lookup por id.

**Tarefas técnicas**
- Implementar schema checks, id único, refs cruzadas.
- Hot-reload opcional no editor (dev only).

**Conteúdo**
- type_chart, moves, eclimons, items (mínimo slice).

**Testes mínimos**
- Teste automatizado de validação JSON.

**Riscos + mitigação**
- IDs quebrando referência → bloquear merge se validador falhar.

## Fase 2 — Overworld núcleo (semana 3)
**Objetivo**: exploração base jogável.

**Entregáveis**
- Player movimento, colisão, câmera, transição mapa.
- Dialog system simples.

**Tarefas técnicas**
- TileMap layers (ground, collision, details).
- Trigger areas para eventos.

**Conteúdo**
- 1 mapa inicial do slice + NPCs básicos.

**Testes mínimos**
- Caminhar do spawn até trigger batalha sem travar.

**Riscos + mitigação**
- Colisão inconsistente → checklist de tile collision layer.

## Fase 3 — Encounter + Battle MVP (semanas 4-5)
**Objetivo**: batalha completa mínima.

**Entregáveis**
- Tela de batalha separada, comandos luta/item/fugir.
- Cálculo de dano, ordem de turno, KO.

**Tarefas técnicas**
- BattleController state machine.
- Damage formula + type effectiveness + STAB + crítico.

**Conteúdo**
- 3 eclimons, 10 moves, 3 itens.

**Testes mínimos**
- 20 batalhas seguidas sem crash/softlock.

**Riscos + mitigação**
- Bugs de estado → máquina de estados explícita com transições válidas.

## Fase 4 — Captura + Party + Cura + Inventário + Eclipédia básica (semana 6)
**Objetivo**: fechar vertical slice.

**Entregáveis (Vertical Slice jogável)**
- 1 área, encontros selvagens, batalha completa, captura, cura, inventário, eclipédia básica.

**Tarefas técnicas**
- Captura fórmula + feedback.
- Party limit e envio ao storage.
- Eclipédia: visto/capturado + entrada básica.

**Conteúdo**
- Entries básicas dos 3 eclimons.

**Testes mínimos**
- Fluxo completo: explorar → encontrar → lutar → capturar → curar → consultar eclipédia.

**Riscos + mitigação**
- UX confusa → playtest interno com roteiro de 10 min.

## Fase 5 — Escala de conteúdo (semanas 7-14)
**Objetivo**: expandir para produção real.

**Entregáveis**
- Pipeline para 151 eclimons e 250+ moves.
- Ferramentas de batch validation e balance sheet.

**Tarefas técnicas**
- Ferramentas de auditoria de learnsets e cobertura de tipos.
- Balance scripts (DPS, power budget, accuracy tiers).

**Conteúdo**
- Produção massiva de dados, sprites, ícones, SFX.

**Testes mínimos**
- Build semanal com smoke tests automatizados.

**Riscos + mitigação**
- Inconsistência canônica → tabela mestre e revisão por lote.

## Fase 6 — Trainers, progressão, save robusto (semanas 15-20)
**Objetivo**: loop de progresso completo.

**Entregáveis**
- NPC trainers, eventos de mapa, checkpoints, save versionado.

**Tarefas técnicas**
- Save migrations v1→v2.
- Flags de progresso por evento.

**Conteúdo**
- Treinadores, equipes, recompensas.

**Testes mínimos**
- Carregar save antigo sem perda crítica.

**Riscos + mitigação**
- Corrupção de save → backup de slot e verificação hash.

## Fase 7 — Polimento e lançamento (semanas 21+)
**Objetivo**: estabilidade e qualidade final.

**Entregáveis**
- QA pass, balancing final, performance lock.

**Tarefas técnicas**
- Bug triage, profiling, otimizações finais.

**Conteúdo**
- Ajuste de textos, áudio final, créditos.

**Testes mínimos**
- Regressão completa + checklist TRC interno.

**Riscos + mitigação**
- Scope creep final → freeze de features e foco em bugfix.

---

## 3) Estrutura do projeto Godot 4

```text
res://
  addons/
  autoloads/
    game_state.gd
    data_db.gd
    save_manager.gd
    audio_manager.gd
    scene_router.gd
    rng_service.gd
    debug_service.gd
  scenes/
    bootstrap/
      Boot.tscn
    overworld/
      maps/
        MapTown01.tscn
        MapRoute01.tscn
      entities/
        Player.tscn
        NPC.tscn
      systems/
        EncounterArea.tscn
    battle/
      BattleScene.tscn
      BattleHUD.tscn
      animations/
    ui/
      common/
      menus/
        MainMenu.tscn
        PartyMenu.tscn
        InventoryMenu.tscn
        EclipediaMenu.tscn
      widgets/
    transitions/
  scripts/
    core/
    overworld/
    battle/
    ui/
    data/
    tools/
  data/
    schemas/
    type_chart.json
    moves.json
    eclimons.json
    items.json
    trainers.json
    encounter_tables.json
    maps_index.json
    localization/
      pt_br.json
      en_us.json
  assets/
    art/
      tilesets/
      sprites/
      ui/
      fonts/
      portraits/
    audio/
      music/
      sfx/
  tools/
    validate_data.gd
    generate_templates.py
    check_duplicate_ids.py
  tests/
```

### Autoloads recomendados
- `GameState`: estado global de sessão (mapa atual, flags runtime).
- `DataDB`: load/cache/lookups dos JSON + validação.
- `SaveManager`: serialização, slots, versionamento e migração.
- `AudioManager`: BGM/SFX, mixer buses, crossfade.
- `SceneRouter`: troca de cenas com transição.
- `RngService`: seed central para reprodutibilidade.
- `DebugService`: comandos dev, cheats, teleporte.

### Padrões de cenas
- `Map*.tscn`: nó raiz `Node2D`, filhos `TileMapLayer`s, `YSort`, `Triggers`.
- `Player.tscn`: `CharacterBody2D` + `AnimationPlayer` + `CollisionShape2D`.
- `BattleScene.tscn`: `CanvasLayer` UI + nós de combatentes + FX layer.
- Menus UI separados por cena para reuso.

---

## 4) Arquitetura e sistemas (responsabilidades + fluxo)

### 4.1 DataDB
- Boot carrega JSON em ordem: tipos → moves → eclimons → itens → encounters → trainers → maps.
- Validações:
  - IDs únicos por coleção.
  - Referências válidas (ex: move em learnset precisa existir).
  - Ranges (power, accuracy, level, catch_rate etc).
- Cache em dicionários por id.
- Hot-reload (dev): tecla no debug menu recarrega e revalida.

### 4.2 Overworld
- `PlayerController` lê input, resolve colisão e animação.
- `Camera2D` com limites por mapa.
- `SceneRouter` executa transição para batalha ao trigger encounter.
- Triggers para NPC, cutscene curta, cura e troca de mapa.

### 4.3 Encounters
- Cada mapa aponta para `encounter_table_id` + bioma/tempo.
- Tabela define slots ponderados por raridade + faixa de nível.
- RNG usa seed global + salt por mapa para reproduzir bugs.

### 4.4 Party/Creatures
- Estruturas:
  - `CreatureSpecies` (dados canônicos do eclimon).
  - `CreatureInstance` (estado individual: level, exp, current_hp, pp, status).
- Party com limite (ex: 6).
- Storage por boxes.
- Level up recalcula stats + aprende move se necessário + evolução por condição.

### 4.5 Battle turn-based
- Máquina de estados:
  1. `START_TURN`
  2. `CHOOSE_ACTION`
  3. `RESOLVE_PRIORITY_SPEED`
  4. `EXECUTE_ACTION`
  5. `APPLY_END_TURN`
  6. `CHECK_END`
- Fórmula base de dano (estilo clássico):
  - dano = f(level, atk/def, power) * modificadores
  - modificadores: STAB, efetividade, crítico, random(0.85–1.0), status, buffs.
- Precisão/evasão e consumo de PP.
- Buff/debuff com estágios [-6,+6].
- Status: poison, burn, paralysis, sleep, freeze (mínimo no slice: poison/paralysis/sleep).
- Animações básicas: entrada, hit flash, shake, faint.

### 4.6 Captura
- Inputs: catch_rate base da espécie, hp atual/max, status bônus, ball bônus.
- Fórmula retorna probabilidade + número de shakes.
- Fluxo: usar item → animar cápsula → shakes → sucesso/falha → atualizar party/storage/eclipédia.

### 4.7 Itens
- `item_type`: `consumable`, `capture`, `key_item`, `battle_buff`.
- `use_context`: `overworld`, `battle`, `both`.
- Efeito data-driven (id de efeito + params), evitado hardcode por item.

### 4.8 UI
- Menus GBA-like com navegação por grid/lista.
- Caixa de diálogo com paginação, nome do speaker opcional.
- Opções: volume BGM/SFX, velocidade texto, idioma.

### 4.9 NPCs e Trainers
- `NPCController`: rota simples (idle/patrol) + interação.
- `TrainerBattleTrigger`: batalha única com flag persistente de derrotado.

### 4.10 Save/Load
- Save em JSON compactado (ou binário depois).
- Estrutura:
  - `save_version`
  - `player_state`
  - `party`
  - `storage`
  - `inventory`
  - `world_flags`
  - `seen_captured`
- Migração por funções `migrate_vX_to_vY`.

### 4.11 Audio
- BGM por área e batalha, crossfade 300–800ms.
- SFX por eventos (menu, hit, capture, faint).
- Buses: `Master`, `BGM`, `SFX`, `UI`.

### 4.12 Localização (opcional)
- String table por idioma com chave estável (`ui.menu.inventory`, `move.move_014_ember.name`).
- Nunca salvar texto em save; salvar apenas ids/chaves.

---

## 5) Especificação de JSON (schemas + exemplos)

## 5.1 `type_chart.json`
Campos:
- `types[]`: lista de tipos.
- `effectiveness[attacking_type][defending_type]`: multiplicador (`0`, `0.5`, `1`, `2`).

Exemplo:
```json
{
  "types": ["fire", "water", "grass", "normal"],
  "effectiveness": {
    "fire": {"grass": 2.0, "water": 0.5, "fire": 0.5, "normal": 1.0},
    "water": {"fire": 2.0, "grass": 0.5, "water": 0.5, "normal": 1.0}
  }
}
```

Validações:
- todo tipo em `types` precisa existir nas chaves de `effectiveness`.

## 5.2 `moves.json`
Campos por move:
- `move_id`, `name_key`, `type`, `category` (`physical|special|status`), `power`, `accuracy`, `pp`, `priority`, `target`, `flags[]`, `effects[]`.

Exemplo:
```json
[
  {
    "move_id": "move_014_ember",
    "name_key": "move.move_014_ember.name",
    "type": "fire",
    "category": "special",
    "power": 40,
    "accuracy": 100,
    "pp": 25,
    "priority": 0,
    "target": "enemy",
    "flags": ["contact:false", "sound:false"],
    "effects": [{"effect_id": "apply_status", "chance": 10, "status": "burn"}]
  }
]
```

Validações:
- `power` 0–250, `accuracy` 1–100 (ou null para sempre acerta), `pp` 1–64.

## 5.3 `eclimons.json`
Campos:
- `eclimon_id`, `name_key`, `dex_number`, `types[1..2]`, `base_stats`, `catch_rate`, `exp_yield`, `abilities[]`, `learnset_level[]`, `evolutions[]`, `sprite_refs`.

Exemplo:
```json
[
  {
    "eclimon_id": "eclimon_001_pyrel",
    "name_key": "eclimon.eclimon_001_pyrel.name",
    "dex_number": 1,
    "types": ["fire"],
    "base_stats": {"hp": 45, "atk": 49, "def": 43, "spa": 60, "spd": 50, "spe": 65},
    "catch_rate": 45,
    "exp_yield": 62,
    "abilities": ["ability_blaze"],
    "learnset_level": [
      {"level": 1, "move_id": "move_001_tackle"},
      {"level": 7, "move_id": "move_014_ember"}
    ],
    "evolutions": [{"to": "eclimon_002_pyron", "method": "level", "level": 16}],
    "sprite_refs": {
      "front": "res://assets/art/sprites/eclimons/001_pyrel_front.png",
      "back": "res://assets/art/sprites/eclimons/001_pyrel_back.png",
      "icon": "res://assets/art/sprites/eclimons/icons/001_pyrel_icon.png"
    }
  }
]
```

Validações:
- `dex_number` único; stats 1–255; `learnset_level.level` 1–100; refs existentes.

## 5.4 `items.json`
Campos:
- `item_id`, `name_key`, `item_type`, `price`, `use_context`, `effect`, `stack_limit`.

Exemplo:
```json
[
  {
    "item_id": "item_basic_capsule",
    "name_key": "item.item_basic_capsule.name",
    "item_type": "capture",
    "price": 200,
    "use_context": "battle",
    "effect": {"effect_id": "capture", "ball_bonus": 1.0},
    "stack_limit": 99
  }
]
```

## 5.5 `trainers.json`
Campos:
- `trainer_id`, `name`, `archetype`, `party[]`, `ai_profile`, `rewards`.

Exemplo:
```json
[
  {
    "trainer_id": "trainer_route01_ana",
    "name": "Ana",
    "archetype": "rookie",
    "party": [
      {"eclimon_id": "eclimon_004_leafit", "level": 5, "moves": ["move_001_tackle"]}
    ],
    "ai_profile": "basic",
    "rewards": {"currency": 120}
  }
]
```

## 5.6 `encounter_tables.json`
Campos:
- `encounter_table_id`, `slots[]` (peso, espécie, min_level, max_level), `base_rate`, `conditions`.

Exemplo:
```json
[
  {
    "encounter_table_id": "enc_route01_day",
    "base_rate": 0.12,
    "slots": [
      {"weight": 50, "eclimon_id": "eclimon_004_leafit", "min_level": 2, "max_level": 4},
      {"weight": 30, "eclimon_id": "eclimon_007_bubbli", "min_level": 2, "max_level": 3},
      {"weight": 20, "eclimon_id": "eclimon_010_ratish", "min_level": 3, "max_level": 5}
    ],
    "conditions": {"time": "day"}
  }
]
```

## 5.7 `maps_index.json`
Campos:
- `map_id`, `scene_path`, `bgm_id`, `encounter_table_id`, `spawn_points`, `connections`.

Exemplo:
```json
[
  {
    "map_id": "map_route01",
    "scene_path": "res://scenes/overworld/maps/MapRoute01.tscn",
    "bgm_id": "bgm_route_01",
    "encounter_table_id": "enc_route01_day",
    "spawn_points": [{"spawn_id": "south_gate", "x": 10, "y": 24}],
    "connections": [{"to_map_id": "map_town01", "via": "south_exit"}]
  }
]
```

### Boas práticas gerais de dados
- IDs imutáveis (nunca renomear; criar novo e deprecar antigo).
- Referenciar sempre por id, nunca por nome exibido.
- Separar `name_key`/`desc_key` para localização.
- Validar no CI a cada commit.

---

## 6) Plano de arte

## 6.1 Assets exatos — Vertical Slice
- **Overworld**:
  - 1 tileset principal (natureza + estrada + interior simples).
  - Player sprite sheet (idle + walk 4 direções, 3 frames por direção).
  - 3 NPCs (idle + walk básico).
- **Eclimons (3 espécies)**:
  - Front sprite x3
  - Back sprite x3
  - Icon 16x16 x3
- **Battle/UI**:
  - Fundo batalha (1)
  - Molduras HUD (vida, nome, caixa diálogo)
  - Ícones de tipo (mínimo para tipos usados no slice)
  - Fonte pixel (1 principal + 1 fallback)
- **Itens**:
  - 5 ícones (cápsula, poção, antídoto etc.)

## 6.2 Assets jogo completo
- 151 eclimons: front, back, icon (mínimo 453 sprites).
- Player customizações (opcional).
- NPC set expandido (20–40 variações).
- Tilesets por bioma/cidade/interior.
- UI completa (menus, eclipédia detalhada, badges/marcadores).

## 6.3 Pipeline de arte
- Produção em grid fixo (`16x16` para tiles, `64x64` para criaturas batalha).
- Nome de arquivos:
  - `eclimon_001_pyrel_front.png`
  - `npc_farmer_m_idle.png`
- Atlas por categoria (overworld, eclimons, UI).
- Export: PNG sem compressão destrutiva.
- Import Godot:
  - Filter OFF
  - Mipmaps OFF
  - Compression Lossless
  - Pixel Snap ON

---

## 7) Plano de áudio

## 7.1 Vertical Slice (mínimo)
- Músicas:
  - `bgm_town_01`
  - `bgm_route_01`
  - `bgm_battle_wild`
  - `bgm_victory_short`
- SFX:
  - UI: cursor, confirm, cancel
  - Overworld: passo/porta/heal
  - Batalha: hit, super_effective, not_effective, faint, throw_capsule, capture_success, capture_fail

## 7.2 Jogo completo
- BGM por cidade/rota/caverna/batalha treinador/lendário.
- SFX de movimentos por família (slash, fire, water, psychic etc).

## 7.3 Padrões
- Formato: OGG para música, WAV/OGG curto para SFX.
- Loop points definidos nas BGMs.
- Volumes relativos:
  - BGM: -12 dB (base)
  - SFX: -6 dB
  - UI: -8 dB

---

## 8) Ferramentas e automação
- `tools/validate_data.gd` ou Python:
  - schema validation
  - refs cruzadas
  - ranges
- `tools/check_duplicate_ids.py`:
  - varre todos JSON e acusa colisões.
- `tools/generate_templates.py`:
  - gera skeleton de eclimon/move/item.
- Git workflow:
  - branches por feature (`feat/battle-mvp`)
  - Conventional Commits
  - PR checklist obrigatório
- Build:
  - export presets (Windows/Linux)
  - build nightly automático (GitHub Actions).

### Debug Menu (essencial)
- Teleporte de mapa.
- Forçar encontro (selecionar eclimon/nível).
- Dar/remover itens.
- Curar party.
- Marcar eclipédia visto/capturado.
- Toggle encounter rate (0%, 100%).

---

## 9) Checklist semanal e diário

## 9.1 Checklist semanal (macro)
- **Semana 1**: setup projeto + arquitetura + schemas v1.
- **Semana 2**: DataDB + validações + JSON slice.
- **Semana 3**: Overworld + mapa + triggers.
- **Semana 4**: Battle MVP (dano/turnos/UI básica).
- **Semana 5**: Captura + party + inventário.
- **Semana 6**: Eclipédia básica + cura + playtest vertical slice.
- **Semana 7+**: escalonamento de conteúdo + QA contínuo.

## 9.2 Checklist diário (30 dias)
1. Criar projeto Godot + configs pixel perfect.
2. Criar estrutura de pastas padrão.
3. Criar autoloads vazios.
4. Implementar loader JSON base.
5. Implementar validador de IDs.
6. Implementar validador de refs cruzadas.
7. Escrever `type_chart.json` mínimo.
8. Escrever `moves.json` (10 moves).
9. Escrever `eclimons.json` (3 espécies).
10. Escrever `items.json` mínimo.
11. Escrever `encounter_tables.json` mínimo.
12. Escrever `maps_index.json` mínimo.
13. Cena Player + input + animação.
14. Colisão e câmera.
15. Criar mapa Route01 (placeholder art).
16. Trigger encontros no mato.
17. Transição para BattleScene.
18. UI batalha (ações básicas).
19. Ordem de turno + prioridade.
20. Fórmula dano + efetividade.
21. KO + fim de batalha.
22. Sistema de captura.
23. Sistema de party.
24. Inventário básico.
25. Cura em ponto fixo.
26. Eclipédia básica (visto/capturado).
27. Save/Load simples.
28. Debug menu básico.
29. Playtest completo + correções.
30. Freeze vertical slice + build interna.

### Se hoje você só tiver 1 hora
1. Rode validador de dados.
2. Corrija 1 erro de schema/ref.
3. Faça 1 teste de fluxo completo (encontro→captura→save/load).
4. Registre 3 bugs com prioridade.

---

## 10) Critérios de pronto (DoD operacional por fase)
- Vertical slice pronto quando:
  - fluxo de 10 minutos jogável sem softlock;
  - 3 eclimons + 10 moves funcionam com dados externos;
  - captura, cura, inventário e eclipédia básica operantes;
  - save/load preserva progresso do slice.
- Produção pronta para escala quando:
  - pipeline de dados e arte validado;
  - tools de validação no CI;
  - debug menu reduz custo de teste manual.

---

## 11) Comece por aqui agora (10 ações mais inteligentes)
1. Fixar resolução/tile/sprite padrões e documentar.
2. Criar estrutura de pastas definitiva no Godot.
3. Implementar `DataDB` + validador JSON.
4. Definir schemas e gerar templates.
5. Cadastrar 3 eclimons + 10 moves + 5 itens do slice.
6. Montar 1 mapa jogável com encontros.
7. Implementar Battle MVP com dano e turnos.
8. Implementar captura e party/storage.
9. Implementar inventário, cura e eclipédia básica.
10. Rodar playtest guiado e congelar escopo do vertical slice.

---

## 12) Anti-bagunça (10 erros comuns e prevenção)
1. **Hardcode em todo lugar** → centralizar em JSON + DataDB.
2. **IDs mudando no meio do projeto** → política de id imutável.
3. **Sem validação automática** → validador obrigatório no CI.
4. **Escopo gigante cedo** → vertical slice fechado primeiro.
5. **UI sem padrão** → design system (componentes reutilizáveis).
6. **Save sem versionamento** → `save_version` + migradores.
7. **Batalha sem máquina de estados** → state machine explícita.
8. **Conteúdo sem planilha mestre** → source of truth única.
9. **Performance ignorada até o fim** → profiling semanal.
10. **Sem debug menu** → ferramenta dev desde a semana 2.
