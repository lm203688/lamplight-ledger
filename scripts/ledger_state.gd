extends RefCounted
## Pure, deterministic merge-board and story-progress rules.
## No UI, audio or file access lives here.

const Data = preload("res://scripts/data.gd")
const SAVE_VERSION := 1

var chapter_index := 0
var order_index := 0
var chapter_complete := false
var board: Array = []
var selected := -1
var insight := 0
var total_merges := 0
var total_delivered := 0
var source_taps := {"letter": 0, "key": 0, "light": 0}
var ending := ""


func _init() -> void:
	_reset_board()


func _reset_board() -> void:
	board.clear()
	for i in range(Data.CELL_COUNT):
		board.append(null)
	selected = -1
	source_taps = {"letter": 0, "key": 0, "light": 0}


func start_new_game() -> void:
	chapter_index = 0
	order_index = 0
	chapter_complete = false
	insight = 0
	total_merges = 0
	total_delivered = 0
	ending = ""
	_reset_board()


func start_chapter(index: int) -> void:
	chapter_index = clampi(index, 0, Data.chapter_count() - 1)
	order_index = 0
	chapter_complete = false
	_reset_board()


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_order() -> Dictionary:
	return Data.order(chapter_index, order_index)


func is_last_chapter() -> bool:
	return chapter_index >= Data.chapter_count() - 1


func is_finished() -> bool:
	return ending != "" and is_last_chapter() and chapter_complete


static func make_item(chain: String, tier: int) -> Dictionary:
	if not Data.CHAINS.has(chain):
		return {}
	var items: Array = Data.CHAINS[chain]["items"]
	var t := clampi(tier, 1, items.size())
	return {"chain": chain, "tier": t}


func next_source_tier(chain: String) -> int:
	if not Data.CHAINS.has(chain):
		return 1
	var taps := int(source_taps.get(chain, 0))
	return 2 if (taps + 1) % Data.BONUS_EVERY == 0 else 1


func first_empty_cell() -> int:
	for i in range(board.size()):
		if board[i] == null:
			return i
	return -1


func tap_source(chain: String) -> String:
	if not Data.CHAINS.has(chain):
		return "invalid"
	if chapter_complete or is_finished():
		return "chapter_complete"
	var cell := first_empty_cell()
	if cell < 0:
		return "board_full"
	var tapped := int(source_taps.get(chain, 0)) + 1
	source_taps[chain] = tapped
	var tier := 2 if tapped % Data.BONUS_EVERY == 0 else 1
	board[cell] = make_item(chain, tier)
	insight += 1
	return "spawned"


func _same_kind(a: Variant, b: Variant) -> bool:
	if a == null or b == null:
		return false
	return a["chain"] == b["chain"] and int(a["tier"]) == int(b["tier"])


func tap_cell(index: int) -> String:
	if index < 0 or index >= board.size():
		return "invalid"
	if chapter_complete or is_finished():
		return "chapter_complete"
	if selected < 0:
		if board[index] == null:
			return "empty"
		selected = index
		return "selected"
	if index == selected:
		selected = -1
		return "deselected"
	var a: Variant = board[selected]
	var b: Variant = board[index]
	if b == null:
		selected = -1
		return "deselected"
	if not _same_kind(a, b):
		selected = index
		return "reselected"
	if int(a["tier"]) >= Data.MAX_TIER:
		selected = -1
		return "max"
	return _merge_cells(selected, index)


func drag_merge(from_index: int, to_index: int) -> bool:
	if from_index == to_index or from_index < 0 or to_index < 0:
		return false
	if from_index >= board.size() or to_index >= board.size():
		return false
	if chapter_complete or is_finished():
		return false
	if not _same_kind(board[from_index], board[to_index]):
		return false
	if int(board[from_index]["tier"]) >= Data.MAX_TIER:
		return false
	_merge_cells(from_index, to_index)
	return true


func _merge_cells(from_index: int, to_index: int) -> String:
	var item: Dictionary = board[from_index]
	var new_tier := int(item["tier"]) + 1
	board[to_index] = {"chain": str(item["chain"]), "tier": new_tier}
	board[from_index] = null
	selected = -1
	insight += new_tier * 2
	total_merges += 1
	return "merged"


func count_on_board(chain: String, tier: int) -> int:
	var n := 0
	for it in board:
		if it != null and it["chain"] == chain and int(it["tier"]) == tier:
			n += 1
	return n


