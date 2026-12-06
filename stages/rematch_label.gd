extends Label

func _ready() -> void:
	if !CustomGlobals.is_boss_rematch: queue_free()
