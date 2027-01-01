extends "res://addons/secrets_manager/secret_unlocker.gd"

func _end_world_functions() -> void:
	if CustomGlobals.is_boss_rematch: return
	unlock_secret(0)
	unlock_if(["warped"], 2)
	unlock_if(["gameover"], 3)
	if Thunder.autosplitter.can_split_on("world_complete"):
		Thunder.autosplitter.split("Last World Completed")
	if ProfileManager.current_profile.has_completed_world("10"): return
	ProfileManager.current_profile.complete_world("10")
	ProfileManager.current_profile.data.star_world = true
	ProfileManager.save_current_profile()
