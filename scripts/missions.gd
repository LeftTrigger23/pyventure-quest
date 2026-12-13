class_name Missions
## The Python challenges, taken from the four missions in Trail Station, the
## LibGDX version of this game. Each one has a question, the right answer, a wrong answer with
## a hint for it, and a recap with a short Python example.
## The prototype uses only the first one; the rest are ready for later NPCs.

const ALL := [
	{
		"id": "beacon",
		"title": "Signal the beacon",
		"question": "The beacon responds when the terminal displays LIGHT. Which command sends that message?",
		"correct": "print('LIGHT')",
		"wrong": "print(LIGHT)",
		"choices": ["print('LIGHT')", "print(LIGHT)"],
		"hint": "Without quotes, Python looks for a variable called LIGHT. Try again.",
		"success": "The terminal shows LIGHT and the beacon flares up.",
		"concept": "Printing text",
		"explanation": "Quotes mark text. Parentheses pass that text to print().",
		"example": "print('Hello!')",
	},
	{
		"id": "score",
		"title": "Name the score",
		"question": "Your robot needs a label for its score. Which name can Python use?",
		"correct": "robot_score",
		"wrong": "class",
		"choices": ["robot_score", "class"],
		"hint": "class is a keyword Python uses to define classes. Try another name.",
		"concept": "Variable names",
		"explanation": "A variable name is a label for a value. Use names that describe what they store.",
		"example": "robot_score = 10",
	},
	{
		"id": "vault",
		"title": "Unlock the vault",
		"question": "The vault expects a text code. Which value does Python treat as text?",
		"correct": "'42'",
		"wrong": "42",
		"choices": ["'42'", "42"],
		"hint": "42 without quotes is an integer. Look for the value with quotes.",
		"concept": "Strings and integers",
		"explanation": "A string is text. An integer is a whole number. Quotes make '42' text.",
		"example": "print(type('42'))",
	},
]


static func get_mission(id: String) -> Dictionary:
	for mission in ALL:
		if mission["id"] == id:
			return mission
	return {}
