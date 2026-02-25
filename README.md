# ECLIMON: Eclipse Realms

Base inicial jogável (vertical slice técnico) em **Godot 4** com arquitetura **data-driven**.

## O que já existe
- Estrutura de projeto Godot 4 (`project.godot`) com autoloads centrais.
- Pipeline de dados JSON (`data/*.json`) para tipos, moves, eclimons, itens, treinadores, encounters e mapas.
- **Moveset canônico expandido** com 270 moves em `data/moves.json` (>=250 conforme meta de escopo).
- **Eclipédia canônica 001–151** cadastrada em `data/eclimons.json` com IDs estáveis (`eclimon_XXX_nome`).
- **Tipos oficiais aplicados** em toda a base: `verdant, pyro, aqua, volt, frost, terra, aero, toxin, lumina, umbra, fae, draco, ferro, brawler, beast, mind, spirit, insecta, neutral`.
- Sistemas mínimos implementados:
  - Boot + carregamento de dados (`DataDB`)
  - Estado global (`GameState`)
  - Save/load (`SaveManager`)
  - RNG determinístico (`RngService`)
  - Overworld básico com encontros (`PlayerController`, `EncounterArea`)
  - Batalha simplificada com luta/captura/item/fuga (`BattleScene`)
- Ferramenta de validação de dados: `tools/validate_data.py`.

## Executar validação de dados
```bash
python tools/validate_data.py
```

## Abrir no Godot
1. Abra o Godot 4.
2. Importe a pasta do projeto.
3. Rode a cena principal (`Boot.tscn`) definida em `project.godot`.

## Próximos passos recomendados
- Implementar UI de Eclipédia completa (lista por dex, página de detalhes, visto/capturado).
- Expandir `type_chart` para efetividades canônicas (atualmente baseline neutro para todos os tipos).
- Substituir placeholders por assets pixel art finais.
- Evoluir batalha para máquina de estados completa (status/buffs/precisão/PP por turno).
- Implementar menus dedicados de party, inventário e eclipédia com UI GBA-like.
