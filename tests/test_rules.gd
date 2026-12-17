extends SceneTree
## Pure rules/content/save tests for The Lamplight Ledger.

const Data = preload("res://scripts/data.gd")
const LedgerState = preload("res://scripts/ledger_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_board_mechanics()
	_test_hints_and_edges()
	_test_full_playthrough()
	_test_serialization()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.CHARACTERS.size() == 4, "four characters")
	check(Data.ENDINGS.size() == 2, "two endings")
	check(Data.CELL_COUNT == Data.COLUMNS * Data.ROWS, "board dimensions")
	check(Data.MAX_TIER == 6, "six tiers")
	var total_orders := 0
	for ci in range(Data.CHAPTERS.size()):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(str(ch["id"]) == "ch%d" % (ci + 1), "chapter id %d" % ci)
		check(str(ch["numeral"]) != "" and str(ch["title"]) != "", "chapter title %d" % ci)
		check(ch["start_lines"].size() >= 2, "start lines %d" % ci)
		check(ch["end_lines"].size() >= 2, "end lines %d" % ci)
		for cid in [str(ch["left"]), str(ch["right"])]:
			check(Data.CHARACTERS.has(cid), "chapter cast %d %s" % [ci, cid])
		for line in ch["start_lines"]:
			check(Data.CHARACTERS.has(str(line["speaker"])), "start speaker %d" % ci)
			check(str(line["text"]).length() > 10, "start text %d" % ci)
		for line in ch["end_lines"]:
			check(Data.CHARACTERS.has(str(line["speaker"])), "end speaker %d" % ci)
			check(str(line["text"]).length() > 10, "end text %d" % ci)
		check(ch["orders"].size() == 4, "four orders chapter %d" % ci)
		for oi in range(ch["orders"].size()):
			var order: Dictionary = ch["orders"][oi]
			total_orders += 1
			check(str(order["title"]) != "", "order title %d-%d" % [ci, oi])
			check(str(order["prompt"]) != "", "order prompt %d-%d" % [ci, oi])
			check(int(order["reward"]) > 0, "order reward %d-%d" % [ci, oi])
			check(order["reqs"].size() >= 1 and order["reqs"].size() <= 3, "req count %d-%d" % [ci, oi])
			for req in order["reqs"]:
				var chain := str(req["chain"])
				var tier := int(req["tier"])
				var count := int(req["count"])
				check(Data.CHAINS.has(chain), "req chain %d-%d" % [ci, oi])
				check(tier >= 1 and tier <= Data.MAX_TIER, "req tier %d-%d" % [ci, oi])
				check(count >= 1 and count <= 2, "req count value %d-%d" % [ci, oi])
				check(Data.item_name(chain, tier) != "", "req item name %d-%d" % [ci, oi])
			for line in order.get("after", []):
				check(Data.CHARACTERS.has(str(line["speaker"])), "after speaker %d-%d" % [ci, oi])
				check(str(line["text"]).length() > 10, "after text %d-%d" % [ci, oi])
	check(total_orders == 24, "24 orders total")
	for chain in Data.CHAIN_ORDER:
		check(Data.CHAINS.has(chain), "chain " + chain)
		check(Data.CHAINS[chain]["items"].size() == Data.MAX_TIER, "six items " + chain)
		for t in range(1, Data.MAX_TIER + 1):
			check(Data.item_name(chain, t) != "", "item name %s %d" % [chain, t])
	for eid in ["publish", "seal"]:
		check(Data.ENDINGS.has(eid), "ending " + eid)
		check(Data.ENDINGS[eid]["paragraphs"].size() >= 2, "ending paragraphs " + eid)


