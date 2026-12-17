extends RefCounted
## Story, characters, item chains and chapter/order content for
## Hidden Ones: The Lamplight Ledger. Pure data: no scene dependencies.

const TITLE := "Hidden Ones: The Lamplight Ledger"
const SUBTITLE := "A merge mystery in six chapters"
const COLUMNS := 5
const ROWS := 6
const CELL_COUNT := 30
const MAX_TIER := 6
const BONUS_EVERY := 3

const CHAIN_ORDER := ["letter", "key", "light"]

const CHAINS := {
	"letter": {
		"name": "Letters",
		"source": "MAIL BAG",
		"color": Color(0.86, 0.77, 0.58),
		"dark": Color(0.30, 0.22, 0.14),
		"items": [
			"Paper Scrap",
			"Folded Note",
			"Sealed Letter",
			"Wax Packet",
			"Registered Dispatch",
			"Signed Confession",
		],
	},
	"key": {
		"name": "Keys",
		"source": "KEY TIN",
		"color": Color(0.72, 0.66, 0.52),
		"dark": Color(0.24, 0.21, 0.16),
		"items": [
			"Bent Pin",
			"Rusted Key",
			"Brass Key",
			"Skeleton Key",
			"Harbormaster's Key",
			"Lighthouse Key",
		],
	},
	"light": {
		"name": "Lights",
		"source": "LAMP CRATE",
		"color": Color(0.95, 0.63, 0.28),
		"dark": Color(0.32, 0.18, 0.10),
		"items": [
			"Candle Stub",
			"Oil Lamp",
			"Glass Prism",
			"Fog Lantern",
			"Harbor Beacon",
			"Dawn Lens",
		],
	},
}

const CHARACTERS := {
	"wren": {
		"name": "Wren Alder",
		"role": "Apprentice Ledger-Keeper",
		"color": Color(0.36, 0.72, 0.66),
		"accent": Color(0.94, 0.73, 0.42),
		"portrait": "wren",
		"note": "Came to Brackwater to find the mentor who taught her to read a page backwards. Keeps a pencil behind her ear and a question on her tongue.",
	},
	"sable": {
		"name": "Sable Quinn",
		"role": "The Harbormaster's Daughter",
		"color": Color(0.78, 0.30, 0.32),
		"accent": Color(0.84, 0.83, 0.78),
		"portrait": "sable",
		"note": "Knows every tide in Brackwater and every lie her father has told about them. Helps Wren only as much as she must.",
	},
	"toby": {
		"name": "Tobias Meeks",
		"role": "The Missing Lamp-Keeper",
		"color": Color(0.86, 0.63, 0.31),
		"accent": Color(0.30, 0.42, 0.56),
		"portrait": "toby",
		"note": "Vanished the night the freighter Aurora broke on the rocks. His letters arrive without postage.",
	},
	"silas": {
		"name": "Silas Quinn",
		"role": "Harbormaster of Brackwater",
		"color": Color(0.55, 0.58, 0.64),
		"accent": Color(0.20, 0.23, 0.28),
		"portrait": "silas",
		"note": "Has kept the harbor's ledgers for thirty years. Some pages were kept better than others.",
	},
}

