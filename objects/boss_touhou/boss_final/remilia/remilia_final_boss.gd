extends FinalBoss

@export var bullet_shoot_dimmed_sfx: AudioStream
var platform_deployed_early: bool = false

func _animation_process(delta: float) -> void:
	if !boss_sprite: return
	else: boss_sprite.flip_h = false

func start_move_anim() -> void:
	if direction < 0:
		boss_sprite.play(&"move_left")
	else:
		boss_sprite.play(&"move_right")
	is_moving = true

func end_move_anim() -> void:
	if direction < 0:
		boss_sprite.play(&"stop_left")
	else:
		boss_sprite.play(&"stop_right")
	is_moving = false

func _on_boss_sprite_animation_finished() -> void:
	if boss_sprite.animation == &"stop_left" or boss_sprite.animation == &"stop_right":
		adapt_direction(0.0)
		boss_sprite.play(&"default")
		is_moving = false
	if boss_sprite.animation == &"attack":
		attack_anim_ended = true
	if boss_sprite.animation == &"attack_prep":
		attack_anim_ended = false
		boss_sprite.play(&"attack")

func start_attack_anim() -> void:
	boss_sprite.play(&"attack_prep")

func adapt_direction(vector_x: float, force_direction_to_take: bool = false, direction_to_take: int = 1) -> void:
	if force_direction_to_take:
		direction = direction_to_take
		return
	if vector_x < 0: direction = 1
	else: direction = -1