func _test_board_mechanics() -> void:
	var s := LedgerState.new()
	check(s.chapter_index == 0 and s.order_index == 0, "fresh chapter/order")
	check(_empty_count(s) == 30, "fresh board empty")
	s.start_chapter(0)
	check(s.tap_source("letter") == "spawned", "spawn letter")
	check(s.board[0] != null and s.board[0]["chain"] == "letter" and s.board[0]["tier"] == 1, "first spawn tier1 at 0")
	check(s.source_taps["letter"] == 1, "tap count")
	check(s.tap_source("letter") == "spawned", "second spawn")
	check(s.board[1]["tier"] == 1, "second spawn tier1")
	# Bonus every third tap.
	check(s.tap_source("letter") == "spawned", "third spawn")
	check(s.board[2]["tier"] == 2, "third spawn bonus tier2")
	check(s.next_source_tier("letter") == 1, "next source tier resets")
	# Tap-select then merge two tier1s.
	check(s.tap_cell(0) == "selected", "select first")
	check(s.board[0] != null and s.selected == 0, "selected 0")
	check(s.tap_cell(1) == "merged", "merge pair")
	check(s.board[0] == null, "merged source cleared")
	check(s.board[1]["tier"] == 2, "merged target tier2")
	check(s.selected == -1, "deselect after merge")
	check(s.insight > 0 and s.total_merges == 1, "insight and merge count")
	# Deselect and mismatch.
	check(s.tap_cell(1) == "selected", "select T2")
	check(s.tap_cell(1) == "deselected", "deselect same")
	check(s.tap_cell(1) == "selected", "reselect T2")
	check(s.tap_cell(2) == "merged", "merge T2+T2 to T3")
	check(s.board[2]["tier"] == 3, "target T3")
	check(s.tap_cell(2) == "selected", "select T3")
	s.tap_source("key")
	check(s.board[0] != null and s.board[0]["chain"] == "key", "key spawned in first empty cell")
	check(s.tap_cell(0) == "reselected", "mismatch reselects")
	check(s.selected == 0, "selected switches to key")
	check(s.tap_cell(4) == "deselected", "tapping empty deselects")
	check(s.selected == -1, "tapping empty deselects")
	# Drag merge.
	s.start_chapter(0)
	s.tap_source("key"); s.tap_source("key")
	check(s.board[0]["tier"] == 1 and s.board[1]["tier"] == 1, "keys both tier1")
	check(s.drag_merge(0, 1), "drag merge works")
	check(s.board[1]["tier"] == 2 and s.board[0] == null, "drag merge result")
	check(not s.drag_merge(1, 2), "drag merge empty fails")
	# Max tier no merge.
	s.start_chapter(0)
	s.board[0] = LedgerState.make_item("key", 6)
	s.board[1] = LedgerState.make_item("key", 6)
	check(s.tap_cell(0) == "selected", "select max")
	check(s.tap_cell(1) == "max", "max tier cannot merge")
	check(s.board[0] != null and s.board[1] != null, "max pieces remain")
	check(not s.drag_merge(0, 1), "drag max fails")
	# Deliver fails when not ready.
	check(not s.is_order_ready(), "order not ready")
	check(not s.deliver_order(), "deliver fails")
	# Ready and deliver.
	s.start_chapter(0)
	s.board[0] = LedgerState.make_item("letter", 2)
	check(s.is_order_ready(), "chapter 1 order 1 ready")
	check(s.order_progress()[0]["have"] == 1, "progress count")
	check(s.deliver_order(), "deliver chapter 1 order 1")
	check(s.board[0] == null, "delivered item removed")
	check(s.order_index == 1 and not s.chapter_complete, "advance order")
	# Chapter 1 order 4 needs tier3 letter.
	s.start_chapter(0)
	s.order_index = 3
	s.board[0] = LedgerState.make_item("letter", 3)
	check(s.deliver_order(), "deliver final order")
	check(s.chapter_complete and s.order_index == 3, "chapter complete state")
	check(not s.is_order_ready(), "complete chapter not ready")
	check(not s.deliver_order(), "cannot deliver after complete")
	# Next chapter preserves totals.
	var keep_insight := s.insight
	var keep_delivered := s.total_delivered
	check(s.next_chapter(), "next chapter")
	check(s.chapter_index == 1 and not s.chapter_complete and s.order_index == 0, "chapter 2 fresh")
	check(_empty_count(s) == 30, "new chapter empty board")
	check(s.insight == keep_insight and s.total_delivered == keep_delivered, "totals preserved")
	# Ending cannot be set early.
	check(not s.set_ending("publish"), "ending locked early")
	s.chapter_index = 5
	s.chapter_complete = true
	check(s.set_ending("bogus") == false, "bad ending rejected")
	check(s.set_ending("publish"), "ending accepted at final complete")
	check(s.ending == "publish" and s.is_finished(), "ending stored")
	check(not s.next_chapter(), "no chapter after final")
	check(s.tap_source("letter") == "chapter_complete", "cannot spawn after finished")


