extends RefCounted

const RATE := 22050


static func clink() -> AudioStreamWAV:
	var samples := PackedByteArray()
	var count := roundi(RATE * 0.13)
	samples.resize(count * 2)
	for i in range(count):
		var time := float(i) / RATE
		var attack := minf(time / 0.0016, 1.0)
		var fade := exp(-time * 57.0) * (1.0 - smoothstep(0.095, 0.13, time))
		var metal := sin(TAU * 2180.0 * time) + 0.38 * sin(TAU * 3147.0 * time)
		metal += 0.2 * sin(TAU * 4870.0 * time) * exp(-time * 85.0)
		samples.encode_s16(i * 2, roundi(metal * attack * fade * 9500.0))
	return _wav(samples)


static func curse() -> AudioStreamWAV:
	var samples := PackedByteArray()
	var count := roundi(RATE * 1.25)
	samples.resize(count * 2)
	var noise := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 2957
	for i in range(count):
		var time := float(i) / RATE
		var envelope := smoothstep(0.0, 0.08, time) * pow(1.0 - time / 1.25, 2.0)
		noise = lerpf(noise, rng.randf_range(-1.0, 1.0), 0.018)
		var rumble := 0.65 * sin(TAU * (58.0 * time - 6.0 * time * time)) + noise * 0.65
		var ring := 0.23 * sin(TAU * (414.0 * time - 21.0 * time * time))
		ring += 0.13 * sin(TAU * (610.0 * time - 30.0 * time * time))
		ring += 0.10 * sin(TAU * 861.0 * time)
		samples.encode_s16(i * 2, roundi((rumble + ring) * envelope * 10500.0))
	return _wav(samples)


static func _wav(samples: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.data = samples
	return stream
