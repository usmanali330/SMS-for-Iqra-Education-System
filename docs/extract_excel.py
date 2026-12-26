#!/usr/bin/env python3
"""Create a structural and formula inventory for client_fees.xlsx."""

from __future__ import annotations

import argparse
import re
from collections import Counter
from datetime import date, datetime, time
from pathlib import Path
from typing import Any

from openpyxl import load_workbook
from openpyxl.utils import get_column_letter


SHEET_LAYOUTS = {
    "Read Me": ("Instructions and operating rules", []),
    "Print Cards": ("Monthly fee card (parent and school copies)", [8]),
    "Settings": ("School settings and session configuration", []),
    "Students": ("Student fee register and balance/defaulter list", [1]),
    "Bills": ("Bill ledger", [1]),
    "Payments": ("Payment and receipt ledger", [1]),
    "Monthly Bills": ("Monthly bill generator", [4]),
    "Student Statement": (
        "Student ledger with monthly and lifetime summaries",
        [11, 27],
    ),
}
SHEET_REFERENCE = re.compile(
    r"(?:'((?:[^']|'')+)'|([A-Za-z_][A-Za-z0-9_. ]*))!"
)


def markdown(value: Any) -> str:
    if value is None:
        return ""
    text = str(value).replace("\r\n", "\n").replace("\r", "\n")
    return text.replace("|", r"\|").replace("\n", "<br>")


def describe_type(value: Any, cell_data_type: str) -> str:
    if cell_data_type == "f":
        return "formula"
    if cell_data_type == "e":
        return "error"
    if value is None:
        return "blank"
    if isinstance(value, bool):
        return "boolean"
    if isinstance(value, (datetime, date, time)):
        return "date/time"
    if isinstance(value, (int, float)):
        return "number"
    return "text"


def used_cells(ws: Any) -> list[Any]:
    return [
        cell
        for row in ws.iter_rows()
        for cell in row
        if cell.value is not None
    ]


def format_value(cell: Any) -> str:
    value = cell.value
    if isinstance(value, (datetime, date, time)):
        return value.isoformat()
    return str(value) if value is not None else ""