func _same_tier(s: LedgerState, a: int, b: int) -> bool:
	return s.board[a]["tier"] == s.board[b]["tier"]


func _empty_count(s: LedgerState) -> int:
	var n := 0
	for it in s.board:
		if it == null:
			n += 1
	return n


func _test_hints_and_edges() -> void:
	var s := LedgerState.new()
	s.start_chapter(0)
	check(s.find_hint().is_empty(), "no hint empty board")
	s.board[0] = LedgerState.make_item("letter", 2)
	s.board[5] = LedgerState.make_item("letter", 2)
	s.board[3] = LedgerState.make_item("key", 1)
	s.board[4] = LedgerState.make_item("key", 1)
	var pair := s.find_hint()
	check(pair.size() == 2, "hint pair found")
	check(pair == [0, 5], "hint prefers highest tier")
	# Full board blocks spawning, but merge frees a slot.
	for i in range(Data.CELL_COUNT):
		s.board[i] = LedgerState.make_item("light", 1 if i % 2 == 0 else 2)
	check(s.tap_source("letter") == "board_full", "full board blocks source")
	check(s.find_hint().size() == 2, "hint on full board")
	s.tap_cell(0)
	check(s.tap_cell(2) == "merged", "merge off full board")
	check(s.tap_source("letter") == "spawned", "spawn after freeing slot")
	# Invalid inputs.
	check(s.tap_source("nope") == "invalid", "invalid chain ignored")
	check(s.tap_cell(-1) == "invalid" and s.tap_cell(999) == "invalid", "invalid cells ignored")
	check(Data.item_name("letter", 0) == "" and Data.item_name("letter", 99) == "", "bad tiers empty")
	# Progress caps at need.
	s.start_chapter(1)
	s.order_index = 3  # needs two sealed letters
	s.board[0] = LedgerState.make_item("letter", 3)
	check(not s.is_order_ready(), "one of two not ready")
	check(s.order_progress()[0]["have"] == 1, "capped progress 1")
	s.board[1] = LedgerState.make_item("letter", 3)
	s.board[2] = LedgerState.make_item("letter", 3)
	check(s.order_progress()[0]["have"] == 2, "progress caps at need 2")
	check(s.is_order_ready(), "two copies ready")
	check(s.deliver_order(), "deliver two copies")
	# Remaining third copy stays on board.
	check(s.count_on_board("letter", 3) == 1, "extra copy preserved after delivery")
	check(s.chapter_complete, "chapter 2 complete")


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
	var r1 := s.tap_cell(bi)
	var r2 := s.tap_cell(bj)
	check(r1 == "selected" and r2 == "merged", "auto merge result %s/%s" % [r1, r2])
	return true


func _craft_until_ready(s: LedgerState) -> void:
	var guard := 0
	while not s.is_order_ready() and guard < 2000:
		guard += 1
		for req in s.current_order()["reqs"]:
			var chain := str(req["chain"])
			var tier := int(req["tier"])
			var need := int(req["count"])
			var have := s.count_on_board(chain, tier)
			if have >= need:
				continue
			var res := s.tap_source(chain)
			check(res != "invalid", "auto source valid")
			if res == "board_full":
				var merged := false
				for req2 in s.current_order()["reqs"]:
					if _merge_any_below(s, str(req2["chain"]), int(req2["tier"])):
						merged = true
						break
				if not merged:
					check(false, "board full with no safe merge")
					return
				continue
			var inner := 0
			while _merge_any_below(s, chain, tier) and inner < 40:
				inner += 1
			break
		if guard >= 1999:
			check(false, "crafting did not converge for order %d-%d" % [s.chapter_index, s.order_index])