const CHAPTERS := [
	{
		"id": "ch1",
		"numeral": "I",
		"title": "The Unmailed Letter",
		"subtitle": "The sealed harbor office",
		"backdrop": "office",
		"left": "wren",
		"right": "sable",
		"left_mood": "neutral",
		"right_mood": "guarded",
		"start_lines": [
			{"speaker": "wren", "text": "The letter said to meet at the old harbor office. It was signed by a man missing six weeks."},
			{"speaker": "sable", "text": "Toby Meeks. He kept the lighthouse ledger. Then he vanished, and my father sealed this room."},
			{"speaker": "wren", "text": "A sealed room is only a page that hasn't been opened yet."},
			{"speaker": "sable", "text": "Then open it. Before the tide turns and my father comes down those stairs."},
		],
		"orders": [
			{
				"title": "A Note Under the Door",
				"prompt": "Find the note Toby left for you.",
				"reqs": [{"chain": "letter", "tier": 2, "count": 1}],
				"reward": 12,
				"after": [
					{"speaker": "sable", "text": "Folded twice, no envelope. He wanted it found, not delivered."},
				],
			},
			{
				"title": "The Drawer Sticks",
				"prompt": "A rusted key should turn the desk drawer.",
				"reqs": [{"chain": "key", "tier": 2, "count": 1}],
				"reward": 14,
				"after": [
					{"speaker": "wren", "text": "Warm from the lock. Salt in the mechanism — and a label: Lamp Room."},
				],
			},
			{
				"title": "Light for the Ledger",
				"prompt": "The reading room has gone dark.",
				"reqs": [{"chain": "light", "tier": 2, "count": 1}],
				"reward": 16,
				"after": [
					{"speaker": "sable", "text": "The oil lamp still burns. My father stopped using this office the week Toby disappeared."},
				],
			},
			{
				"title": "The Sealed Confession",
				"prompt": "Reconstruct the letter hidden in the desk.",
				"reqs": [{"chain": "letter", "tier": 3, "count": 1}],
				"reward": 22,
				"after": [
					{"speaker": "wren", "text": "Sealed for the Harbor Board. The wax bears a lighthouse, not the harbor."},
				],
			},
		],
		"end_lines": [
			{"speaker": "sable", "text": "That isn't Toby's seal. That's the keeper's mark. He left a second ledger, Wren."},
			{"speaker": "wren", "text": "Then we follow the ink. One page at a time."},
		],
	},
	{
		"id": "ch2",
		"numeral": "II",
		"title": "Salt in the Ink",
		"subtitle": "The storm ledger of the Aurora",
		"backdrop": "office",
		"left": "wren",
		"right": "sable",
		"left_mood": "focused",
		"right_mood": "worried",
		"start_lines": [
			{"speaker": "wren", "text": "The letter says the Aurora never reached open water. Thirty-four passengers — and no burial record."},
			{"speaker": "sable", "text": "The harbor log says she broke up on the north rocks. My father signed it himself. I was nine."},
			{"speaker": "wren", "text": "Ink remembers pressure. If a page was replaced, the old letters left grooves beneath."},
		],
		"orders": [
			{
				"title": "Trace the Groove",
				"prompt": "Fold a clean sheet over the damaged entry.",
				"reqs": [{"chain": "letter", "tier": 3, "count": 1}],
				"reward": 18,
				"after": [
					{"speaker": "wren", "text": "There. The old entry pressed straight through the new one. It says 'all hands answered'."},
				],
			},
			{
				"title": "The Brass Lock",
				"prompt": "Open the ledger case without breaking it.",
				"reqs": [{"chain": "key", "tier": 3, "count": 1}],
				"reward": 20,
				"after": [
					{"speaker": "sable", "text": "That lock was changed after the storm. My father kept the only key."},
				],
			},
			{
				"title": "Stain the Page",
				"prompt": "Bend the light through a prism to date the ink.",
				"reqs": [{"chain": "light", "tier": 3, "count": 1}],
				"reward": 22,
				"after": [
					{"speaker": "wren", "text": "The new ink is six weeks old. The paper is twenty years old. Someone rewrote history."},
				],
			},
			{
				"title": "Two Copies, One Lie",
				"prompt": "Set both sealed copies side by side.",
				"reqs": [{"chain": "letter", "tier": 3, "count": 2}],
				"reward": 28,
				"after": [
					{"speaker": "sable", "text": "One for the Board. One for the harbor. They don't agree."},
				],
			},
		],
		"end_lines": [
			{"speaker": "wren", "text": "The whole final entry sits on a different grain. Written after the storm, not during it."},
			{"speaker": "sable", "text": "And the ink came from my father's desk. He wasn't saving the harbor. He was saving himself."},
		],
	},
	{
		"id": "ch3",
		"numeral": "III",
		"title": "The Night Ferry",
		"subtitle": "What Sable saw from the shore",
		"backdrop": "shore",
		"left": "sable",
		"right": "wren",
		"left_mood": "sad",
		"right_mood": "gentle",
		"start_lines": [
			{"speaker": "sable", "text": "Toby kept a boat in the sea cave. If he ferried anyone that night, he used the ferry skiff."},
			{"speaker": "wren", "text": "You said you were nine when the Aurora went down. Were you awake?"},
			{"speaker": "sable", "text": "I was on the shore. I saw a lantern moving toward the caves. I never told anyone — not even myself."},
		],
		"orders": [
			{
				"title": "A Keeper's Pin",
				"prompt": "A lantern and a brass pin from the ferry coat.",
				"reqs": [{"chain": "key", "tier": 3, "count": 1}, {"chain": "light", "tier": 2, "count": 1}],
				"reward": 26,
				"after": [
					{"speaker": "sable", "text": "I remember this pin. I pinned it to Toby's coat before he rowed out."},
				],
			},
			{
				"title": "Cross the Water",
				"prompt": "Match the crossing manifest to the skiff's lock.",
				"reqs": [{"chain": "letter", "tier": 3, "count": 1}, {"chain": "key", "tier": 2, "count": 1}],
				"reward": 28,
				"after": [
					{"speaker": "wren", "text": "The manifest says 'thirty-four warm and breathing'. Not a cargo list — a count of survivors."},
				],
			},
			{
				"title": "Glass Against Fog",
				"prompt": "A prism and a note marked for the cave.",
				"reqs": [{"chain": "light", "tier": 3, "count": 1}, {"chain": "letter", "tier": 2, "count": 1}],
				"reward": 30,
				"after": [
					{"speaker": "sable", "text": "He signaled the cave with a prism whenever the harbor patrol passed."},
				],
			},
			{
				"title": "The Skeleton Key",
				"prompt": "A skeleton key should open the sea cave door.",
				"reqs": [{"chain": "key", "tier": 4, "count": 1}],
				"reward": 36,
				"after": [
					{"speaker": "sable", "text": "That key was in my father's desk. He knew someone was using the tunnel."},
				],
			},
		],
		"end_lines": [
			{"speaker": "wren", "text": "Then he didn't lose the record. He buried it where he thought the tide would keep it."},
			{"speaker": "sable", "text": "The cave is below the lighthouse. I can take us down at low water."},
		],
	},
	{
		"id": "ch4",
		"numeral": "IV",
		"title": "What the Tide Kept",
		"subtitle": "The ledger below the lighthouse",
		"backdrop": "cave",
		"left": "wren",
		"right": "sable",
		"left_mood": "focused",
		"right_mood": "determined",
		"start_lines": [
			{"speaker": "wren", "text": "Toby's log says: 'All thirty-four warm and hidden. Ledger moved to the lamp. Trust Sable's salt.'"},
			{"speaker": "sable", "text": "My salt. I used to bring him salt for the steps in winter. I thought I was just being kind."},
			{"speaker": "wren", "text": "You were. He built a whole rescue on the kindness of a child."},
		],
		"orders": [
			{
				"title": "Read the Waterline",
				"prompt": "A prism and the water-stained page beside it.",
				"reqs": [{"chain": "light", "tier": 3, "count": 1}, {"chain": "letter", "tier": 3, "count": 1}],
				"reward": 32,
				"after": [
					{"speaker": "wren", "text": "The waterline is a date. The cave was never flooded that night. The ferry had hours."},
				],
			},
			{
				"title": "Cave Door",
				"prompt": "Turn the skeleton key in the sea gate.",
				"reqs": [{"chain": "key", "tier": 4, "count": 1}],
				"reward": 36,
				"after": [
					{"speaker": "sable", "text": "The hinges still smell of lamp oil. Someone came through here recently."},
				],
			},
			{
				"title": "The Wax Packet",
				"prompt": "Open the packet stamped with the keeper's seal.",
				"reqs": [{"chain": "letter", "tier": 4, "count": 1}],
				"reward": 40,
				"after": [
					{"speaker": "wren", "text": "Passengers went inland by the ridge. Not lost. Hidden. And Silas recorded them as drowned."},
				],
			},
			{
				"title": "A Lantern for the Mouth",
				"prompt": "A fog lantern to read the last passage.",
				"reqs": [{"chain": "light", "tier": 4, "count": 1}],
				"reward": 42,
				"after": [
					{"speaker": "sable", "text": "There's a page missing. Dated the morning my father sent men down to the cave."},
				],
			},
		],
		"end_lines": [
			{"speaker": "sable", "text": "We have enough to wake the whole town. We need the last page."},
			{"speaker": "wren", "text": "Then we ask the man who kept it."},
		],
	},
	{
		"id": "ch5",
		"numeral": "V",
		"title": "The Harbormaster's Seal",
		"subtitle": "The truth on the office steps",
		"backdrop": "storm",
		"left": "wren",
		"right": "silas",
		"left_mood": "defiant",
		"right_mood": "stern",
		"start_lines": [
			{"speaker": "silas", "text": "You are reading a very old draft, Miss Alder. A harbor cannot be governed by every page."},
			{"speaker": "wren", "text": "It can be governed by the true one."},
			{"speaker": "sable", "text": "Father. The Aurora. Say it out loud."},
			{"speaker": "silas", "text": "She carried people no port would take. I turned her away. Meeks hid them, and I signed the sea to keep Brackwater from being blamed."},
		],
		"orders": [
			{
				"title": "The Dated Copy",
				"prompt": "Reconstruct the ledger page the Board never saw.",
				"reqs": [{"chain": "letter", "tier": 4, "count": 1}],
				"reward": 40,
				"after": [
					{"speaker": "wren", "text": "Dated the morning after the storm. Signed by the harbor, sealed by the keeper."},
				],
			},
			{
				"title": "Officer's Key",
				"prompt": "Open the harbormaster's records drawer.",
				"reqs": [{"chain": "key", "tier": 4, "count": 1}, {"chain": "letter", "tier": 3, "count": 1}],
				"reward": 44,
				"after": [
					{"speaker": "silas", "text": "Those records feed three hundred families. Destroy me and you destroy them."},
				],
			},
			{
				"title": "Lamp on the Record",
				"prompt": "Hold the harbor beacon up to the altered page.",
				"reqs": [{"chain": "light", "tier": 4, "count": 1}, {"chain": "key", "tier": 3, "count": 1}],
				"reward": 48,
				"after": [
					{"speaker": "sable", "text": "The harbor can survive the truth, Father. It just has to learn to carry it."},
				],
			},
			{
				"title": "Signed Under Witness",
				"prompt": "Set the page and the officer's key before the Board.",
				"reqs": [{"chain": "letter", "tier": 4, "count": 1}, {"chain": "key", "tier": 4, "count": 1}],
				"reward": 54,
				"after": [
					{"speaker": "silas", "text": "The Board meets at dawn. If that ledger reaches them, everything I built here ends."},
				],
			},
		],
		"end_lines": [
			{"speaker": "wren", "text": "No, Mr. Quinn. The lie ends. The harbor can survive the truth."},
			{"speaker": "silas", "text": "Then you had better find out who else signed that night. I was not the only man with a seal."},
		],
	},
	{
		"id": "ch6",
		"numeral": "VI",
		"title": "The Last Lamp",
		"subtitle": "Dawn on Brackwater",
		"backdrop": "dawn",
		"left": "wren",
		"right": "toby",
		"left_mood": "hopeful",
		"right_mood": "warm",
		"start_lines": [
			{"speaker": "toby", "text": "If you're reading this, Wren, the lamp is lit and I'm not far behind it."},
			{"speaker": "wren", "text": "Toby? Where have you been?"},
			{"speaker": "toby", "text": "On the ridge, keeping thirty-four people alive. Waiting to see if the truth could cross the water without me."},
			{"speaker": "sable", "text": "The Board is at the door. The ledger is in your hands, Wren."},
		],
		"orders": [
			{
				"title": "Gather the Witnesses",
				"prompt": "A beacon and a folded list of names.",
				"reqs": [{"chain": "light", "tier": 4, "count": 1}, {"chain": "letter", "tier": 3, "count": 1}],
				"reward": 48,
				"after": [
					{"speaker": "toby", "text": "Thirty-four names. Every one of them alive and waiting on that ridge."},
				],
			},
			{
				"title": "Unlock the Lamp Room",
				"prompt": "Turn the skeleton key in the lamp room door.",
				"reqs": [{"chain": "key", "tier": 4, "count": 1}],
				"reward": 50,
				"after": [
					{"speaker": "wren", "text": "The lamp is still turning. Toby never let it go dark."},
				],
			},
			{
				"title": "The Last Signature",
				"prompt": "The final page needs a witness and a seal.",
				"reqs": [{"chain": "letter", "tier": 4, "count": 1}, {"chain": "key", "tier": 4, "count": 1}],
				"reward": 56,
				"after": [
					{"speaker": "toby", "text": "A ledger only tells the truth once someone signs the cover."},
				],
			},
			{
				"title": "Dawn on Brackwater",
				"prompt": "Set the dawn lens above the finished ledger.",
				"reqs": [{"chain": "light", "tier": 4, "count": 1}, {"chain": "letter", "tier": 4, "count": 1}, {"chain": "key", "tier": 4, "count": 1}],
				"reward": 80,
				"after": [
					{"speaker": "wren", "text": "Every entry is here. Every name. Every hand that wrote and every hand that erased."},
				],
			},
		],
		"end_lines": [
			{"speaker": "toby", "text": "It is your name on the cover now, Wren. What do we do with it?"},
			{"speaker": "wren", "text": "It's time to close the book — or open it."},
		],
	},
]

