@tool
extends RefCounted

const MODES := ["Forward", "Ping-pong", "Backward"]
const STORAGE := ["8-bit PCM", "16-bit PCM", "IMA ADPCM", "QOA"]


static func describe(path: String) -> String:
	var source := read_markers(path)
	var result := "%s\n\nSource WAV: %s" % [path.get_file(), source]
	var stream := ResourceLoader.load(path, "AudioStreamWAV", ResourceLoader.CACHE_MODE_IGNORE) as AudioStreamWAV
	if stream == null:
		return result + "\n\nGodot import: unavailable. Import the WAV first."
	var imported := "Looping disabled"
	if stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
		imported = _describe_loop(
			stream.loop_mode - 1, stream.loop_begin, stream.loop_end, stream.mix_rate
		)
	return result + "\n\nGodot import: %s (%d Hz, %s)\n\nImported values describe the cached resource. Reimport after changing import options." % [
		imported, stream.mix_rate, STORAGE[stream.format]
	]


static func read_markers(path: String) -> String:
	var wav := FileAccess.open(path, FileAccess.READ)
	if wav == null or wav.get_length() < 12:
		return "Unavailable or truncated"
	var riff := wav.get_buffer(4).get_string_from_ascii()
	var end := 8 + wav.get_32()
	if riff != "RIFF" or wav.get_buffer(4).get_string_from_ascii() != "WAVE":
		return "Unsupported container"
	if end < 12 or end > wav.get_length():
		return "Invalid RIFF size"
	var seen_sampler := false
	var format_chunks := 0
	var sample_rate := 0
	var loop_count := 0
	var mode := 0
	var first := 0
	var last := 0
	while wav.get_position() < end:
		if end - wav.get_position() < 8:
			return "Incomplete chunk header"
		var tag := wav.get_buffer(4).get_string_from_ascii()
		var size := wav.get_32()
		var start := wav.get_position()
		var next := start + size + (size & 1)
		if next > end:
			return "Incomplete WAV chunk"
		if tag == "fmt ":
			format_chunks += 1
			if size >= 16:
				wav.seek(start + 4)
				sample_rate = wav.get_32()
		elif tag == "smpl":
			if seen_sampler:
				return "Multiple sampler chunks. Review the Godot import."
			seen_sampler = true
			if size < 36:
				return "Incomplete sampler header"
			wav.seek(start + 28)
			loop_count = wav.get_32()
			if loop_count > 0:
				if 36 + 24 * loop_count > size:
					return "Incomplete sampler record"
				wav.seek(start + 40)
				mode = wav.get_32()
				first = wav.get_32()
				last = wav.get_32()
				if mode >= MODES.size() or first > last:
					return "Unrecognized direction or inverted sample bounds"
		wav.seek(next)
	if loop_count == 0:
		return "No embedded loop"
	if format_chunks != 1:
		sample_rate = 0
	var result := _describe_loop(mode, first, last, sample_rate)
	if sample_rate > 0:
		result += " (%d Hz)" % sample_rate
	else:
		result += " (source sample rate unavailable)"
	if loop_count > 1:
		result += " (first of %d records)" % loop_count
	return result


static func _describe_loop(mode: int, first: int, last: int, sample_rate: int) -> String:
	var result := "%s, frames %d to %d" % [MODES[mode], first, last]
	if sample_rate > 0:
		result += "\n  %.3f to %.3f ms" % [
			1000.0 * first / sample_rate, 1000.0 * last / sample_rate
		]
	return result
