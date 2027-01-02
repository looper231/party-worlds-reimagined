extends LevelWithEndCutscene

const DEFAULT_GRAB_SOUND = preload("res://engine/objects/players/prefabs/sounds/grab.wav")
const SKID_SFX = preload("res://engine/objects/players/prefabs/sounds/skid.wav")
const WARP_FLUTE_SPRITE = preload("res://stages/extra/d271/obj/cutscene/flute_cutscene.tscn")

@export_category("Cutscene Settings")
@export var end_level_flute: Node2D
@export var warp_flute_sfx: AudioStream
@export var warp_flute_sfx_duration: float = 4.0
@export var warp_whistle_sprite: PackedScene = WARP_FLUTE_SPRITE
@export var wind_effect: Parallax2D
@export var white_cover: Sprite2D
@export var audio_stream_player: AudioStreamPlayer
@export var grab_sfx: AudioStream = DEFAULT_GRAB_SOUND

var flute_position: Vector2
var cutscene_started: bool = false
var wind_start_moving: bool = false
var wind_speed: float = 0.0
@onready var player = Thunder._current_player

func _ready() -> void:
	super()
	if Engine.is_editor_hint(): return
	wind_effect.hide()
	white_cover.hide()
	wind_effect.z_index = 100
	white_cover.z_index = 100
	if is_instance_valid(end_level_flute):
		flute_position = end_level_flute.global_position

func SPECIAL_do_cutscene() -> void:
	await _set_timer(0.5)
	# Mario turns around (facing the altar, check for position to the flute)
	if player.global_position.x > flute_position.x:
		player.left_right = -0.1
	else:
		player.left_right = 0.1
	Audio.play_sound(SKID_SFX, player, false)
	await _set_timer(0.1)
	player.left_right = 0
	
	# Mario takes out flute, play sound here
	await _set_timer(1.0)
	# This plays the grabbing sound
	var _sfx = CharacterManager.get_sound_replace(grab_sfx, DEFAULT_GRAB_SOUND, "grab", true)
	Audio.play_sound(_sfx, player, false)
	# This puts the flute in place
	var flute_sprite = warp_whistle_sprite.instantiate()
	Scenes.current_scene.add_child(flute_sprite)
	flute_sprite.global_position = get_flute_hold_position()
	flute_sprite.reset_physics_interpolation()
	# TODO: Make Mario use the grab animation
	player.is_holding = true
	player.holding_item = flute_sprite
	await _set_timer(1.0)
	Audio.play_sound(warp_flute_sfx, player, false)
	await _set_timer(warp_flute_sfx_duration)
	
	# Wind starts blowing
	await _set_timer(1.0)
	audio_stream_player.play()
	
	wind_effect.modulate.a = 0.0
	wind_effect.show()
	white_cover.modulate.a = 0.0
	white_cover.show()
	wind_effect.autoscroll.x = -500
	var wind_appear_tw = get_tree().create_tween()
	wind_appear_tw.tween_property(wind_effect, "modulate:a", 1.0, 1.5)
	
	# Wind blows harder
	await _set_timer(5.0)
	
	wind_effect.autoscroll.x = -1000
	var wind_appear_tw2 = get_tree().create_tween()
	wind_appear_tw2.set_parallel(true)
	wind_appear_tw2.tween_property(white_cover, "modulate:a", 1.0, 2.8)
	
	await _set_timer(4.0)
	
	# Mario disappears
	flute_sprite.queue_free()
	if is_instance_valid(player):
		player.hide()
	
	await _set_timer(1.0)
	
	# Wind's gone. Stop playing once tweening is done.
	var wind_gone_tw = get_tree().create_tween()
	wind_gone_tw.tween_property(wind_effect, "modulate:a", 0.0, 3.0)
	wind_gone_tw.parallel().tween_property(white_cover, "modulate:a", 0.0, 3.0)
	wind_gone_tw.tween_callback(func() -> void:
		audio_stream_player.stop()
		wind_effect.queue_free()
		white_cover.queue_free()
	)

func _set_timer(wait_time: float = 1.0) -> void:
	await get_tree().create_timer(wait_time, false, false, ignore_time_scale).timeout

func get_flute_hold_position() -> Vector2:
	return player.global_position + player.suit.physics_shaper.shape_pos + Vector2(
		16 * player.direction,
		12 * int(player.is_crouching)
	)
