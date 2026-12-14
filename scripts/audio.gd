extends Node
## Autoload "Audio": looping music per area and short sound effects.
## Music and sounds by Juhani Junkala (SubspaceAudio), CC0. See CREDITS.md.
## M toggles mute. Mute and the music and effects volumes are kept in
## user://settings.cfg.

signal mute_changed(muted: bool)

const SETTINGS_PATH := "user://settings.cfg"
const MUSIC := {
	"title": "res://assets/audio/music/title.ogg",
	"stage1": "res://assets/audio/music/stage1.ogg",
	"stage2": "res://assets/audio/music/stage2.ogg",
}
const SFX := {
	"text": "res://assets/audio/sfx/text.wav",
	"select": "res://assets/audio/sfx/select.wav",
	"correct": "res://assets/audio/sfx/correct.wav",
	"wrong": "res://assets/audio/sfx/wrong.wav",
	"fanfare": "res://assets/audio/sfx/fanfare.wav",
	"talk": "res://assets/audio/sfx/talk.wav",
	"door": "res://assets/audio/sfx/door.wav",
}
const MUSIC_DB := -12.0
const SFX_DB := -6.0

var muted := false
## Volumes from 0 to 100, set in Settings.
var music_volume := 100
var sfx_volume := 100
var current_music := ""
## Names of every sound played, newest last (used by the automated tests).
var played: Array[String] = []

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Quit through quit_game() so audio is released before the engine shuts down.
	get_tree().auto_accept_quit = false
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = MUSIC_DB
	add_child(_music_player)
	for i in 4:
		var player := AudioStreamPlayer.new()
		player.volume_db = SFX_DB
		add_child(player)
		_sfx_players.append(player)
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		muted = bool(config.get_value("audio", "muted", false))
		music_volume = clampi(int(config.get_value("audio", "music_volume", 100)), 0, 100)
		sfx_volume = clampi(int(config.get_value("audio", "sfx_volume", 100)), 0, 100)
	_apply_mute()
	_apply_volumes()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M:
		toggle_mute()


func play_music(track: String) -> void:
	if track == current_music or not MUSIC.has(track):
		return
	current_music = track
	var stream: AudioStream = load(MUSIC[track])
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	_music_player.stream = stream
	_music_player.play()


func play(sound: String) -> void:
	if not SFX.has(sound):
		push_warning("Unknown sound: " + sound)
		return
	played.append(sound)
	var stream: AudioStream = load(SFX[sound])
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.play()
			return
	_sfx_players[0].stream = stream
	_sfx_players[0].play()


func toggle_mute() -> void:
	muted = not muted
	_apply_mute()
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("audio", "muted", muted)
	config.save(SETTINGS_PATH)
	mute_changed.emit(muted)


func set_music_volume(value: int) -> void:
	music_volume = clampi(value, 0, 100)
	_apply_volumes()
	_save_setting("music_volume", music_volume)


func set_sfx_volume(value: int) -> void:
	sfx_volume = clampi(value, 0, 100)
	_apply_volumes()
	_save_setting("sfx_volume", sfx_volume)


## 100 is the normal mix; lower values turn it down; 0 is silent.
func _apply_volumes() -> void:
	_music_player.volume_db = _to_db(MUSIC_DB, music_volume)
	for player in _sfx_players:
		player.volume_db = _to_db(SFX_DB, sfx_volume)


static func _to_db(base: float, volume: int) -> float:
	return -80.0 if volume <= 0 else base + linear_to_db(volume / 100.0)


func _save_setting(key: String, value) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("audio", key, value)
	config.save(SETTINGS_PATH)


func _apply_mute() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		# The game scene can hold the quit once, to warn about unsaved progress.
		var scene := get_tree().current_scene
		if scene and scene.has_method("allow_quit") and not scene.allow_quit():
			return
		quit_game()


## Stop all sound, give the audio server a moment to let go of it, then quit.
## Quitting while music plays makes Godot warn about leaked audio objects.
func quit_game() -> void:
	_music_player.stop()
	_music_player.stream = null
	for player in _sfx_players:
		player.stop()
		player.stream = null
	current_music = ""
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()


func _exit_tree() -> void:
	# Stop and release streams so nothing is still playing when the game quits.
	_music_player.stop()
	_music_player.stream = null
	for player in _sfx_players:
		player.stop()
		player.stream = null
