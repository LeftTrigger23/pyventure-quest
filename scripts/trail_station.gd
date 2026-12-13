class_name TrailStation
## Trail Station: the start of Stage 2 (coming soon). For now it has Ada's
## beacon mission from the LibGDX game and the door back to the Archive.


static func talk(id: String, game) -> void:
	var d = game.dialogue
	match id:
		"ada":
			d.begin("Ada")
			if Game.is_done("beacon"):
				await d.say("The beacon is shining again! Stage 2 is still being built. More missions are coming soon.")
			else:
				await d.say("You made it out of the Archive! I'm Ada. The station beacon went dark, and the terminal only takes Python. Can you help?")
				await d.teach(Missions.get_mission("beacon"))
				Game.mark_done("beacon")
				game.refresh_props()
			d.end()
		"terminal":
			d.begin("Terminal")
			await d.say("> LIGHT" if Game.is_done("beacon") else "> Waiting for a Python command...")
			d.end()
		"beacon":
			d.begin("Beacon")
			await d.say("The beacon is shining brightly." if Game.is_done("beacon") else "The beacon is dark and cold.")
			d.end()
		"trail_door":
			await game.go_to_level("archive")
