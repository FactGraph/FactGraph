"""Use the menu and the three unchanged positions from the river exercise."""

import importlib.util
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "020-packages" / "table.py"
spec = importlib.util.spec_from_file_location("packages_table", SOURCE)
table = importlib.util.module_from_spec(spec)
spec.loader.exec_module(table)

DOMAINS = table.DOMAINS
SLOTS = table.SLOTS
MENU = tuple(tuple(draft[slot] for slot in SLOTS) for draft in table.coherent_menu())
