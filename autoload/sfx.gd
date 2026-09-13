extends Node

## Original synthesized tones — no third-party samples.

var _voices: Array[AudioStreamPlayer] = []
var _voice_i: int = 0
var _streams: Dictionary = {}
var _music: AudioStreamPlayer
var _drone: AudioStreamPlayer
var _hum: AudioStreamPlayer
var _shift_layer: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_library()
	for _i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_voices.append(p)
	_music = AudioStreamPlayer.new()
	_music.stream = _streams.get(&"music_clean")
	_music.volume_db = -16.0
	_music.autoplay = false
	add_child(_music)
	_drone = AudioStreamPlayer.new()
	_drone.stream = _streams.get(&"drone")
	_drone.volume_db = -18.0
	add_child(_drone)
	_hum = AudioStreamPlayer.new()
	_hum.stream = _streams.get(&"fluorescent")
	_hum.volume_db = -20.0
	add_child(_hum)


func start_level_beds() -> void:
	_shift_layer = 0
	_music.stream = _streams.get(&"music_clean")
	_music.volume_db = -16.0
	if not _music.playing:
		_music.play()
	if not _drone.playing:
		_drone.play()
	if not _hum.playing:
		_hum.play()


func stop_beds() -> void:
	_music.stop()
	_drone.stop()
	_hum.stop()


func on_shift(step: int) -> void:
	_shift_layer = maxi(_shift_layer, step)
	if step >= 1:
		_music.stream = _streams.get(&"music_dirty")
		_music.volume_db = -11.0
		if not _music.playing:
			_music.play()
		_drone.volume_db = -13.0
		_hum.volume_db = -24.0
	if step >= 2:
		_music.volume_db = -8.0
		_drone.volume_db = -10.0


func play(kind: StringName) -> void:
	var stream: AudioStream = _streams.get(kind)
	if stream == null:
		return
	var p := _voices[_voice_i]
	_voice_i = (_voice_i + 1) % _voices.size()
	p.stream = stream
	p.volume_db = float(_gain(kind))
	p.pitch_scale = randf_range(0.96, 1.05)
	p.play()


func _gain(kind: StringName) -> float:
	match kind:
		&"shotgun_fire":
			return -6.0
		&"pistol_fire":
			return -10.0
		&"nailer_fire":
			return -14.0
		&"dry_fire":
			return -16.0
		&"barrel":
			return -5.0
		&"player_death":
			return -4.0
		&"door":
			return -12.0
		_:
			return -8.0


func _build_library() -> void:
	_streams[&"pistol_fire"] = _file_or_make(&"pistol_fire", _burst(1800.0, 0.09, 0.42, true, 0.35))
	_streams[&"shotgun_fire"] = _file_or_make(&"shotgun_fire", _boom())
	_streams[&"nailer_fire"] = _file_or_make(&"nailer_fire", _burst(2400.0, 0.05, 0.28, true, 0.15))
	_streams[&"dry_fire"] = _file_or_make(&"dry_fire", _click())
	_streams[&"player_hurt"] = _file_or_make(&"player_hurt", _thud(140.0, 0.18, 0.5))
	_streams[&"player_death"] = _file_or_make(&"player_death", _fall())
	_streams[&"stain"] = _file_or_make(&"stain", _rasp())
	_streams[&"hum"] = _file_or_make(&"hum", _buzz_hit())
	_streams[&"locker"] = _file_or_make(&"locker", _thud(70.0, 0.28, 0.62))
	_streams[&"barrel"] = _file_or_make(&"barrel", _explode())
	_streams[&"door"] = _file_or_make(&"door", _scrape())
	_streams[&"pickup"] = _file_or_make(&"pickup", _blip())
	_streams[&"fluorescent"] = _file_or_make(&"fluorescent", _loop_hum(118.0, 0.07), true)
	_streams[&"drone"] = _file_or_make(&"drone", _loop_drone(false), true)
	_streams[&"music_clean"] = _file_or_make(&"music_clean", _loop_music(false), true)
	_streams[&"music_dirty"] = _file_or_make(&"music_dirty", _loop_music(true), true)


func _file_or_make(kind: StringName, fallback: AudioStream, loop: bool = false) -> AudioStream:
	var path := "res://audio/%s.wav" % String(kind)
	if ResourceLoader.exists(path):
		var loaded: Resource = ResourceLoader.load(path)
		if loaded is AudioStreamWAV:
			var wav := loaded as AudioStreamWAV
			if loop:
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = int(wav.data.size() / 2.0)
			return wav
		if loaded is AudioStream:
			return loaded
	return fallback