def report_sheet(
    formula_ws: Any,
    value_ws: Any,
) -> list[str]:
    cells = used_cells(formula_ws)
    sheet_title = formula_ws.title
    first_row = min((cell.row for cell in cells), default=1)
    last_row = max((cell.row for cell in cells), default=1)
    first_col = min((cell.column for cell in cells), default=1)
    last_col = max((cell.column for cell in cells), default=1)
    layout, header_rows = SHEET_LAYOUTS.get(
        sheet_title, ("No layout classification configured", [])
    )
    lines = [
        f"## Sheet: {sheet_title}",
        "",
        f"- **Used range:** `{formula_ws.calculate_dimension()}`",
        f"- **Visibility:** `{formula_ws.sheet_state}`",
        f"- **Workbook role:** {layout}",
        "",
        "### Column headers and observed data types",
        "",
    ]

    if header_rows:
        lines.extend(
            [
                "| Header row | Column | Header cell | Header | "
                "Observed data types (below header) |",
                "|---:|---|---|---|---|",
            ]
        )
        for header_row in header_rows:
            next_header = min(
                (row for row in header_rows if row > header_row),
                default=last_row + 1,
            )
            section_end = {
                ("Student Statement", 11): 23,
                ("Student Statement", 27): 43,
            }.get((sheet_title, header_row), next_header - 1)
            section_end = min(section_end, last_row)
            for column in range(first_col, last_col + 1):
                header_cell = formula_ws.cell(row=header_row, column=column)
                types = Counter()
                for row in range(header_row + 1, section_end + 1):
                    cell = formula_ws.cell(row=row, column=column)
                    value_cell = value_ws.cell(row=row, column=column)
                    types[describe_type(value_cell.value, cell.data_type)] += 1
                type_text = ", ".join(
                    f"{kind}: {count}" for kind, count in sorted(types.items())
                ) or "no data rows"
                lines.append(
                    f"| {header_row} | {get_column_letter(column)} | "
                    f"{header_cell.coordinate} | "
                    f"{markdown(header_cell.value) if header_cell.value is not None else '(blank)'} | "
                    f"{type_text} |"
                )
    else:
        lines.extend(
            [
                "No formal column-header row; this worksheet is a title, "
                "instructions, or key/value layout.",
                "",
                "| Column | Header | Observed data types (below title row) |",
                "|---|---|---|",
            ]
        )
        for column in range(first_col, last_col + 1):
            types = Counter()
            for row in range(first_row + 1, last_row + 1):
                cell = formula_ws.cell(row=row, column=column)
                value_cell = value_ws.cell(row=row, column=column)
                types[describe_type(value_cell.value, cell.data_type)] += 1
            type_text = ", ".join(
                f"{kind}: {count}" for kind, count in sorted(types.items())
            ) or "no data rows"
            lines.append(
                f"| {get_column_letter(column)} | (no formal header) | "
                f"{type_text} |"
            )

    sample_sections = [
        (header_row, min(last_row, header_row + 10))
        for header_row in header_rows
    ] or [(first_row, min(last_row, first_row + 10))]
    lines.extend(["", "### Sample rows (first 10 data rows per section)", ""])
    for header_row, sample_end in sample_sections:
        lines.extend(
            [
                f"#### Rows after header/title row {header_row}",
                "",
                "| Row | Values by column |",
                "|---:|---|",
            ]
        )
        for row in range(header_row + 1, sample_end + 1):
            values = []
            for column in range(first_col, last_col + 1):
                cell = value_ws.cell(row=row, column=column)
                values.append(
                    f"{get_column_letter(column)}="
                    f"{markdown(format_value(cell))}"
                )
            lines.append(f"| {row} | {'; '.join(values)} |")
        if sample_end <= header_row:
            lines.append("| (none) | No data rows below this header. |")

    lines.extend(["", "### Formulas and cached values", ""])
    formula_cells = [
        cell for cell in cells if cell.data_type == "f"
    ]
    if formula_cells:
        lines.extend(
            [
                "| Cell | Formula | Cached value (`data_only=True`) |",
                "|---|---|---|",
            ]
        )
        for cell in formula_cells:
            cached = value_ws[cell.coordinate].value
            lines.append(
                f"| {cell.coordinate} | `{markdown(cell.value)}` | "
                f"{markdown(format_value(value_ws[cell.coordinate])) or '(no cached value)'} |"
            )
    else:
        lines.append("No formulas found.")

    references: set[str] = set()
    for cell in formula_cells:
        for quoted, unquoted in SHEET_REFERENCE.findall(str(cell.value)):
            reference = (quoted or unquoted).replace("''", "'").strip()
            if reference and reference != sheet_title:
                references.add(reference)
    lines.extend(["", "### Cross-sheet references", ""])
    if references:
        lines.extend(
            f"- Formula references sheet **{name}**."
            for name in sorted(references)
        )
    else:
        lines.append("No cross-sheet references found in formulas.")

    lines.extend(["", "### Data validations and dropdown lists", ""])
    validations = list(formula_ws.data_validations.dataValidation)
    if validations:
        for validation in validations:
            lines.append(
                f"- Type `{validation.type}`, cells `{validation.sqref}`, "
                f"operator `{validation.operator}`, allow blank "
                f"`{validation.allow_blank}`; formula1 "
                f"`{validation.formula1}`; formula2 "
                f"`{validation.formula2}`."
            )
            if validation.type == "list":
                lines.append("  - This validation is a dropdown list.")
    else:
        lines.append("No data validations found.")

    lines.extend(["", "### Merged cells", ""])
    merged = sorted(str(cell_range) for cell_range in formula_ws.merged_cells.ranges)
    lines.extend(f"- `{cell_range}`" for cell_range in merged)
    if not merged:
        lines.append("No merged cells.")

    lines.extend(["", "### Conditional formatting", ""])
    conditional_count = 0
    for conditional_range in formula_ws.conditional_formatting:
        rules = formula_ws.conditional_formatting[conditional_range]
        for rule in rules:
            conditional_count += 1
            lines.append(
                f"- Range `{conditional_range}`; rule type `{rule.type}`; "
                f"operator `{rule.operator}`; priority `{rule.priority}`; "
                f"formula `{'; '.join(rule.formula or [])}`."
            )
    if conditional_count == 0:
        lines.append("No conditional formatting rules.")

    lines.extend(["", "### Number formats", ""])
    formatted_cells = [
        cell for cell in cells if cell.number_format != "General"
    ]
    if formatted_cells:
        for cell in formatted_cells:
            lines.append(
                f"- `{cell.coordinate}`: `{markdown(cell.number_format)}` "
                f"(value: `{markdown(format_value(value_ws[cell.coordinate]))}`)."
            )
    else:
        lines.append("All populated cells use the General number format.")

    lines.extend(["", "### Hidden columns", ""])
    hidden_columns = [
        get_column_letter(column)
        for column in range(1, max(formula_ws.max_column, 1) + 1)
        if formula_ws.column_dimensions[get_column_letter(column)].hidden
    ]
    lines.extend(f"- `{column}`" for column in hidden_columns)
    if not hidden_columns:
        lines.append("No hidden columns.")

    lines.extend(["", "### Print layout", ""])
    page_setup = formula_ws.page_setup
    lines.extend(
        [
            f"- Print area: `{formula_ws.print_area}`",
            f"- Print titles rows: `{formula_ws.print_title_rows}`",
            f"- Print titles columns: `{formula_ws.print_title_cols}`",
            f"- Orientation: `{page_setup.orientation}`",
            f"- Paper size: `{page_setup.paperSize}`",
            f"- Fit to page: width `{page_setup.fitToWidth}`, "
            f"height `{page_setup.fitToHeight}`, scale `{page_setup.scale}`",
            f"- Page margins (inches): left `{formula_ws.page_margins.left}`, "
            f"right `{formula_ws.page_margins.right}`, top "
            f"`{formula_ws.page_margins.top}`, bottom "
            f"`{formula_ws.page_margins.bottom}`",
            f"- Header: `{formula_ws.oddHeader.center.text}`",
            f"- Footer: `{formula_ws.oddFooter.center.text}`",
        ]
    )
    lines.append(f"- Workbook role: {layout}.")

    return lines


