# Small procedural audio cues. No external assets, no voice lines.
extends RefCounted

const MIX_RATE := 22050


static func make_tone(freq: float, duration: float, volume: float = 0.5) -> AudioStreamWAV:
	var count: int = maxi(1, int(MIX_RATE * duration))
	var data := PackedByteArray()
	for i in range(count):
		var t: float = float(i) / MIX_RATE
		var env: float = 1.0 - float(i) / count
		var sample: int = int(sin(TAU * freq * t) * env * volume * 32767.0)
		data.append(sample & 0xFF)
		data.append((sample >> 8) & 0xFF)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream


static func tick() -> AudioStreamWAV:
	return make_tone(880.0, 0.07, 0.35)


static func bell() -> AudioStreamWAV:
	return make_tone(1320.0, 0.18, 0.45)


static func reject() -> AudioStreamWAV:
	return make_tone(180.0, 0.12, 0.28)
