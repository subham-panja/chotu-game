class_name ParallaxMicroAnimator
extends Node3D
## Lightweight Demo-Style Monsoon Micro-Animator for 5-Layer 3D Parallax Props.
## Gently sways hanging cables, lanterns, laundry lines, tarps, and courtyard peepal trees,
## drifts atmospheric storm clouds past the moon, and softly flickers distant amber Haveli windows
## so the 3D Old Delhi world feels genuinely alive even when Chotu stands completely still.

var _sway_items: Array[Dictionary] = []
var _drift_items: Array[Dictionary] = []
var _flicker_mats: Array[Dictionary] = []
var _time: float = 0.0

func register_sway(
	node: Node3D,
	amp_rad: float = 0.045,
	freq: float = 1.15,
	phase: float = 0.0,
	axis: Vector3 = Vector3(0.0, 0.0, 1.0)
) -> void:
	if node == null:
		return
	_sway_items.append({
		"node": node,
		"base_rot": node.rotation,
		"axis": axis,
		"amp": amp_rad,
		"freq": freq,
		"phase": phase,
	})

func register_cloud_drift(
	node: Node3D,
	speed_x: float = 0.45,
	min_x: float = -45.0,
	max_x: float = 120.0
) -> void:
	if node == null:
		return
	var lo: float = minf(min_x, max_x)
	var hi: float = maxf(min_x, max_x)
	if is_equal_approx(lo, hi):
		hi = lo + 90.0
	_drift_items.append({
		"node": node,
		"speed_x": speed_x,
		"min_x": lo,
		"max_x": hi,
	})

func register_window_flicker(
	mat: StandardMaterial3D,
	base_energy: float = 2.6,
	amp_energy: float = 0.35,
	freq: float = 2.2,
	phase: float = 0.0
) -> void:
	if mat == null:
		return
	_flicker_mats.append({
		"mat": mat,
		"base": base_energy,
		"amp": amp_energy,
		"freq": freq,
		"phase": phase,
	})

func _process(delta: float) -> void:
	_time += delta
	# Gusting monsoon wind envelope (gentle rhythmic swells rather than mechanical sine!)
	var gust := 0.72 + 0.28 * sin(_time * 0.42) + 0.14 * sin(_time * 1.17)

	for item in _sway_items:
		var n: Node3D = item["node"] as Node3D
		if n == null or not is_instance_valid(n):
			continue
		var freq: float = float(item["freq"])
		var phase: float = float(item["phase"])
		var amp: float = float(item["amp"])
		var w := sin(_time * freq + phase) * 0.72 + sin(_time * freq * 2.13 + phase * 1.7) * 0.28
		var base_rot: Vector3 = item["base_rot"] as Vector3
		var axis: Vector3 = item["axis"] as Vector3
		n.rotation = base_rot + axis * (w * amp * gust)

	for c in _drift_items:
		var cn: Node3D = c["node"] as Node3D
		if cn == null or not is_instance_valid(cn):
			continue
		cn.position.x += float(c["speed_x"]) * delta
		var lo: float = float(c["min_x"])
		var hi: float = float(c["max_x"])
		if cn.position.x > hi:
			cn.position.x = lo
		elif cn.position.x < lo:
			cn.position.x = hi

	for f in _flicker_mats:
		var mat: StandardMaterial3D = f["mat"] as StandardMaterial3D
		if mat == null:
			continue
		var ph: float = float(f["phase"])
		var base_e: float = float(f["base"])
		var amp_e: float = float(f["amp"])
		var freq_e: float = float(f["freq"])
		var wave := sin(_time * freq_e + ph) * 0.65 + sin(_time * freq_e * 2.37 + ph * 1.9) * 0.35
		mat.emission_energy_multiplier = maxf(0.15, base_e + amp_e * wave)
