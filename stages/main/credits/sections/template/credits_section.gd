extends Node2D
class_name CreditsSection

@export var appear_time_sec: float = 1.0
@export var life_time_sec: float = 7.0
@export var disappear_time_sec: float = 1.0

var appear_tween: Tween
var disappear_started: bool = false

func _ready() -> void:
	hide()
	modulate.a = 0.0

## The main content of the section. This is essentially everything it'll do while on-screen.
func _do_appear_animation() -> void:
	show()
	appear_tween = get_tree().create_tween()
	appear_tween.tween_property(self, "modulate:a", 1.0, appear_time_sec)
	await get_tree().create_timer(appear_time_sec + life_time_sec, false, false).timeout
	_do_disappear_animation()

func _do_disappear_animation() -> void:
	if disappear_started: return
	disappear_started = true
	
	if is_instance_valid(appear_tween):
		appear_tween.pause()
	
	var tw2 = get_tree().create_tween()
	tw2.tween_property(self, "modulate:a", 0.0, disappear_time_sec)
	tw2.tween_callback(hide)
