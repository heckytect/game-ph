extends Node
## All audio is synthesised at start-up, so there are no sound files.
const RATE := 11025
var clips := {}
var music := AudioStreamPlayer.new()

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	clips = {
		jump = _wav([[300, 620, 0.13]]), throw = _wav([[700, 350, 0.1]]),
		coin = _wav([[988, 988, 0.05], [1319, 1319, 0.12]]), hit = _wav([[240, 70, 0.16]]),
		hurt = _wav([[420, 110, 0.3]]), heal = _wav([[523, 523, 0.07], [659, 659, 0.07], [784, 784, 0.14]]),
		check = _wav([[784, 784, 0.09], [1047, 1047, 0.2]]),
		win = _wav([[523, 523, 0.1], [659, 659, 0.1], [784, 784, 0.1], [1047, 1047, 0.35]]),
	}
	var tune := [0,2,4,2, 7,4,2,0, 9,7,4,7, 4,2,0,-1, 0,2,4,7, 9,12,9,7, 4,7,4,2, 0,-1,0,-1]
	var notes := []
	for i in tune.size():
		var f := 0.0 if tune[i] < 0 else 392.0 * pow(2.0, tune[i] / 12.0)
		notes.append([f, f, 0.21, 98.0 * (1.5 if (i / 4) % 2 else 1.0)])
	var stream := _wav(notes)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = stream.data.size() / 2
	music.stream = stream
	music.volume_db = -14
	add_child(music)
	music.play()

func play(id: String) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = clips[id]
	p.volume_db = -8
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

## notes: [start_hz, end_hz, seconds, optional bass_hz]
func _wav(notes: Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n: Array in notes:
		var count := int(n[2] * RATE)
		var start := data.size()
		data.resize(start + count * 2)
		var phase := 0.0
		for i in count:
			var k := float(i) / count
			phase += lerpf(n[0], n[1], k) / RATE
			var v := (pingpong(phase * 2.0, 1.0) * 2.0 - 1.0) * (1.0 - k) if n[0] > 0 else 0.0
			if n.size() > 3:
				v = v * 0.7 + sin(TAU * n[3] * i / RATE) * 0.3 * minf(1.0, (1.0 - k) * 8.0) * minf(1.0, k * 20.0)
			data.encode_s16(start + i * 2, int(v * 20000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