const ENDINGS := {
	"publish": {
		"title": "THE LEDGER IS PUBLISHED",
		"subtitle": "Dawn on the harbor steps",
		"paragraphs": [
			"At dawn, Wren reads the ledger aloud on the harbor steps. The Board listens. Brackwater listens. By noon, the four families who left in 1918 have sent letters back.",
			"Silas Quinn is stripped of his seal. Sable keeps the harbor open while the inquiry runs. Toby lights the lamp every evening, and Wren becomes Keeper of the Ledger — not because she remembers everything, but because she refuses to leave anything out.",
		],
	},
	"seal": {
		"title": "THE LEDGER IS SEALED",
		"subtitle": "A quiet supper by the dawn lens",
		"paragraphs": [
			"Wren seals the ledger in the lamp room and sends copies to every family on the ridge. It is not a public reckoning. It is a private restoration.",
			"Silas Quinn resigns at the end of the season; Sable takes his keys. The missing thirty-four come home for a quiet supper by the light of the dawn lens. Some truths are not shouted. Some are carried, page by page, to the people they belong to.",
		],
	},
}


static func chain_items(chain: String) -> Array:
	return CHAINS[chain]["items"]


static func item_name(chain: String, tier: int) -> String:
	if not CHAINS.has(chain):
		return ""
	var items: Array = CHAINS[chain]["items"]
	if tier < 1 or tier > items.size():
		return ""
	return str(items[tier - 1])


static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]


static func chapter_count() -> int:
	return CHAPTERS.size()


static func order(chapter_index: int, order_index: int) -> Dictionary:
	var ch: Dictionary = chapter(chapter_index)
	var orders: Array = ch["orders"]
	if orders.is_empty():
		return {}
	return orders[clampi(order_index, 0, orders.size() - 1)]


static func orders_in_chapter(chapter_index: int) -> int:
	return chapter(chapter_index)["orders"].size()


static func req_label(req: Dictionary) -> String:
	var count := int(req.get("count", 1))
	var nm := item_name(str(req.get("chain", "")), int(req.get("tier", 1)))
	if count > 1:
		return "%s ×%d" % [nm, count]
	return nm