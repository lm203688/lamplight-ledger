extends SceneTree
## Deterministic screenshot lane for README, store pages and visual QA.
## Run: xvfb-run -a godot --path . --rendering-driver opengl3 -s res://scripts/capture_shots.gd -- --capture

const Data = preload("res://scripts/data.gd")
const LedgerState = preload("res://scripts/ledger_state.gd")

var main: Node
var out_dir := ""
var anim := 0.0


func _initialize() -> void:
	OS.set_environment("LAMPLIGHT_CAPTURE", "1")
	out_dir = OS.get_environment("LAMPLIGHT_SHOT_DIR")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_capture.call_deferred()


func _freeze_views() -> void:
	main.backdrop.set_process(false)
	main.scene_view.set_process(false)
	main.board_view.set_process(false)


func _tick_views() -> void:
	anim += 0.7
	if main.backdrop != null:
		main.backdrop.anim_time = anim * 0.6
		main.backdrop.queue_redraw()
	if main.scene_view != null:
		main.scene_view.anim_time = anim
		main.scene_view.queue_redraw()
	if main.board_view != null:
		main.board_view.anim_time = anim
		main.board_view.queue_redraw()


func _snap(file_name: String) -> void:
	_tick_views()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	var path := out_dir.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", path, " ", img.get_size(), " err=", err)


func _put(index: int, chain: String, tier: int) -> void:
	main.state.board[index] = LedgerState.make_item(chain, tier)


func _prepare_chapter(ci: int, skip_dialogue: bool = true) -> void:
	main.debug_start_chapter(ci, skip_dialogue)