func _test_full_playthrough() -> void:
	var s := LedgerState.new()
	s.start_new_game()
	check(s.chapter_index == 0 and s.ending == "", "new game starts at chapter 1")
	var total_orders := 0
	for ci in range(6):
		check(s.chapter_index == ci, "on chapter %d" % ci)
		for oi in range(4):
			check(not s.chapter_complete, "not complete before final order %d-%d" % [ci, oi])
			check(s.order_index == oi, "order index %d-%d" % [ci, oi])
			_craft_until_ready(s)
			check(s.is_order_ready(), "order ready %d-%d" % [ci, oi])
			check(s.deliver_order(), "deliver %d-%d" % [ci, oi])
			total_orders += 1
		check(s.chapter_complete, "chapter complete %d" % ci)
		if ci < 5:
			check(s.next_chapter(), "advance to chapter %d" % (ci + 2))
	check(total_orders == 24, "delivered 24 orders")
	check(s.is_last_chapter() and s.chapter_complete, "final chapter complete")
	check(not s.set_ending("nope"), "invalid ending rejected")
	check(s.set_ending("publish"), "publish ending selected")
	check(s.is_finished(), "game finished")
	check(s.insight >= 600, "insight accumulates (%d)" % s.insight)
	check(s.total_merges >= 100, "merges accumulate (%d)" % s.total_merges)
	check(s.total_delivered == 24, "delivered total")

	# Second ending path reachable on a fresh game.
	var s2 := LedgerState.new()
	s2.start_new_game()
	for ci in range(6):
		for oi in range(4):
			_craft_until_ready(s2)
			check(s2.deliver_order(), "second run deliver %d-%d" % [ci, oi])
		if ci < 5:
			check(s2.next_chapter(), "second run advance")
	check(s2.set_ending("seal"), "seal ending selected")
	check(s2.ending == "seal" and s2.is_finished(), "seal ending finished")


func _test_serialization() -> void:
	var s := LedgerState.new()
	s.start_new_game()
	s.chapter_index = 2
	s.order_index = 1
	s.insight = 77
	s.total_merges = 12
	s.total_delivered = 9
	s.source_taps = {"letter": 2, "key": 5, "light": 1}
	s.board[0] = LedgerState.make_item("letter", 3)
	s.board[7] = LedgerState.make_item("key", 2)
	s.board[29] = LedgerState.make_item("light", 4)
	var raw := s.serialize()
	var s2 := LedgerState.new()
	s2.load_dict(raw)
	check(s2.chapter_index == 2 and s2.order_index == 1, "load chapter/order")
	check(s2.insight == 77 and s2.total_merges == 12 and s2.total_delivered == 9, "load stats")
	check(s2.source_taps["key"] == 5 and s2.source_taps["letter"] == 2, "load source taps")
	check(s2.board[0]["chain"] == "letter" and s2.board[0]["tier"] == 3, "load letter tile")
	check(s2.board[7]["chain"] == "key" and s2.board[7]["tier"] == 2, "load key tile")
	check(s2.board[29]["chain"] == "light" and s2.board[29]["tier"] == 4, "load light tile")
	check(s2.board[1] == null and s2.selected == -1, "load empty slots and clear selection")
	# Sanitisation of hostile/corrupt data.
	var bad := {
		"chapter_index": 999,
		"order_index": -50,
		"chapter_complete": true,
		"board": [{"chain": "bogus", "tier": 99}, {"chain": "letter", "tier": 999}, "oops", null],
		"insight": -9,
		"total_merges": -3,
		"source_taps": {"letter": -4, "nope": 99},
		"ending": "publish",
	}
	var s3 := LedgerState.new()
	s3.load_dict(bad)
	check(s3.chapter_index == 5, "bad chapter clamped")
	check(s3.order_index == 0, "bad order clamped")
	check(s3.board.size() == 30, "board fixed size")
	check(s3.board[0] == null and s3.board[1]["chain"] == "letter" and s3.board[1]["tier"] == 6, "bad tiles normalised")
	check(s3.board[2] == null and s3.insight == 0, "bad counts sanitised")
	check(s3.source_taps["letter"] == 0 and s3.source_taps["key"] == 0, "bad taps sanitised")
	check(s3.ending == "", "ending must require valid final completion")
	# Non-dictionary input resets.
	var s4 := LedgerState.new()
	s4.load_dict("garbage")
	check(s4.chapter_index == 0 and s4.board.size() == 30 and s4.insight == 0, "non-dict resets")
	# Ending saved only when valid final complete.
	var s5 := LedgerState.new()
	s5.start_new_game()
	s5.chapter_index = 5
	s5.order_index = 3
	s5.chapter_complete = true
	s5.set_ending("seal")
	var raw5 := s5.serialize()
	var s6 := LedgerState.new()
	s6.load_dict(raw5)
	check(s6.ending == "seal" and s6.is_finished(), "valid final ending restored")
	var bad_end := raw5.duplicate(true)
	bad_end["chapter_index"] = 3
	var s7 := LedgerState.new()
	s7.load_dict(bad_end)
	check(s7.ending == "", "ending dropped if not final chapter")


