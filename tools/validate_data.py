#!/usr/bin/env python3
"""Valida dados JSON base do projeto ECLIMON."""

from __future__ import annotations

import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data"

OFFICIAL_TYPES = [
    "verdant", "pyro", "aqua", "volt", "frost", "terra", "aero", "toxin", "lumina",
    "umbra", "fae", "draco", "ferro", "brawler", "beast", "mind", "spirit", "insecta", "neutral"
]


def load_json(name: str):
    path = DATA_DIR / name
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def assert_unique_ids(items: list[dict], key: str) -> None:
    seen: set[str] = set()
    for item in items:
        value = item.get(key)
        if not value:
            raise ValueError(f"Campo obrigatório ausente: {key}")
        if value in seen:
            raise ValueError(f"ID duplicado em {key}: {value}")
        seen.add(value)


def main() -> int:
    type_chart = load_json("type_chart.json")
    moves = load_json("moves.json")
    eclimons = load_json("eclimons.json")
    items = load_json("items.json")
    trainers = load_json("trainers.json")
    encounter_tables = load_json("encounter_tables.json")
    maps_index = load_json("maps_index.json")

    assert_unique_ids(moves, "move_id")
    assert_unique_ids(eclimons, "eclimon_id")
    assert_unique_ids(items, "item_id")
    assert_unique_ids(trainers, "trainer_id")
    assert_unique_ids(encounter_tables, "encounter_table_id")
    assert_unique_ids(maps_index, "map_id")

    move_ids = {m["move_id"] for m in moves}
    eclimon_ids = {e["eclimon_id"] for e in eclimons}
    encounter_ids = {e["encounter_table_id"] for e in encounter_tables}
    map_ids = {m["map_id"] for m in maps_index}

    if len(eclimons) != 151:
        raise ValueError(f"Eclipédia canônica inválida: esperado 151, obtido {len(eclimons)}")

    dex_numbers = sorted(int(e["dex_number"]) for e in eclimons)
    if dex_numbers != list(range(1, 152)):
        raise ValueError("Dex numbers devem cobrir exatamente 001..151 sem lacunas")

    chart_types = type_chart["types"]
    if chart_types != OFFICIAL_TYPES:
        raise ValueError("type_chart.json deve usar exatamente os TIPOS OFICIAIS e na ordem canônica")
    types = set(chart_types)
    for move in moves:
        if move["type"] not in types:
            raise ValueError(f"Move com tipo inválido: {move['move_id']} -> {move['type']}")
        if not (0 <= int(move["power"]) <= 250):
            raise ValueError(f"Power fora do range: {move['move_id']}")
        acc = move.get("accuracy")
        if acc is not None and not (1 <= int(acc) <= 100):
            raise ValueError(f"Accuracy fora do range: {move['move_id']}")

    for eclimon in eclimons:
        eid = eclimon["eclimon_id"]
        if not re.match(r"^eclimon_\d{3}_[a-z0-9_]+$", eid):
            raise ValueError(f"Formato de eclimon_id inválido: {eid}")
        if len(eclimon.get("types", [])) not in {1, 2}:
            raise ValueError(f"{eid} precisa ter 1 ou 2 tipos")
        for t in eclimon.get("types", []):
            if t not in types:
                raise ValueError(f"{eid} possui tipo inválido: {t}")
        for move in eclimon.get("learnset_level", []):
            if move["move_id"] not in move_ids:
                raise ValueError(f"Learnset inválido em {eid}: {move['move_id']}")
        for evolution in eclimon.get("evolutions", []):
            target = evolution.get("to")
            if target not in eclimon_ids:
                raise ValueError(f"Evolução inválida em {eid}: {target}")

    for trainer in trainers:
        for member in trainer.get("party", []):
            if member["eclimon_id"] not in eclimon_ids:
                raise ValueError(f"Trainer com eclimon inválido: {trainer['trainer_id']}")
            for move_id in member.get("moves", []):
                if move_id not in move_ids:
                    raise ValueError(f"Trainer com move inválido: {trainer['trainer_id']} -> {move_id}")

    for table in encounter_tables:
        if not (0.0 <= float(table["base_rate"]) <= 1.0):
            raise ValueError(f"Encounter rate fora do range: {table['encounter_table_id']}")
        for slot in table.get("slots", []):
            if slot["eclimon_id"] not in eclimon_ids:
                raise ValueError(f"Encounter com eclimon inválido: {table['encounter_table_id']}")
            if int(slot["min_level"]) > int(slot["max_level"]):
                raise ValueError(f"Range de level inválido em {table['encounter_table_id']}")

    for map_data in maps_index:
        if map_data["encounter_table_id"] not in encounter_ids:
            raise ValueError(f"Mapa com encounter_table_id inválido: {map_data['map_id']}")
        for conn in map_data.get("connections", []):
            if conn["to_map_id"] not in map_ids:
                raise ValueError(f"Conexão de mapa inválida: {map_data['map_id']} -> {conn['to_map_id']}")

    print("Data validation passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
