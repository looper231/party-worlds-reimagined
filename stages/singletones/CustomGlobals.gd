extends Node
## Alt boss checker. If true, W9 should have the other boss.
var w9_alt_boss: bool
## Whether boss rematch mode is currently enabled.
var is_boss_rematch: bool

## Checks whether Hatate Himekaidou should be the boss for 9-3 or not.
func check_for_hatate_boss() -> bool:
	return (CharacterManager.get_character_name() != "Mario" && !w9_alt_boss) || (CharacterManager.get_character_name() == "Mario" && w9_alt_boss)

func save_boss_status_w9(new_status: bool) -> void:
	ProfileManager.current_profile.data.w9_alt_boss = new_status

func load_boss_status_w9() -> void:
	if ProfileManager.current_profile.data.get("w9_alt_boss") == null: return
	w9_alt_boss = ProfileManager.current_profile.data.get("w9_alt_boss")
	print("[W9] Found data for W9 Boss: " + str(w9_alt_boss))

# W9 Boss Hint system
var w9b_death_count: int
var w9b_death_phase: int = -1
var w9b_show_hint: bool = false
const w9b_death_max: int = 7

func w9b_death_reset() -> void:
	w9b_death_count = 0
	w9b_death_phase = -1
	w9b_show_hint = false

func w9b_death_renew(current_phase: int = 0) -> void:
	if w9b_death_phase < current_phase:
		w9b_death_count = 0
		w9b_death_phase = current_phase

func w9b_death_add(current_phase: int = 0) -> void:
	w9b_death_count += 1
	#print("Player died on phase " + str(current_phase) + ". Current count: " + str(w9b_death_count))
	if w9b_death_count >= w9b_death_max:
		w9b_death_phase = current_phase
		w9b_show_hint = true
	#else: print(str(w9b_death_max - w9b_death_count) + " more until hint will be shown.")

func w9b_get_hint_visibility() -> bool:
	return w9b_show_hint and w9b_death_count >= w9b_death_max

func w9b_get_skip_visibility() -> bool:
	return w9b_show_hint and w9b_death_count >= floori(w9b_death_max * 1.6)

var unlock_fancy_credits: bool = false

func load_unlockables_status() -> void:
	for key in ProfileManager.profiles:
		if key == "debug": return
		var chosen_profile = ProfileManager.profiles[key]
		# Checks if the save file given is an old file.
		if chosen_profile.data.has(&"unlock_fancy_credits"):
			if chosen_profile.data.unlock_fancy_credits and check_if_old_save_complete(chosen_profile):
				unlock_fancy_credits = true
			else:
				chosen_profile.data.erase("unlock_fancy_credits")
				ProfileManager.save_profile_data(chosen_profile.name, chosen_profile.data)
	return

func convert_all_saves() -> void:
	for key in ProfileManager.profiles:
		if key == "debug": return
		var chosen_profile = ProfileManager.profiles[key]
		if chosen_profile.data.has(&"unlock_fancy_credits"):
			if check_if_old_save_complete(chosen_profile):
				chosen_profile.complete_world("10")
				chosen_profile.data.star_numbers = "10-4"
				chosen_profile.data.star_world = true
			chosen_profile.data.erase("unlock_fancy_credits")
			ProfileManager.save_profile_data(chosen_profile.name, chosen_profile.data)
	return

func check_if_old_save_complete(save_profile) -> bool:
	var level_max: int
	var world_str: String
	var level_file_str: String
	for world_num in range(1, 11):
		if save_profile.get_next_level_name() != "10-4":
			return false
		if save_profile.get_world_numbers() != "10-4":
			return false
		if world_num <= 9 and not save_profile.has_completed_world(str(world_num)):
			return false
		if world_num >= 10 and save_profile.has_completed_world(str(world_num)):
			return false
		
		if world_num in [2, 7, 8, 9]:
			level_max = 3
		elif world_num in [4, 6]:
			level_max = 5
		elif world_num == 5:
			if not save_profile.has_completed("res://stages/world_5/levelpartyworld5.tscn"):
				return false
			continue
		else:
			level_max = 4
		
		if world_num >= 10: world_str = "world_final"
		else: world_str = "world_" + str(world_num)
		
		for level_num in range(1, level_max + 1):
			level_file_str = "res://stages/{worldname}/{worldnum}-{levelnum}".format(
				[
					["worldname", world_str], ["worldnum", world_num], ["levelnum", level_num]
				]
			)
			if world_num >= 10 and level_num >= 4:
				level_file_str += "_boss"
			level_file_str += ".tscn"
			
			if not save_profile.has_completed(level_file_str):
				return false
	return true

var boss_should_give_pity: bool = true

## Checks if Weird Route is on. Returns true if yes.
func is_easy_mode_enabled() -> bool:
	return ProfileManager.current_profile.data.get("game_journalist", false)

# NEEDLE LEVEL
var died_in_needle: bool = false

func player_died_in_needle() -> void:
	died_in_needle = true

func reset_needle_death() -> void:
	died_in_needle = false