func _capture() -> void:
	if FileAccess.file_exists("user://lamplight_capture_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://lamplight_capture_save.json"))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.25).timeout
	_freeze_views()
	main.backdrop.anim_time = 2.0
	main.scene_view.anim_time = 2.0
	main.board_view.anim_time = 2.0
	await _snap("01-title.png")

	# 02: opening dialogue — Wren
	main.start_new_game()
	await _snap("02-ch1-wren-dialogue.png")

	# 03: opening dialogue — Sable speaking
	main._on_dialogue_pressed()
	await _snap("03-ch1-sable-dialogue.png")

	# 04: chapter 1 board, early pieces and a selection
	main._skip_dialogue_now()
	main.state.start_chapter(0)
	_put(7, "letter", 1); _put(8, "letter", 1); _put(9, "letter", 2)
	_put(12, "key", 1); _put(13, "key", 1); _put(14, "key", 1)
	_put(17, "light", 1); _put(18, "light", 2); _put(19, "light", 1)
	_put(22, "letter", 3)
	main.state.selected = 7
	main.state.source_taps = {"letter": 2, "key": 3, "light": 1}
	main._set_info("Selected Paper Scrap. Tap a matching piece to merge.")
	main._refresh_game_ui()
	await _snap("04-ch1-board-early.png")

	# 05: chapter 1 order ready to deliver
	main.state.start_chapter(0)
	main.state.source_taps = {"letter": 1, "key": 0, "light": 0}
	_put(6, "key", 1); _put(7, "key", 1); _put(8, "light", 1)
	_put(12, "letter", 1); _put(13, "letter", 1); _put(14, "letter", 2)
	_put(16, "letter", 2); _put(17, "key", 2); _put(18, "light", 2)
	main._set_info("Folded Note is ready — press DELIVER.")
	main._refresh_game_ui()
	await _snap("05-ch1-order-ready.png")

	# 06: after-delivery dialogue
	main._on_deliver_pressed()
	await _snap("06-ch1-after-delivery.png")
	main._skip_dialogue_now()

	# 07: chapter 2 mid-progress board
	_prepare_chapter(1)
	_put(1, "letter", 3); _put(2, "letter", 3); _put(3, "key", 2); _put(4, "key", 2)
	_put(6, "light", 3); _put(7, "light", 2); _put(8, "light", 2); _put(9, "key", 3)
	_put(11, "letter", 2); _put(12, "letter", 2); _put(13, "letter", 1); _put(14, "key", 1)
	_put(16, "light", 1); _put(17, "light", 1); _put(18, "key", 1); _put(19, "letter", 4)
	main.state.source_taps = {"letter": 5, "key": 4, "light": 2}
	main._set_info("Tap two matching pieces to merge them into the next tier.")
	main._refresh_game_ui()
	await _snap("07-ch2-board-mid.png")

	# 08: chapter 2 order 4 needs two sealed letters, both ready
	main.state.order_index = 3
	main.state.board.fill(null)
	_put(0, "letter", 3); _put(4, "letter", 3); _put(8, "key", 3)
	_put(12, "light", 3); _put(16, "key", 4); _put(20, "letter", 2)
	main._set_info("Two Sealed Letters are ready — press DELIVER.")
	main._refresh_game_ui()
	await _snap("08-ch2-two-letters.png")

	# 09: chapter 3 opint — Sable on the shore
	_prepare_chapter(2, false)
	await _snap("09-ch3-sable-shore.png")
	main._on_dialogue_pressed()
	main._on_dialogue_pressed()
	await _snap("10-ch3-wren-shore.png")
	main._skip_dialogue_now()

	# 11: chapter 3 board — skeleton key in sight
	main.state.order_index = 3
	main.state.board.fill(null)
	_put(1, "key", 3); _put(2, "key", 3); _put(3, "key", 2)
	_put(6, "light", 3); _put(7, "light", 2); _put(8, "letter", 3)
	_put(11, "key", 4); _put(12, "key", 1); _put(13, "key", 1)
	_put(16, "light", 2); _put(17, "light", 2); _put(18, "letter", 2)
	main._set_info("A Skeleton Key opens the sea cave door.")
	main._refresh_game_ui()
	await _snap("11-ch3-skeleton-key.png")

	# 12: chapter 4 opening dialogue in the cave
	_prepare_chapter(3, false)
	await _snap("12-ch4-cave-dialogue.png")
	main._on_dialogue_pressed()
	await _snap("13-ch4-sable-cave.png")
	main._skip_dialogue_now()

	# 14: chapter 4 board with hint glow
	main.state.order_index = 3
	main.state.board.fill(null)
	_put(2, "light", 3); _put(3, "light", 3); _put(4, "light", 4)
	_put(7, "letter", 4); _put(8, "letter", 3); _put(9, "key", 4)
	_put(12, "key", 3); _put(13, "key", 2); _put(14, "key", 2)
	_put(17, "light", 2); _put(18, "light", 2); _put(19, "letter", 2)
	main._on_hint_pressed()
	await _snap("14-ch4-cave-board-hint.png")

	# 15: chapter 5 opening — Silas arrives in the storm
	_prepare_chapter(4, false)
	await _snap("15-ch5-silas-storm.png")
	main._on_dialogue_pressed()
	main._on_dialogue_pressed()
	await _snap("16-ch5-wren-defiant.png")
	main._skip_dialogue_now()

	# 17: chapter 5 board with high-tier pieces
	main.state.order_index = 3
	main.state.board.fill(null)
	_put(0, "letter", 4); _put(1, "key", 4); _put(2, "key", 3); _put(3, "light", 4)
	_put(6, "letter", 3); _put(7, "letter", 2); _put(8, "key", 2); _put(9, "light", 3)
	_put(11, "key", 5); _put(12, "light", 2); _put(13, "letter", 1); _put(14, "letter", 1)
	_put(17, "light", 1); _put(18, "key", 1); _put(19, "letter", 4); _put(20, "key", 4)
	main._set_info("Every page is nearly in place. One signature remains.")
	main._refresh_game_ui()
	await _snap("17-ch5-high-board.png")

	# 18: chapter 6 opening — Toby at dawn
	_prepare_chapter(5, false)
	await _snap("18-ch6-toby-dawn.png")
	main._on_dialogue_pressed()
	main._on_dialogue_pressed()
	await _snap("19-ch6-wren-dawn.png")
	main._skip_dialogue_now()

	# 20: chapter 6 finale board
	main.state.order_index = 3
	main.state.board.fill(null)
	for i in range(8):
		_put(i, "letter", 4); _put(i + 8, "key", 4); _put(i + 16, "light", 4)
	main.state.selected = 2
	main._set_info("Dawn on Brackwater — every chain is complete.")
	main._refresh_game_ui()
	await _snap("20-ch6-finale-board.png")

	# 21: chapter complete overlay
	main.state.chapter_index = 0
	main.state.order_index = 3
	main.state.chapter_complete = true
	main.debug_open_overlay("chapter_complete")
	await _snap("21-chapter-complete.png")

	# 22: final ending choice
	main.state.chapter_index = 5
	main.state.order_index = 3
	main.state.chapter_complete = true
	main.state.ending = ""
	main.debug_open_overlay("ending_choice")
	await _snap("22-ending-choice.png")

	# 23: publish ending
	main._on_ending_chosen("publish")
	await _snap("23-ending-publish.png")

	# 24: how to play
	main._open_sub("howto", "title")
	await _snap("24-how-to-play.png")

	# 25: settings
	main._open_sub("settings", "title")
	await _snap("25-settings.png")

	# 26: characters with all met (campaign already met every speaker)
	main._open_sub("characters", "title")
	await _snap("26-characters.png")

	# 27: title with continue CTA
	main._clear_overlay()
	main.overlay_kind = ""
	main.meta.seen_characters = ["wren", "sable", "toby", "silas"]
	main.state.chapter_index = 3
	main.state.order_index = 2
	main.state.chapter_complete = false
	main.state.ending = ""
	main.show_title()
	await _snap("27-title-continue.png")
	print("CAPTURE DONE ", out_dir)
	quit()