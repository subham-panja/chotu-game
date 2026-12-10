class_name DrainFlushController
extends Node3D
## Stage 01 7.0-second storm-water flush cycle (Beat 1.3 RatDrainArchway X=68.0).
## Phase A (0-4s): Swarm blocks track. Phase B (4-5s): Rumble telegraph. Phase C (5-7s): Surge washes rats up.

@export var rat_swarm_path: NodePath
@export var cycle_block_sec: float = 4.0
@export var cycle_telegraph_sec: float = 1.0
@export var cycle_flush_sec: float = 2.0

var _elapsed: float = 0.0
var _last_phase: int = -1
var _flush_sheet: MeshInstance3D

func _ready() -> void:
	_flush_sheet = get_node_or_null("FlushWaterSheet")

func _physics_process(delta: float) -> void:
	var total := cycle_block_sec + cycle_telegraph_sec + cycle_flush_sec
	_elapsed = fmod(_elapsed + delta, total)
	var phase := 0
	if _elapsed >= cycle_block_sec + cycle_telegraph_sec:
		phase = 2 # Flush active
	elif _elapsed >= cycle_block_sec:
		phase = 1 # Telegraph trickle

	if phase != _last_phase:
		_last_phase = phase
		var swarm := get_node_or_null(rat_swarm_path)
		if phase == 2:
			if _flush_sheet:
				_flush_sheet.visible = true
			if swarm and swarm.has_method("set_flushed"):
				swarm.set_flushed(true)
			GullyAudioManager.play_sfx("sfx_rat_swarm_scatter_oneshot", global_position, true, 16.0)
		else:
			if _flush_sheet:
				_flush_sheet.visible = false
			if swarm and swarm.has_method("set_flushed"):
				swarm.set_flushed(false)
