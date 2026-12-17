extends SceneTree
func _initialize() -> void:
	var rate: int = 22050
	var count: int = rate * 9
	var fade: int = 1102
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 991682
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(count + fade)
	var low: float = 0.0
	var deep: float = 0.0
	for i: int in samples.size():
		var time: float = float(i) / rate
		var swell: float = pow(0.5 - 0.5 * cos(TAU * time / 4.5), 1.3)
		var white: float = rng.randf_range(-1.0, 1.0)
		low += (white - low) * 0.16
		deep += (low - deep) * 0.035
		samples[i] = (low * (0.18 + 0.40 * swell) + deep * 0.65 + (white - low) * 0.035 * swell) * 0.85
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var peak: float = 0.0
	var energy: float = 0.0
	for i: int in count:
		var sample: float = samples[i]
		if i < fade:
			sample = lerpf(samples[count + i], sample, float(i) / fade)
		peak = maxf(peak, absf(sample))
		energy += sample * sample
		bytes.encode_s16(i * 2, clampi(roundi(sample * 32767.0), -32767, 32767))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = bytes
	assert(wav.save_to_wav("res://assets/audio/ambience/desir_pantai.wav") == OK)
	print_rich("Desir 9detik: peak=%.4f RMS=%.4f sambungan=%.5f" % [peak, sqrt(energy / count), absf(float(bytes.decode_s16(0) - bytes.decode_s16((count - 1) * 2))) / 32767.0])
	quit()