func _test_meta_state() -> void:
	var path := "user://lamplight_rules_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var m := MetaState.new(path)
	check(m.get_setting("sound_on") == true, "default sound on")
	check(m.get_setting("reduce_motion") == false, "default motion allowed")
	check(m.get_setting("large_text") == false, "default normal text")
	check(m.get_setting("high_contrast") == false, "default normal contrast")
	m.set_setting("reduce_motion", true)
	m.set_setting("large_text", true)
	m.set_setting("sound_on", false)
	check(m.get_setting("reduce_motion") == true, "toggle setting")
	var s := LedgerState.new()
	s.start_new_game()
	s.tap_source("letter")
	s.tap_source("letter")
	s.tap_cell(0)
	s.tap_cell(1)
	s.chapter_index = 1
	s.order_index = 2
	m.save_progress(s)
	m.mark_character("toby")
	m.mark_character("bogus")
	m.mark_ending("publish")
	m.mark_ending("nope")
	check(m.seen_characters.has("toby") and not m.seen_characters.has("bogus"), "characters validated")
	check(m.has_ending("publish") and not m.has_ending("nope"), "endings validated")
	check(m.has_progress(), "progress stored")
	var m2 := MetaState.new(path)
	m2.load_save()
	check(m2.get_setting("reduce_motion") == true, "setting persisted")
	check(m2.get_setting("large_text") == true, "large text persisted")
	check(m2.get_setting("sound_on") == false, "sound persisted")
	check(m2.seen_characters.has("toby"), "character persisted")
	check(m2.has_ending("publish"), "ending persisted")
	var loaded := LedgerState.new()
	loaded.load_dict(m2.load_progress())
	check(loaded.chapter_index == 1 and loaded.order_index == 2, "progress chapter/order persisted")
	check(loaded.board[1]["chain"] == "letter" and loaded.board[1]["tier"] == 2, "board persisted")
	# Corrupt save falls back cleanly.
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("not json at all")
	f.close()
	var m3 := MetaState.new(path)
	m3.load_save()
	check(m3.get_setting("sound_on") == true, "corrupt save defaults")
	check(not m3.has_progress(), "corrupt progress empty")
	# Reset.
	m3.set_setting("high_contrast", true)
	m3.reset_all()
	check(m3.get_setting("high_contrast") == false and not m3.has_progress(), "reset defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))