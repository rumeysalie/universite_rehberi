from __future__ import annotations

import argparse
import json
import re
import unicodedata
import zipfile
from dataclasses import dataclass
from pathlib import Path
from typing import Any
from xml.etree import ElementTree as ET


NS = {"x": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}


@dataclass(frozen=True)
class SheetConfig:
    path: str
    level: str
    department_key: str
    duration_key: str | None
    university_type_key: str


SHEETS = [
    SheetConfig(
        path="xl/worksheets/sheet1.xml",
        level="lisans",
        department_key="Program Ad\u0131",
        duration_key="\u00d6\u011fretim S\u00fcresi",
        university_type_key="\u00dcniversite T\u00fcr\u00fc",
    ),
    SheetConfig(
        path="xl/worksheets/sheet2.xml",
        level="onlisans",
        department_key="Program",
        duration_key=None,
        university_type_key="\u00dcniv. T\u00fcr\u00fc",
    ),
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="YOK Atlas Excel exportunu uygulamanin programs.json formatina cevirir.",
    )
    parser.add_argument(
        "--input",
        default="yokatlas_export_sorted.xlsx",
        help="Kaynak xlsx dosya yolu",
    )
    parser.add_argument(
        "--output",
        default="assets/data/programs.json",
        help="Uretilecek JSON dosya yolu",
    )
    parser.add_argument(
        "--default-field",
        default="Bilinmiyor",
        help="Excelde puan turu olmadigi icin kullanilacak varsayilan alan",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    input_path = Path(args.input)
    output_path = Path(args.output)

    if not input_path.exists():
        raise SystemExit(f"Girdi dosyasi bulunamadi: {input_path}")

    programs = convert_workbook(input_path, args.default_field)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(
        json.dumps(programs, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    print(f"{len(programs)} program yazildi: {output_path}")


def convert_workbook(path: Path, default_field: str) -> list[dict[str, Any]]:
    programs: list[dict[str, Any]] = []

    with zipfile.ZipFile(path) as workbook:
        for config in SHEETS:
            root = ET.fromstring(workbook.read(config.path))
            header_map: dict[str, str] = {}

            for row in root.findall(".//x:sheetData/x:row", NS):
                row_number = int(row.attrib["r"])
                values = read_row(row)
                if row_number == 1:
                    header_map = values
                    continue

                program = build_program(values, header_map, config, default_field)
                if program is not None:
                    programs.append(program)

    programs.sort(key=lambda item: (item["department"], item["university"]))
    return programs


def read_row(row: ET.Element) -> dict[str, str]:
    values: dict[str, str] = {}
    for cell in row.findall("x:c", NS):
        reference = cell.attrib.get("r", "")
        column = re.match(r"[A-Z]+", reference)
        if not column:
            continue
        values[column.group()] = read_cell(cell).strip()
    return values


def read_cell(cell: ET.Element) -> str:
    cell_type = cell.attrib.get("t")
    if cell_type == "inlineStr":
        return "".join(cell.itertext()).strip()
    value = cell.findtext("x:v", default="", namespaces=NS)
    return value.strip()


def build_program(
    values: dict[str, str],
    header_map: dict[str, str],
    config: SheetConfig,
    default_field: str,
) -> dict[str, Any] | None:
    by_header = {
        header_map[column]: normalize_text(value)
        for column, value in values.items()
        if column in header_map
    }

    yop_code = by_header.get("YOP Kodu", "")
    university = title_case_turkish(by_header.get("\u00dcniversite", ""))
    department = title_case_turkish(by_header.get(config.department_key, ""))
    city = title_case_turkish(by_header.get("\u015eehir", ""))

    if not yop_code or not university or not department or not city:
        return None

    duration = normalize_duration(
        by_header.get(config.duration_key, "") if config.duration_key else ""
    )
    if not duration:
        duration = "4 Yillik" if config.level == "lisans" else "2 Yillik"

    field = normalize_field(by_header.get("Puan T\u00fcr\u00fc", ""), default_field)
    stats = build_stats(by_header)
    if not stats:
        return None

    return {
        "id": yop_code,
        "university": university,
        "department": department,
        "city": city,
        "type": by_header.get(config.university_type_key, "Bilinmiyor"),
        "field": field,
        "eduType": by_header.get("\u00d6\u011fretim T\u00fcr\u00fc", "Bilinmiyor"),
        "scholarship": normalize_scholarship(by_header.get("\u00dccret/Burs", "")),
        "level": config.level,
        "duration": duration,
        "stats": stats,
    }


def build_stats(row: dict[str, str]) -> list[dict[str, Any]]:
    stats: list[dict[str, Any]] = []
    for year in (2025, 2024, 2023, 2022):
        base_rank = parse_rank(row.get(f"Taban Ba\u015far\u0131 S\u0131ras\u0131 {year}", ""))
        base_score = parse_score(row.get(f"Taban Puan {year}", ""))
        quota = parse_quota(row.get(f"Kontenjan {year}", ""))
        placed = parse_placed(row.get(f"Yerle\u015fen {year}", ""))

        if all(value is None for value in (base_rank, base_score, quota, placed)):
            continue

        stats.append(
            {
                "year": year,
                "baseRank": base_rank or 0,
                "baseScore": base_score or 0.0,
                "quota": quota or 0,
                "placed": placed or 0,
            }
        )

    return stats


def normalize_text(value: str) -> str:
    value = unicodedata.normalize("NFKC", value)
    value = value.replace("\xa0", " ")
    return " ".join(value.split())


def title_case_turkish(value: str) -> str:
    lower = normalize_text(value).lower()
    lower = lower.replace("i\u0307", "i")
    pieces = [piece for piece in re.split(r"(\s+|-)", lower) if piece]
    titled = "".join(
        turkish_capitalize(piece) if piece.strip() and piece != "-" else piece
        for piece in pieces
    )
    return unicodedata.normalize("NFC", titled)


def turkish_capitalize(value: str) -> str:
    if not value:
        return value
    mapping = {"i": "\u0130", "\u0131": "I"}
    first = mapping.get(value[0], value[0].upper())
    return first + value[1:]


def normalize_duration(value: str) -> str:
    cleaned = normalize_text(value)
    return cleaned.strip("()")


def normalize_scholarship(value: str) -> str:
    cleaned = normalize_text(value)
    if cleaned == "\u00dccretsiz":
        return "0"
    return cleaned or "Bilinmiyor"


def normalize_field(value: str, default_field: str) -> str:
    cleaned = normalize_text(value).upper()
    if cleaned in {"", "---"}:
        return default_field
    if cleaned == "TYT":
        return "TYT"
    return cleaned


def parse_rank(value: str) -> int | None:
    cleaned = normalize_text(value)
    if cleaned in {"", "---"}:
        return None
    digits = re.sub(r"\D", "", cleaned)
    return int(digits) if digits else None


def parse_score(value: str) -> float | None:
    cleaned = normalize_text(value)
    if cleaned in {"", "---"}:
        return None
    cleaned = cleaned.replace(".", "").replace(",", ".")
    try:
        return float(cleaned)
    except ValueError:
        return None


def parse_quota(value: str) -> int | None:
    cleaned = normalize_text(value)
    if cleaned in {"", "---"}:
        return None
    first_part = cleaned.split("(")[0]
    numbers = [int(item) for item in re.findall(r"\d+", first_part)]
    return sum(numbers) if numbers else None


def parse_placed(value: str) -> int | None:
    cleaned = normalize_text(value)
    if cleaned in {"", "---"}:
        return None
    leading = re.match(r"\d+", cleaned)
    if leading:
        return int(leading.group())
    numbers = [int(item) for item in re.findall(r"\d+", cleaned)]
    return numbers[0] if numbers else None


if __name__ == "__main__":
    main()
