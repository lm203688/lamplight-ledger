extends SceneTree
## Drives the real Main scene through menus, overlays, six chapters and both
## ending paths using the same input handlers as touch controls.

const Data = preload("res://scripts/data.gd")
const LedgerState = preload("res://scripts/ledger_state.gd")

var checks := 0
var failures := 0
var main: Node


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	OS.set_environment("LAMPLIGHT_TEST", "1")
	_run.call_deferred()


func _run() -> void:
	var path := "user://lamplight_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_test_title_and_overlays()
	_test_new_game_flow()
	_test_full_campaign_publish()
	_test_read_again_and_seal_path()
	_test_menu_and_settings_in_game()
	print("PLAYTHROUGH ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	main.queue_free()
	await process_frame
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(0 if failures == 0 else 1)


func _test_title_and_overlays() -> void:
	check(main.screen == "title", "starts on title")
	check(main.overlay_kind == "title", "title overlay open")
	check(main.scene_view.visible == false and main.board_view.visible == false, "gameplay hidden on title")
	check(main._title_cta_text() == "BEGIN THE LEDGER", "fresh CTA")
	main._open_sub("howto", "title")
	check(main.overlay_kind == "howto", "howto opens")
	main._on_sub_back()
	check(main.overlay_kind == "title", "howto returns to title")
	main._open_sub("characters", "title")
	check(main.overlay_kind == "characters", "characters opens")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters returns to title")
	main._open_sub("settings", "title")
	check(main.overlay_kind == "settings", "settings opens")
	check(main.meta.get_setting("reduce_motion") == false, "motion default off")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "reduce motion toggled")
	check(main.overlay_kind == "settings", "settings stays open after toggle")
	check(main.backdrop.reduce_motion == true, "backdrop applied setting")
	main._on_toggle_setting("large_text")
	check(main.meta.get_setting("large_text") == true, "large text toggled")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == false, "sound toggled off")
	main._on_toggle_setting("reduce_motion")
	main._on_toggle_setting("large_text")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == true, "sound restored")
	main._on_sub_back()
	check(main.overlay_kind == "title", "settings returns to title")


func _test_new_game_flow() -> void:
	main._on_title_primary()
	check(main.screen == "game", "game screen after begin")
	check(main.state.chapter_index == 0 and main.state.order_index == 0, "state fresh")
	check(main.dialogue_active == true, "opening dialogue active")
	check(main.dialogue_lines.size() == 4, "four opening lines")
	check(main.dialogue_index == 0, "first line")
	check(main.scene_view.left_id == "wren" and main.scene_view.right_id == "sable", "opening cast staged")
	check(main.scene_view.active_speaker == "wren", "first speaker highlighted")
	check(main.speaker_label.text == "WREN ALDER", "speaker name label")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked during dialogue")
	check(main.source_buttons["letter"].disabled == true, "sources locked during dialogue")
	# Input blocked while dialogue is active.
	main._on_source_pressed("letter")
	check(main.state.board[0] == null, "source blocked during dialogue")
	main._on_dialogue_pressed()
	check(main.dialogue_index == 1 and main.scene_view.active_speaker == "sable", "second line speaker sable")
	main._on_dialogue_pressed()
	main._on_dialogue_pressed()
	check(main.dialogue_index == 3, "last line index")
	main._on_dialogue_pressed()
	check(main.dialogue_active == false, "dialogue finished")
	check(main.overlay_kind == "", "no overlay after opening dialogue")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board unlocked")
	check(main.source_buttons["letter"].disabled == false, "sources unlocked")
	check(main.deliver_btn.disabled == true, "deliver disabled before order ready")
	check(main.order_title_label.text == "A Note Under the Door", "first order shown")
	# Source UI updates board and info.
	main._on_source_pressed("letter")
	check(main.state.board[0] != null, "letter spawned via UI")
	check(main.last_sfx == "paper", "paper sfx on spawn")
	check(main.state.tap_cell(0) == "selected", "select for hint setup")
	check(main.state.tap_cell(0) == "deselected", "deselect")
	main._on_source_pressed("letter")
	main._on_tile_pressed(0)
	check(main.state.selected == 0, "tile tap selects")
	main._on_tile_pressed(1)
	check(main.state.board[1]["tier"] == 2, "UI tap merge to tier 2")
	check(main.last_sfx == "merge", "merge sfx")
	check(main.state.is_order_ready(), "order ready after merge")
	check(main.deliver_btn.disabled == false, "deliver enabled when ready")
	# Hint highlights on a controllable board.
	main.state.start_chapter(0)
	main._refresh_game_ui()
	main._on_source_pressed("key")
	main._on_source_pressed("key")
	main._on_hint_pressed()
	check(main.board_view.hint_cells == [0, 1], "hint highlights pair")
	main._on_board_drag(0, 1)
	check(main.state.board[1]["tier"] == 2 and main.last_sfx == "merge", "drag merge via UI")
	# Menu pause/resume.
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu opens")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked under menu")
	main._on_resume()
	check(main.overlay_kind == "" and main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "resume restores board")
	# Restart chapter fresh for campaign.
	main.start_new_game()
	check(main.dialogue_active == true, "new game restarts opening dialogue")
	main._skip_dialogue_now()
	check(main.dialogue_active == false, "opening skipped safely")


func _merge_any_below(s: LedgerState, chain: String, target_tier: int) -> bool:
	var best_tier := -1
	var bi := -1
	var bj := -1
	for i in range(s.board.size()):
		var a: Variant = s.board[i]
		if a == null or a["chain"] != chain or int(a["tier"]) >= target_tier:
			continue
		for j in range(i + 1, s.board.size()):
			var b: Variant = s.board[j]
			if b != null and b["chain"] == chain and int(b["tier"]) == int(a["tier"]) and int(a["tier"]) < Data.MAX_TIER:
				if int(a["tier"]) > best_tier:
					best_tier = int(a["tier"])
					bi = i
					bj = j
	if bi < 0:
		return false
	main._on_tile_pressed(bi)
	main._on_tile_pressed(bj)
	check(main.state.board[bj] != null, "main merged tile exists")
	return true


