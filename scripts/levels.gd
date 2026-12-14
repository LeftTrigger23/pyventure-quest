class_name Levels
## Map data. Each level is a text layout (one character per 16x16 tile, from
## basictiles.png by Lanea Zimmerman, CC-BY 4.0) plus the things placed on it.
## Edit a layout to change a map; every row must be the same length.

# Atlas coordinates (column, row) in basictiles.png.
const GRASS := Vector2i(3, 1)
const FLOWERS := Vector2i(4, 1)
const SAND := Vector2i(2, 1)
const WATER := Vector2i(5, 1)
const WOOD := Vector2i(0, 1)
const STONE_FLOOR := Vector2i(6, 1)
const CARPET := Vector2i(1, 1)
const WALL := Vector2i(0, 0)
const BRICK := Vector2i(4, 0)
const DOOR := Vector2i(0, 6)
const DOORWAY := Vector2i(2, 6)
const ROUND_TREE := Vector2i(6, 4)
const PINE_TREE := Vector2i(6, 3)
const BUSH := Vector2i(3, 2)
const ROCKS := Vector2i(2, 7)
const CABINET := Vector2i(6, 6)
const DRAWERS := Vector2i(7, 6)
const POT := Vector2i(3, 3)
const STATUE := Vector2i(7, 4)
const SIGN := Vector2i(3, 8)
const TORCH := Vector2i(4, 7)

## Tiles that block movement.
const SOLID := [WATER, WALL, BRICK, DOOR, DOORWAY, ROUND_TREE, PINE_TREE, BUSH, ROCKS, CABINET, DRAWERS, POT]

## Ground tile and optional object tile for each layout character.
const LEGEND := {
	".": [GRASS, null], ",": [FLOWERS, null], "=": [SAND, null], "~": [WATER, null],
	"T": [GRASS, ROUND_TREE], "P": [GRASS, PINE_TREE], "b": [GRASS, BUSH], "r": [GRASS, ROCKS],
	"_": [STONE_FLOOR, null], "c": [CARPET, null], "#": [WALL, null], "D": [DOOR, null],
	"s": [STONE_FLOOR, CABINET], "d": [STONE_FLOOR, DRAWERS], "p": [STONE_FLOOR, POT],
	"B": [BRICK, null], "w": [WOOD, null], "q": [WOOD, POT], "k": [WOOD, DRAWERS],
}

const ARCHIVE := {
	"id": "archive",
	"title": "Stage 1 · The Archive",
	"music": "stage1",
	"floor": "_",
	"spawn": Vector2i(4, 10),
	"layout": [
		"##############################",
		"#_s_s_s_s_#_d___d___d_#p____p#",
		"#_________#___________#______#",
		"#_________#___________#______#",
		"#_________#___________#______#",
		"#_________#___________#______#",
		"#_____________________#p____p#",
		"#_____________________###_####",
		"#ccccccccccccccccccccc#______#",
		"#_____________________#__c___#",
		"#_________#______________c___#",
		"#_________#______________c___D",
		"#_________#______________c___#",
		"#_________#___________#__c___#",
		"#p_______p#p_________p#______#",
		"##############################",
	],
	# id: who or what it is; look: character sprite; tile: object sprite.
	"things": [
		{"id": "ram", "name": "Ram", "look": "ram", "cell": Vector2i(3, 4)},
		{"id": "pip", "name": "Pip", "look": "pip", "cell": Vector2i(7, 11)},
		{"id": "monty", "name": "Monty", "look": "monty", "cell": Vector2i(8, 4)},
		{"id": "exhibit_abacus", "name": "Exhibit", "tile": STATUE, "cell": Vector2i(12, 3)},
		{"id": "exhibit_engine", "name": "Exhibit", "tile": STATUE, "cell": Vector2i(14, 3)},
		{"id": "exhibit_eniac", "name": "Exhibit", "tile": STATUE, "cell": Vector2i(16, 3)},
		{"id": "exhibit_hopper", "name": "Exhibit", "tile": STATUE, "cell": Vector2i(18, 3)},
		{"id": "exhibit_pc", "name": "Exhibit", "tile": STATUE, "cell": Vector2i(20, 3)},
		{"id": "exhibit_python", "name": "Exhibit", "tile": STATUE, "cell": Vector2i(16, 6)},
		{"id": "hex", "name": "Hex", "look": "hex", "cell": Vector2i(16, 11)},
		{"id": "binary_sign", "name": "Sign", "tile": SIGN, "cell": Vector2i(24, 8)},
		{"id": "byte", "name": "Byte", "look": "byte", "cell": Vector2i(25, 3)},
		{"id": "sudo", "name": "Sudo", "look": "sudo", "cell": Vector2i(27, 12)},
		{"id": "archive_door", "name": "Door", "door": true, "cell": Vector2i(29, 11)},
	],
}