func _pcm(samples: PackedFloat32Array, rate: int = 22050, loop: bool = false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream


func _burst(freq: float, dur: float, vol: float, noisy: bool, noise_amt: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(dur * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := exp(-t * 28.0)
		var s := sin(TAU * freq * t) * (1.0 - noise_amt)
		if noisy:
			s += (randf() * 2.0 - 1.0) * noise_amt
		samples[i] = s * env * vol
	return _pcm(samples, rate)


func _boom() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.32 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := exp(-t * 10.0)
		var s := sin(TAU * (90.0 + t * 40.0) * t) * 0.55
		s += sin(TAU * 48.0 * t) * 0.35
		s += (randf() * 2.0 - 1.0) * 0.45 * exp(-t * 16.0)
		samples[i] = clampf(s * env * 0.85, -1.0, 1.0)
	return _pcm(samples, rate)


func _click() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.04 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		samples[i] = (randf() * 2.0 - 1.0) * exp(-t * 80.0) * 0.35
	return _pcm(samples, rate)


func _thud(freq: float, dur: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(dur * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := exp(-t * 14.0)
		samples[i] = sin(TAU * freq * t) * env * vol + (randf() * 2.0 - 1.0) * 0.08 * env
	return _pcm(samples, rate)


func _fall() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.7 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var f := 220.0 - t * 180.0
		samples[i] = sin(TAU * f * t) * exp(-t * 3.2) * 0.55
	return _pcm(samples, rate)


func _rasp() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.22 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := sin(PI * t / 0.22) * 0.4
		samples[i] = (randf() * 2.0 - 1.0) * env + sin(TAU * 90.0 * t) * env * 0.3
	return _pcm(samples, rate)


func _buzz_hit() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.2 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := exp(-t * 8.0)
		samples[i] = sin(TAU * 340.0 * t) * env * 0.25 + sin(TAU * 346.0 * t) * env * 0.2
	return _pcm(samples, rate)


func _explode() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.45 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := exp(-t * 7.0)
		samples[i] = clampf(((randf() * 2.0 - 1.0) * 0.7 + sin(TAU * 55.0 * t) * 0.4) * env, -1.0, 1.0)
	return _pcm(samples, rate)


func _scrape() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.35 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var env := sin(PI * t / 0.35)
		samples[i] = (randf() * 2.0 - 1.0) * 0.22 * env + sin(TAU * 180.0 * t) * 0.08 * env
	return _pcm(samples, rate)


func _blip() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.14 * rate)
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var f := 520.0 if t < 0.07 else 780.0
		samples[i] = sin(TAU * f * t) * exp(-t * 10.0) * 0.32
	return _pcm(samples, rate)


func _loop_hum(freq: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var n := rate * 2
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var s := sin(TAU * freq * t) * 0.55 + sin(TAU * freq * 2.0 * t) * 0.18
		s += (randf() * 2.0 - 1.0) * 0.04
		samples[i] = s * vol
	return _pcm(samples, rate, true)


func _loop_drone(dirty: bool) -> AudioStreamWAV:
	var rate := 22050
	var n := rate * 4
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var s := sin(TAU * 55.0 * t) * 0.45 + sin(TAU * 82.5 * t) * 0.22
		if dirty:
			s += sin(TAU * 57.2 * t) * 0.2 + (randf() * 2.0 - 1.0) * 0.05
		samples[i] = s * (0.16 if dirty else 0.12)
	return _pcm(samples, rate, true)


func _loop_music(dirty: bool) -> AudioStreamWAV:
	var rate := 22050
	var n := rate * 6
	var samples := PackedFloat32Array()
	samples.resize(n)
	for i in n:
		var t := float(i) / rate
		var a := sin(TAU * 110.0 * t)
		var b := sin(TAU * 164.8 * t)
		var c := sin(TAU * (165.6 if dirty else 220.0) * t)
		var s := a * 0.28 + b * 0.16 + c * 0.1
		if dirty:
			s += sin(TAU * 103.0 * t) * 0.12
			s *= 1.25
		var env := 0.7 + 0.3 * sin(TAU * 0.25 * t)
		samples[i] = s * env * 0.18
	return _pcm(samples, rate, true)
