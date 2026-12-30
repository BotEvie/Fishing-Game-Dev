class_name SessionTransport
extends RefCounted

signal received(sender: int, message: Dictionary)
signal departed(sender: int)
signal connected
signal lost

var peer: ENetMultiplayerPeer
var local := []
var server := false
var rate := {}
var pending := {}

func start(mode: String, address: String, port: int) -> Error:
	server = mode != "join"
	if mode == "solo":
		return OK
	peer = ENetMultiplayerPeer.new()
	peer.peer_connected.connect(_connected)
	peer.peer_disconnected.connect(_departed)
	if server:
		return peer.create_server(port, 15)
	return peer.create_client(address, port)

func _connected(id: int) -> void:
	if server:
		pending[id] = Time.get_ticks_msec() + 8000
	elif id == 1:
		connected.emit()

func _departed(id: int) -> void:
	pending.erase(id)
	rate.erase(id)
	if server:
		departed.emit(id)
	else:
		lost.emit()

func send(target: int, message: Dictionary, reliable := true) -> void:
	if server and target == 1:
		local.append(message)
	elif peer and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		peer.set_target_peer(target)
		peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
		peer.put_packet(JSON.stringify(message).to_utf8_buffer())

func poll() -> void:
	while not local.is_empty():
		received.emit(1, local.pop_front())
	if not peer:
		return
	peer.poll()
	for id in pending.keys():
		if Time.get_ticks_msec() > pending[id]:
			pending.erase(id)
			peer.disconnect_peer(id)
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		if not server:
			lost.emit()
		return
	for i in mini(256, peer.get_available_packet_count()):
		var id := peer.get_packet_peer()
		var bytes := peer.get_packet()
		if (server and id <= 1) or (not server and id != 1):
			continue
		var second := Time.get_ticks_msec() / 1000.0
		if not rate.has(id) or second - rate[id].start >= 1:
			rate[id] = {"start": second, "count": 0}
		rate[id].count += 1
		if rate[id].count > 100 or bytes.size() > (8192 if server and pending.has(id) else 1024 if server else 16384):
			continue
		var parsed := JSON.new()
		if parsed.parse(bytes.get_string_from_utf8()) == OK and parsed.data is Dictionary:
			received.emit(id, parsed.data)

func close() -> void:
	local.clear()
	if peer:
		peer.close()
		peer = null
