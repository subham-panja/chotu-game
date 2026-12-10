class_name CrawlspaceZone
extends Area3D
## Safe stealth crawlspace zone (under auto-rickshaws, shutters, overturned crates, chai benches).
## Drops Visual Exposure E -> 0.0 and engages 1400 Hz LPF on Ambience_Exterior.

@export var entry_sfx_id: String = ""

func _ready() -> void:
	collision_layer = 1 << 4 # Layer 5: TriggerZone
	collision_mask = 1 << 1 # Layer 2: Player
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("enter_crawlspace"):
		body.enter_crawlspace()
		if not entry_sfx_id.is_empty():
			GullyAudioManager.play_sfx(entry_sfx_id, global_position, true, 10.0)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("exit_crawlspace"):
		body.exit_crawlspace()
