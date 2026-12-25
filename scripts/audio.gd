extends Node

var music := AudioStreamPlayer.new()
var effects := AudioStreamPlayer.new()
var tones: Dictionary = {}

func _ready() -> void:
	add_child(music)
	add_child(effects)
	tones["tap"] = make_sound([440.0], 0.07, false)
	tones["good"] = make_sound([523.25, 659.25, 783.99], 0.13, false)
	tones["bad"] = make_sound([220.0, 164.81], 0.18, false)
	tones["electric"] = make_buzz()
	tones["boom"] = make_rumble()
	var loop: AudioStreamMP3 = preload("res://assets/spongebob_music.mp3")
	loop.loop = true
	music.stream = loop
	if DisplayServer.get_name() != "headless":
		music.play()

func make_sound(notes: Array, duration: float, looped: bool) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * notes.size() * 2)
	for n in range(notes.size()):
		for i in range(count):
			var t := float(i) / rate
			var envelope := minf(1.0, t * 35.0) * minf(1.0, (duration - t) * 12.0)
			var wave := sin(TAU * float(notes[n]) * t) + 0.18 * sin(TAU * float(notes[n]) * 2.0 * t)
			bytes.encode_s16((n * count + i) * 2, int(wave * envelope * 3700.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count * notes.size()
	return stream

func make_buzz() -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * 0.55)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var noise := RandomNumberGenerator.new()
	noise.seed = 831
	for i in range(count):
		var t := float(i)/rate
		var envelope := minf(1, t*80) * maxf(0, 1-t/0.55)
		var pulse := 0.65 + 0.35*sin(TAU*24*t)
		var wave := sin(TAU*(115*t+65*t*t)) + 0.45*sin(TAU*390*t) + noise.randf_range(-0.45, 0.45)
		bytes.encode_s16(i*2, int(wave*envelope*pulse*4200))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	return stream

func make_rumble() -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate*0.85)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var noise := RandomNumberGenerator.new()
	noise.seed = 219
	var filtered := 0.0
	for i in range(count):
		var t := float(i)/rate
		filtered = lerpf(filtered, noise.randf_range(-1, 1), 0.12)
		var wave := filtered*2 + sin(TAU*(68*t-18*t*t))*0.6
		var envelope := minf(1, t*100)*pow(maxf(0, 1-t/0.85), 2)
		bytes.encode_s16(i*2, int(wave*envelope*6500))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	return stream

func configure(settings: Dictionary) -> void:
	Engine.max_fps = 30 if int(settings["quality"]) == 0 else 60
	music.volume_db = linear_to_db(maxf(0.0001, float(settings["music"]) * 0.45))
	effects.volume_db = linear_to_db(maxf(0.0001, float(settings["effects"])))

func play_effect(which: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if tones.has(which):
		effects.stream = tones[which]
		effects.play()

func _exit_tree() -> void:
	music.stop()
	effects.stop()