func order_progress() -> Array:
	var result: Array = []
	var order := current_order()
	if order.is_empty():
		return result
	for req in order["reqs"]:
		var have := count_on_board(str(req["chain"]), int(req["tier"]))
		result.append({
			"chain": str(req["chain"]),
			"tier": int(req["tier"]),
			"need": int(req["count"]),
			"have": min(have, int(req["count"])),
			"raw_have": have,
		})
	return result


func is_order_ready() -> bool:
	if chapter_complete or is_finished():
		return false
	for row in order_progress():
		if int(row["have"]) < int(row["need"]):
			return false
	return true


func deliver_order() -> bool:
	if not is_order_ready():
		return false
	var order := current_order()
	for req in order["reqs"]:
		var remaining := int(req["count"])
		for i in range(board.size()):
			if remaining <= 0:
				break
			var it: Variant = board[i]
			if it != null and it["chain"] == req["chain"] and int(it["tier"]) == int(req["tier"]):
				board[i] = null
				remaining -= 1
	insight += int(order.get("reward", 0))
	total_delivered += 1
	selected = -1
	var count := Data.orders_in_chapter(chapter_index)
	if order_index + 1 >= count:
		chapter_complete = true
		order_index = count - 1
	else:
		order_index += 1
	return true


func next_chapter() -> bool:
	if not chapter_complete or is_last_chapter():
		return false
	var keep_insight := insight
	var keep_merges := total_merges
	var keep_delivered := total_delivered
	var keep_ending := ending
	start_chapter(chapter_index + 1)
	insight = keep_insight
	total_merges = keep_merges
	total_delivered = keep_delivered
	ending = keep_ending
	return true


func set_ending(value: String) -> bool:
	if not Data.ENDINGS.has(value):
		return false
	if not (is_last_chapter() and chapter_complete):
		return false
	ending = value
	return true


func find_hint() -> Array:
	var best_tier := -1
	var best: Array = []
	for i in range(board.size()):
		if board[i] == null:
			continue
		if int(board[i]["tier"]) >= Data.MAX_TIER:
			continue
		for j in range(i + 1, board.size()):
			if _same_kind(board[i], board[j]) and int(board[i]["tier"]) > best_tier:
				best_tier = int(board[i]["tier"])
				best = [i, j]
	return best


func serialize() -> Dictionary:
	var b: Array = []
	for it in board:
		if it == null:
			b.append(null)
		else:
			b.append({"chain": str(it["chain"]), "tier": int(it["tier"])})
	return {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"order_index": order_index,
		"chapter_complete": chapter_complete,
		"board": b,
		"selected": selected,
		"insight": insight,
		"total_merges": total_merges,
		"total_delivered": total_delivered,
		"source_taps": source_taps.duplicate(),
		"ending": ending,
	}


func load_dict(raw: Variant) -> void:
	start_new_game()
	if not (raw is Dictionary):
		return
	var d: Dictionary = raw
	chapter_index = clampi(int(d.get("chapter_index", 0)), 0, Data.chapter_count() - 1)
	var max_order := Data.orders_in_chapter(chapter_index) - 1
	order_index = clampi(int(d.get("order_index", 0)), 0, max_order)
	chapter_complete = bool(d.get("chapter_complete", false)) and order_index >= max_order
	insight = max(0, int(d.get("insight", 0)))
	total_merges = max(0, int(d.get("total_merges", 0)))
	total_delivered = max(0, int(d.get("total_delivered", 0)))
	var end_value := str(d.get("ending", ""))
	if Data.ENDINGS.has(end_value) and is_last_chapter() and chapter_complete:
		ending = end_value
	var saved_board: Variant = d.get("board", [])
	if saved_board is Array:
		for i in range(min(board.size(), saved_board.size())):
			var it: Variant = saved_board[i]
			if it is Dictionary and Data.CHAINS.has(str(it.get("chain", ""))):
				var chain := str(it["chain"])
				var tier := clampi(int(it.get("tier", 1)), 1, Data.CHAINS[chain]["items"].size())
				board[i] = make_item(chain, tier)
	var taps: Variant = d.get("source_taps", {})
	if taps is Dictionary:
		for chain in Data.CHAIN_ORDER:
			source_taps[chain] = max(0, int(taps.get(chain, 0)))
	selected = -1
	if order_index >= max_order and chapter_complete and order_index == max_order:
		# chapter_complete stays; order index points at the last completed order.
		pass