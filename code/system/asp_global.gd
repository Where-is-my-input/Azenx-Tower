extends AudioStreamPlayer

const MENU: AudioStream = preload("res://assets/soundtracks/BGM_Menu.mp3")
const BOSS: AudioStream = preload("res://assets/soundtracks/boss/highlyvolcanicstakes.ogg")
const CLIMB: Array[AudioStream] = [
	preload("res://assets/soundtracks/BGM_Alpha.mp3"),
	preload("res://assets/soundtracks/BGM_Beta.mp3"),
	preload("res://assets/soundtracks/BGM_Delta.mp3"),
	preload("res://assets/soundtracks/BGM_Epsilon.mp3"),
	preload("res://assets/soundtracks/BGM_Gamma.mp3"),
	preload("res://assets/soundtracks/BGM_Omega.mp3"),
	preload("res://assets/soundtracks/Viktor Kraus - Approaching the Tower.mp3"),
]

func playRandom() -> void:
	start(CLIMB.pick_random())

func playMainMenu() -> void:
	start(MENU)

func playBoss() -> void:
	start(BOSS)

func start(track: AudioStream) -> void:
	stream = track
	play()

## The menu and the boss keep their track; a climb goes on to another one.
func _on_finished() -> void:
	if stream in CLIMB: playRandom()
	else: play()
