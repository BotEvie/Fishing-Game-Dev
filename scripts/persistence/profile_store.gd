class_name ProfileStore
extends RefCounted

const DEFAULT_KEYS := {"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
	"sprint": KEY_SHIFT, "dodge": KEY_SPACE, "sit": KEY_CTRL, "interact": KEY_E, "journal": KEY_Q}
const LIMIT := 65536
var folder: String
var data: Dictionary
var notice := ""
var writable := true
var active := -1

func _init(path := "user://profiles/local") -> void:
	folder = path

func local_guest_path() -> String:
	return folder.get_base_dir().path_join("test_guest")

func needs_local_guest(address: String) -> bool:
	if folder==local_guest_path() or not address.is_valid_ip_address():
		return false
	return address.begins_with("127.") or address=="::1" or address in IP.get_local_addresses()

func _path(slot: int) -> String:
	return folder.path_join("profile_%d.json" % slot)

func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size() != 8 or not Progression.valid(value.get("game")):
		return false
	if not number(value.get("schema"), 3, 3) or not number(value.get("revision"), 0, 2147483646):
		return false
	if int(value.revision) != value.revision or not value.get("id") is String or value.id.length() != 32 or not value.id.is_valid_hex_number():
		return false
	if not value.get("name") is String or not valid_name(value.name):
		return false
	if not number(value.get("sensitivity"), 0.25, 3.0) or not value.get("invert") is bool:
		return false
	if not value.get("keys") is Dictionary or value.keys.size() != DEFAULT_KEYS.size():
		return false
	var used := []
	for action in DEFAULT_KEYS:
		var k: Variant = value.keys.get(action)
		if not number(k, 1, KEY_SPECIAL + 512) or k != int(k) or int(k) in used or k == KEY_ESCAPE:
			return false
		used.append(int(k))
	return true

static func number(v: Variant, low: float, high: float) -> bool:
	return (v is float or v is int) and is_finite(v) and v >= low and v <= high

static func valid_name(s: String) -> bool:
	return s.length() in range(1, 21) and s == s.strip_edges() and s.validate_node_name() == s and not "\n" in s and not "\r" in s and not "\t" in s

func _read(slot: int) -> Variant:
	var file := FileAccess.open(_path(slot), FileAccess.READ)
	if not file or file.get_length() > LIMIT:
		return null
	var parsed := JSON.new()
	if parsed.parse(file.get_as_text()) != OK:
		return null
	var result: Variant = parsed.data
	if result is Dictionary and result.size()==7 and number(result.get("schema"),1,1):
		result.schema = 3
		result.game = Progression.fresh()
		if result.get("keys") is Dictionary and result.keys.size()==8:
			for key in [KEY_Q,KEY_J,KEY_I,KEY_B,KEY_U,KEY_P,KEY_H,KEY_L,KEY_K]:
				if not float(key) in result.keys.values():
					result.keys.journal = key
					break
	if result is Dictionary and number(result.get("schema"),2,2) and result.get("game") is Dictionary and not result.game.has("shop"):
		result.schema = 3
		result.game.shop = Tackle.fresh()
		if Progression.integer(result.game.get("mode"),2):
			var rod: String = Tackle.RODS[int(result.game.mode)]
			result.game.shop.owned[rod] = true
			result.game.shop.rod = rod
	return result

func load_profile() -> Dictionary:
	data = {"schema":3,"game":Progression.fresh(), "revision":0, "id":Crypto.new().generate_random_bytes(16).hex_encode(),
		"name":"Angler", "sensitivity":1.0, "invert":false, "keys":DEFAULT_KEYS.duplicate()}
	var bad := false
	active = -1
	writable = true
	notice = ""
	for slot in 2:
		if not FileAccess.file_exists(_path(slot)):
			continue
		var candidate: Variant = _read(slot)
		if candidate is Dictionary and number(candidate.get("schema"), 4, INF):
			writable = false
		if not valid(candidate):
			bad = true
		elif active == -1 or candidate.revision > data.revision:
			active = slot
			data = candidate
	if bad:
		notice = "Recovered the previous profile."
		if active == -1 or not writable:
			writable = false
			notice = "Save unreadable or newer. Files preserved. Changes are temporary."
	return data

func save() -> bool:
	if not writable or not valid(data):
		return false
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return false
	# Refuse a stale writer after another process advances this character.
	for slot in 2:
		var prior: Variant = _read(slot)
		if prior is Dictionary and number(prior.get("schema"), 4, INF):
			return false
		if valid(prior) and (prior.id != data.id or prior.revision > data.revision):
			return false
	var next := data.duplicate(true)
	next.revision += 1
	var target := 1 if active == 0 else 0
	var path := _path(target)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify(next))
	file.flush()
	var success := file.get_error() == OK
	file.close()
	if not success or DirAccess.rename_absolute(path + ".tmp", path) != OK:
		return false
	var check: Variant = _read(target)
	if not valid(check) or check.revision != next.revision:
		return false
	active = target
	data.revision = next.revision
	return true

func bind_actions() -> void:
	for action in DEFAULT_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var event := InputEventKey.new()
		event.physical_keycode = int(data.keys[action])
		InputMap.action_add_event(action, event)

func commit(expected: int, next: Dictionary) -> bool:
	if expected!=data.game.rev or next.get("rev")!=expected+1 or not Progression.valid(next):
		return false
	var previous: Dictionary = data.game
	data.game = next.duplicate(true)
	if save():
		return true
	data.game = previous
	return false
