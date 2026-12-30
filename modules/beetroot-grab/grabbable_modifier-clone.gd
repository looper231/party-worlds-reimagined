extends "res://engine/node_modifiers/grabbable_modifier/grabbable_modifier.gd"


func _physics_process(delta: float) -> void:
	if _grabbed && _following_start:
		var _target = get_target_hold_position()
		target_node.global_position = lerp(_from_follow_pos, _target, _follow_progress)
		_follow_progress = min(_follow_progress + 5 * delta, 1)
		if _follow_progress == 1:
			_follow_progress = 0
			_following_start = false
			_following = true

	if _grabbed && _following && is_instance_valid(player):
		target_node.global_position = _resolve_hold_position()
		if _match_z_index:
			var _warp_tweak: bool = CharacterManager.get_suit_tweak("warp_animation", "", player.suit.name)
			target_node.z_index = player.sprite_container.z_index + int(_warp_tweak)

	if _grabbed && _following && !_following_start && grabbing_ungrab_on_attack_release && is_instance_valid(player) && !player.attacking:
		if target_node.has_signal(&"grabbing_got_thrown"):
			target_node.emit_signal(&"grabbing_got_thrown", false)

	if !_grabbed && _wait_until_floor && target_node.is_on_floor():
		_wait_until_floor = false

func _top_grabbed(by_player: bool = true) -> void:
	if !target_node.collision: return
	super(by_player)

func _side_grabbed(by_player: bool = true) -> void:
	if !target_node.collision: return
	super(by_player)
