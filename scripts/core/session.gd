class_name GameSession
extends Node3D

signal ended(reason: String)
signal feedback(message: String)
signal joined

const VERSION := "3/woodland-3/3"
const STATES := ["idle", "walk", "run", "dodge", "sit"]
var fishing := FishingChannel.new()
var transport := SessionTransport.new()
var mode: String
var profile: Dictionary
var actors := {}
var motors := {}
var identities := {}
var sequences := {}
var own_id := 1
var session_id := ""
var ready_to_play := false
var failure := ""
var elapsed := 0.0
var snapshot_time := 0.0
var frame := 0
var seq := 0
var last_snapshot := -1
var move := Vector2.ZERO
var sprint := false
var sign := Interaction.new(Vector3(1.6, 0, 2.1), "Read trail sign", "Cedar Landing   •   Follow the boardwalk to the lake.")
var actor_scene := preload("res://scenes/player/angler.tscn")

func start(kind: String, address: String, port: int, local_profile: Dictionary) -> void:
	fishing.session = self
	mode = kind
	profile = local_profile
	transport.received.connect(_receive)
	transport.connected.connect(_hello)
	transport.departed.connect(_remove)
	transport.lost.connect(func(): failure = "Connection to host lost.")
	if transport.start(kind, address, port) != OK:
		failure = "Could not open session. Check address and UDP port."
		return
	if transport.server:
		session_id = Crypto.new().generate_random_bytes(16).hex_encode()
		_hello()

func _hello() -> void:
	transport.send(1, {"type":"hello", "version":VERSION, "id":profile.id, "name":profile.name,"game":profile.game})

func _spawn(id: int, title: String, pos: Vector3) -> void:
	var actor := actor_scene.instantiate() as Angler
	add_child(actor)
	actor.position = pos
	actor.setup(title, id == own_id, transport.server)
	actors[id] = actor

func _remove(id: int) -> void:
	if actors.has(id):
		actors[id].queue_free()
		actors.erase(id)
	fishing.remove(id)
	motors.erase(id)
	sequences.erase(id)
	identities.erase(id)

func _admit(sender: int, msg: Dictionary) -> void:
	if identities.has(sender):
		return
	var reason := ""
	if not msg.get("version") is String or msg.version != VERSION:
		reason = "Different game version."
	elif identities.size() >= 16:
		reason = "Session full."
	elif not msg.get("id") is String or msg.id.length() != 32 or not msg.id.is_valid_hex_number() or not msg.get("name") is String or not ProfileStore.valid_name(msg.name):
		reason = "Invalid profile."
	elif not Progression.valid(msg.get("game")):
		reason = "Invalid progression data."
	elif msg.id in identities.values():
		reason = "This character is already connected."
	if reason:
		transport.send(sender, {"type":"error","message":reason})
		return
	var pos := Vector3.ZERO
	for i in 16:
		pos = Vector3(-(i % 4) * 1.25, 0, 3.2 + floori(i / 4.0) * 1.3)
		var clear := true
		for actor in actors.values():
			if actor.position.distance_to(pos) < 0.8:
				clear = false
		if clear:
			break
		if i == 15:
			transport.send(sender, {"type":"error","message":"Spawn area busy. Please retry."})
			return
	transport.pending.erase(sender)
	identities[sender] = msg.id
	fishing.profiles[sender] = msg.game.duplicate(true)
	motors[sender] = Motor.new()
	sequences[sender] = {"move":0, "act":0, "time":-1.0}
	_spawn(sender, msg.name, pos)
	transport.send(sender, {"type":"welcome", "session":session_id, "peer":sender})

func _receive(sender: int, msg: Dictionary) -> void:
	var kind: Variant = msg.get("type")
	if not kind is String:
		return
	if ready_to_play and kind in ["intent","steps","grant","resolved","abort"]:
		fishing.receive(sender,msg)
	elif transport.server and kind == "hello":
		_admit(sender, msg)
	elif transport.server and kind in ["move", "act"]:
		_command(sender, msg)
	elif sender == 1:
		if kind == "error" and not ready_to_play and msg.get("message") is String:
			failure = msg.message.left(100)
		elif kind == "welcome" and not ready_to_play and msg.get("session") is String and msg.session.length() == 32 and ProfileStore.number(msg.get("peer"),1,2147483647) and msg.get("peer") == (1 if transport.server else transport.peer.get_unique_id()):
			own_id = int(msg.peer)
			session_id = msg.session
			ready_to_play = true
			joined.emit()
		elif ready_to_play and msg.get("session") is String and msg.session == session_id:
			if kind == "world" and not transport.server:
				_snapshot(msg)
			elif kind == "feedback" and msg.get("message") is String:
				feedback.emit(msg.message.left(128))