func _drive_current_order() -> void:
	var s: LedgerState = main.state
	var guard := 0
	while not s.is_order_ready() and guard < 2000:
		guard += 1
		for req in s.current_order()["reqs"]:
			var chain := str(req["chain"])
			var tier := int(req["tier"])
			var need := int(req["count"])
			if s.count_on_board(chain, tier) >= need:
				continue
			var before_taps := int(s.source_taps.get(chain, 0))
			main._on_source_pressed(chain)
			if s.source_taps.get(chain, 0) == before_taps:
				# Board was full; merge a pair below the target to make room.
				var freed := false
				for req2 in s.current_order()["reqs"]:
					if _merge_any_below(s, str(req2["chain"]), int(req2["tier"])):
						freed = true
						break
				if not freed:
					check(false, "board full without safe merge")
					return
				continue
			var inner := 0
			while _merge_any_below(s, chain, tier) and inner < 50:
				inner += 1
			break
		if guard >= 1999:
			check(false, "UI crafting did not converge")
			return
	check(s.is_order_ready(), "UI order ready")


func _test_full_campaign_publish() -> void:
	var s: LedgerState = main.state
	for ci in range(6):
		check(s.chapter_index == ci, "campaign chapter %d" % ci)
		for oi in range(4):
			_drive_current_order()
			check(main.deliver_btn.disabled == false, "deliver button enabled %d-%d" % [ci, oi])
			main._on_deliver_pressed()
			check(main.last_sfx == "stamp", "stamp sfx %d-%d" % [ci, oi])
			if main.dialogue_active:
				check(main.overlay_kind == "", "overlay waits for after dialogue %d-%d" % [ci, oi])
				while main.dialogue_active:
					main._on_dialogue_pressed()
			if oi < 3:
				check(main.overlay_kind == "", "no overlay mid-chapter %d-%d" % [ci, oi])
				check(main.dialogue_active == false, "board resumes mid-chapter %d-%d" % [ci, oi])
		check(s.chapter_complete, "chapter complete %d" % ci)
		if ci < 5:
			check(main.overlay_kind == "chapter_complete", "chapter complete overlay %d" % ci)
			main._on_chapter_complete_continue()
			check(main.state.chapter_index == ci + 1, "turned to chapter %d" % (ci + 2))
			check(main.dialogue_active == true, "next chapter opens with dialogue")
			check(main.overlay_kind == "", "overlay cleared for next chapter")
			main._skip_dialogue_now()
			check(main.dialogue_active == false, "next chapter dialogue done")
		else:
			check(main.overlay_kind == "ending_choice", "final choice opens after last chapter")
	check(main.overlay_kind == "ending_choice", "final choice remains")
	check(s.ending == "", "ending not set before choice")
	check(s.total_delivered == 24, "24 orders delivered through UI")
	check(s.insight > 600, "insight earned through UI")
	main._on_ending_chosen("publish")
	check(s.ending == "publish" and s.is_finished(), "publish ending recorded")
	check(main.overlay_kind == "ending", "ending overlay open")
	check(main.meta.has_ending("publish"), "meta records publish")
	check(main.last_sfx == "chime", "publish chime")
	main._on_return_to_title()
	check(main.screen == "title" and main.overlay_kind == "title", "back to title after ending")
	check(main._title_cta_text() == "READ AGAIN", "title offers read again")


func _test_read_again_and_seal_path() -> void:
	main._on_title_primary()
	check(main.screen == "game" and main.state.chapter_index == 0, "read again resets progress")
	check(main.state.ending == "" and main.state.total_delivered == 0, "state reset on replay")
	check(main.dialogue_active == true, "replay starts with opening dialogue")
	main._skip_dialogue_now()
	# Jump to final chapter and finish through the UI to reach the other ending.
	main.debug_start_chapter(5, true)
	check(main.state.chapter_index == 5, "debug jump to chapter 6")
	for oi in range(4):
		_drive_current_order()
		main._on_deliver_pressed()
		while main.dialogue_active:
			main._on_dialogue_pressed()
	check(main.overlay_kind == "ending_choice", "second run final choice")
	main._on_ending_chosen("seal")
	check(main.state.ending == "seal", "seal ending recorded")
	check(main.last_sfx == "seal", "seal sfx")
	check(main.meta.has_ending("seal") and main.meta.has_ending("publish"), "both endings recorded")
	check(main.meta.endings_seen.size() == 2, "two endings seen")


func _test_menu_and_settings_in_game() -> void:
	main._on_return_to_title()
	main._on_title_primary()
	main._skip_dialogue_now()
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu open in game")
	main._open_sub("characters", "menu")
	check(main.overlay_kind == "characters", "characters from menu")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "characters returns to menu")
	main._open_sub("howto", "menu")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "howto returns to menu")
	main._open_sub("settings", "menu")
	main._on_toggle_setting("high_contrast")
	check(main.meta.get_setting("high_contrast") == true and main.board_view.high_contrast == true, "high contrast applied in game")
	check(main.overlay_kind == "settings", "settings stays open in game")
	main._on_toggle_setting("high_contrast")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "settings returns to menu")
	main._on_resume()
	check(main.overlay_kind == "" and main.screen == "game", "resume to game")
	main._on_menu_pressed()
	main._on_return_to_title()
	check(main.screen == "title" and main.overlay_kind == "title", "return to title from menu")