def build_report(workbook_path: Path) -> str:
    formula_workbook = load_workbook(workbook_path, data_only=False)
    value_workbook = load_workbook(workbook_path, data_only=True)
    lines = [
        "# Excel Workbook Analysis",
        "",
        f"- **Workbook:** `{workbook_path.name}`",
        f"- **Sheets:** {len(formula_workbook.worksheets)}",
        "",
        "## Workbook-level metadata",
        "",
        "### Sheet visibility",
        "",
    ]
    for sheet_index, sheet in enumerate(formula_workbook.worksheets):
        lines.append(
            f"- `{sheet.title}`: `{sheet.sheet_state}`"
            + (" (hidden)" if sheet.sheet_state != "visible" else "")
        )

    lines.extend(["", "### Hidden sheets", ""])
    hidden_sheets = [
        sheet.title
        for sheet in formula_workbook.worksheets
        if sheet.sheet_state != "visible"
    ]
    lines.extend(f"- `{title}`" for title in hidden_sheets)
    if not hidden_sheets:
        lines.append("No hidden sheets.")

    lines.extend(["", "### Named ranges", ""])
    defined_names = list(formula_workbook.defined_names.values())
    if defined_names:
        for defined_name in defined_names:
            lines.append(
                f"- `{defined_name.name}`: `{defined_name.attr_text}`; "
                f"scope sheet index `{defined_name.localSheetId}`; "
                f"hidden `{defined_name.hidden}`."
            )
    else:
        lines.append("No named ranges.")

    for formula_ws in formula_workbook.worksheets:
        lines.extend(["", "---", ""])
        lines.extend(report_sheet(formula_ws, value_workbook[formula_ws.title]))

    formula_workbook.close()
    value_workbook.close()
    return "\n".join(lines) + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "workbook",
        nargs="?",
        type=Path,
        default=Path(__file__).resolve().parent.parent / "client_fees.xlsx",
        help="Workbook to inspect (default: repository-root/client_fees.xlsx)",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=Path(__file__).resolve().parent / "excel_analysis.md",
        help="Markdown report output path",
    )
    args = parser.parse_args()
    workbook_path = args.workbook.resolve()
    if not workbook_path.is_file():
        parser.error(f"Workbook not found: {workbook_path}")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(build_report(workbook_path), encoding="utf-8")
    print(f"Wrote full workbook analysis to {args.output.resolve()}")


if __name__ == "__main__":
    main()