func _command(sender: int, msg: Dictionary) -> void:
	if fishing.active.has(sender) or not motors.has(sender) or not msg.get("session") is String or msg.session != session_id:
		return
	var last: Dictionary = sequences[sender]
	var motor: Motor = motors[sender]
	if not ProfileStore.number(msg.get("seq"), 1, 2147483647) or msg.seq != int(msg.seq) or msg.seq <= last[msg.type]:
		return
	if msg.type == "move":
		if not ProfileStore.number(msg.get("x"), -1, 1) or not ProfileStore.number(msg.get("z"), -1, 1) or not msg.get("sprint") is bool:
			return
		motor.direction = Vector2(msg.x, msg.z).limit_length()
		motor.sprint = msg.sprint
		motor.stale = 0
	else:
		if elapsed - last.time < 0.1 or not msg.get("action") in ["sit", "interact", "dodge"]:
			return
		last.time = elapsed
		if msg.action == "interact":
			if sign.available(actors[sender].position) and motor.dash <= 0 and not motor.sit:
				transport.send(sender, {"type":"feedback", "session":session_id, "message":sign.message})
		else:
			motor.action(msg.action)
	last[msg.type] = msg.seq

func _broadcast() -> void:
	if actors.size() < 2:
		return
	var rows := []
	for id in actors:
		var a: Angler = actors[id]
		rows.append([id, a.title, a.position.x, a.position.z, a.heading, a.state, a.gold_cap])
	for id in actors:
		if id != 1:
			transport.send(id, {"type":"world", "session":session_id, "tick":frame, "rows":rows}, false)

func _snapshot(msg: Dictionary) -> void:
	if not ProfileStore.number(msg.get("tick"), 0, 2147483647) or msg.tick <= last_snapshot or not msg.get("rows") is Array or msg.rows.size() > 16:
		return
	var seen := {}
	for row in msg.rows:
		if not row is Array or row.size() != 7 or not row[6] is bool or not ProfileStore.number(row[0], 1, 2147483647) or row[0] != int(row[0]) or seen.has(int(row[0])):
			return
		if not row[1] is String or not ProfileStore.valid_name(row[1]) or not ProfileStore.number(row[2], -25, 25) or not ProfileStore.number(row[3], -25, 25) or not ProfileStore.number(row[4], -4, 4) or not row[5] in STATES:
			return
		seen[int(row[0])] = true
	if not seen.has(own_id):
		return
	last_snapshot = int(msg.tick)
	for row in msg.rows:
		var id := int(row[0])
		var pos := Vector3(row[2], 0, row[3])
		if not actors.has(id):
			_spawn(id, row[1], pos)
		actors[id].target = pos
		actors[id].heading = row[4]
		actors[id].state = row[5]
		actors[id].wear_cap(row[6])
	for id in actors.keys():
		if not seen.has(id):
			_remove(id)

func send_move() -> void:
	seq += 1
	transport.send(1, {"type":"move","session":session_id,"seq":seq,"x":move.x,"z":move.y,"sprint":sprint}, false)

func action(kind: String) -> void:
	if ready_to_play:
		send_move()
		seq += 1
		transport.send(1, {"type":"act","session":session_id,"seq":seq,"action":kind})

func _physics_process(dt: float) -> void:
	elapsed += dt
	frame += 1
	if failure or (elapsed > 10 and not actors.has(own_id)):
		set_physics_process(false)
		ended.emit(failure if failure else "Host did not respond.")
		return
	snapshot_time += dt
	var update := snapshot_time >= 1.0 / 30
	if update:
		snapshot_time = 0
	if ready_to_play and (transport.server or update):
		send_move()
	transport.poll()
	fishing.tick()
	if transport.server:
		for id in motors:
			var motor: Motor = motors[id]
			var a: Angler = actors[id]
			motor.advance(a, dt)
			a.heading = atan2(motor.facing.x, motor.facing.y)
			a.state = motor.state
			a.wear_cap(fishing.profiles[id].shop.cap)
		if update:
			_broadcast()

func _exit_tree() -> void:
	transport.close()
