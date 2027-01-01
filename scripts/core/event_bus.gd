extends Node
## Signals shared by every system. Systems talk through here, not to each other.

signal flag_set(flag: String)
signal item_added(id: String)
signal clue_added(id: String)
signal objective_changed(text: String)
signal toast(text: String)
signal subtitle(speaker: String, text: String, seconds: float)
signal open_document(clue_id: String)
signal open_terminal(terminal: Node)
signal open_keypad(keypad: Node)
signal open_breakers(panel: Node)
signal open_pool(pool: Node)
signal open_shadow(room: Node)
signal open_knock(room: Node)
signal open_hiding(room: Node)
signal ask_choice(question: String, action: Callable)
signal puzzle_failed         ## a wrong try, or a start again: three of these offer the next step
signal settings_changed