const TRAIL_STATION := {
	"id": "trail_station",
	"title": "Stage 2 · Trail Station",
	"music": "stage2",
	"floor": ".",
	"spawn": Vector2i(1, 11),
	"layout": [
		"TPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTP",
		"P............T.....,.........,..P......T",
		"T.b..........P.,........,.......T......P",
		"P........r...T................,.P...,..T",
		"T............P..,.........,.....T......P",
		"P............PTPTPTPTP=PTPTPTPTPT..r...T",
		"T.....................=................P",
		"P..=========..........=................T",
		"T..=========..........=..............b.P",
		"P..=========,.........=................T",
		"T..=========..........=................P",
		"D======================================D",
		"T..=========........=........=.........P",
		"P..=========........=........=...,.....T",
		"T..=========..b.....=........=.........P",
		"P.................................~~~..T",
		"T.,..............b........,.......~~~..P",
		"P...~~~~~.........................~~~..T",
		"T...~~~~~..,...........................P",
		"P...~~~~~...............r..............T",
		"T...~~~~~.....,................b.......P",
		"P......................................T",
		"T......................................P",
		"PTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPTPT",
	],
	"things": [
		{"id": "ada", "name": "Ada", "look": "ada", "cell": Vector2i(6, 9)},
		{"id": "terminal", "name": "Terminal", "tile": SIGN, "cell": Vector2i(8, 9)},
		{"id": "beacon", "name": "Beacon", "tile": TORCH, "cell": Vector2i(9, 9)},
		{"id": "var", "name": "Var", "look": "var", "cell": Vector2i(15, 9)},
		{"id": "flo", "name": "Flo", "look": "flo", "cell": Vector2i(20, 15)},
		{"id": "indy", "name": "Indy", "look": "indy", "cell": Vector2i(26, 8)},
		{"id": "charlie", "name": "Charlie", "look": "charlie", "cell": Vector2i(29, 15)},
		{"id": "dixie", "name": "Dixie", "look": "dixie", "cell": Vector2i(33, 9)},
		{"id": "grove_sign", "name": "Sign", "tile": SIGN, "cell": Vector2i(21, 6)},
		{"id": "nona", "name": "Nona", "look": "nona", "cell": Vector2i(17, 3)},
		{"id": "pickle", "name": "Pickle", "look": "pickle", "cell": Vector2i(27, 3)},
		{"id": "root", "name": "Root", "look": "root", "cell": Vector2i(37, 13)},
		{"id": "trail_door", "name": "Door", "door": true, "cell": Vector2i(0, 11)},
		{"id": "gate", "name": "Gate", "door": true, "cell": Vector2i(39, 11)},
	],
}


const CITADEL := {
	"id": "citadel",
	"title": "Stage 3 · The Citadel",
	"music": "stage1",
	"floor": "w",
	"spawn": Vector2i(1, 10),
	"layout": [
		"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
		"BqwwwwwwwwqBkwwwwwwwwwqBkwwwwwwwwwqB",
		"BwwwwwwwwwwBwwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwBwwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwBwwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwBwwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwBwwwwwwwwwwwBwwwwwwwwwwwB",
		"BBBBBBwBBBBBBBBBBwBBBBBBBBBBBwBBBBBB",
		"BqwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwB",
		"BwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwB",
		"DccccccccccccccccccccccccccccccccccD",
		"BwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwB",
		"BqwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwqB",
		"BBBBBBwBBBBBBBBBBwBBBBBBBBBBwBBBBBBB",
		"BwwwwwwwwwwwBwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwwBwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwwBwwwwwwwwwwBwwwwwwwwwwwB",
		"BwwwwwwwwwwwBwwwwwwwwwwBwwwwwwwwwwwB",
		"BqwwwwwwwwwkBqwwwwwwwwqBkwwwwwwwwwqB",
		"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
	],
	"things": [
		{"id": "elif", "name": "Elif", "look": "elif", "cell": Vector2i(5, 3)},
		{"id": "whilma", "name": "Whilma", "look": "whilma", "cell": Vector2i(17, 3)},
		{"id": "def", "name": "Def", "look": "def", "cell": Vector2i(6, 16)},
		{"id": "imogen", "name": "Imogen", "look": "imogen", "cell": Vector2i(17, 16)},
		{"id": "classy", "name": "Classy", "look": "classy", "cell": Vector2i(28, 16)},
		{"id": "wing_sign", "name": "Sign", "tile": SIGN, "cell": Vector2i(28, 8)},
		{"id": "tracey", "name": "Tracey", "look": "tracey", "cell": Vector2i(26, 3)},
		{"id": "bugsy", "name": "Bugsy", "look": "bugsy", "cell": Vector2i(29, 2)},
		{"id": "lambda", "name": "Lambda", "look": "lambda", "cell": Vector2i(32, 3)},
		{"id": "kernel", "name": "Kernel", "look": "kernel", "cell": Vector2i(33, 8)},
		{"id": "citadel_door", "name": "Door", "door": true, "cell": Vector2i(0, 10)},
		{"id": "final_door", "name": "Door", "door": true, "cell": Vector2i(35, 10)},
	],
}

const ALL := {"archive": ARCHIVE, "trail_station": TRAIL_STATION, "citadel": CITADEL}
