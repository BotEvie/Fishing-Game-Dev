class_name FishingChannel
extends RefCounted

# Each side simulates the same fixed steps. Only the owning machine writes a profile.
signal updated(message: String)
signal started(trial: FishingTrial)
signal landed(row: Dictionary, discoveries: Array, records: Array)

const STEP := 1.0/60
var session: Node
var store: ProfileStore
var profiles := {}
var active := {}
var pending := {}
var local: FishingTrial
var samples := []
var sent := 0
var deadline := 0
var awaiting_end := false

static func water_at(pos: Vector3) -> String:
	if absf(pos.x)>1.4 or pos.z > -1 or pos.z < -8.6:
		return ""
	return "coast" if pos.z < -5.5 else "pond"

func busy() -> bool:
	return local!=null or not pending.is_empty()

func _send(id: int, message: Dictionary) -> void:
	message.session = session.session_id
	session.transport.send(id,message)

func request(op: String, key := "", assist := false, group := false) -> void:
	if busy() or not session.ready_to_play:
		return
	if not store or not store.writable:
		updated.emit("Save unavailable. Check your profile before continuing.")
		return
	pending = {"type":"intent","op":op,"key":key,"rev":store.data.game.rev,"assist":assist,"group":group}
	deadline = session.frame+600
	_send(1,pending.duplicate())

func remove(id: int) -> void:
	active.erase(id)
	profiles.erase(id)

func tick() -> void:
	if (not pending.is_empty() or awaiting_end) and session.frame>deadline:
		session.failure = "Fishing confirmation timed out. Rejoin to retry."
	for id in active.keys():
		if session.frame-active[id].opened>60*75:
			active.erase(id)
			_send(id,{"type":"abort"})

func receive(id: int, msg: Dictionary) -> void:
	if not msg.get("session") is String or msg.session!=session.session_id:
		return
	if session.transport.server and profiles.has(id):
		if msg.type=="intent":
			_intent(id,msg)
		elif msg.type=="steps":
			_steps(id,msg)
	if id==1:
		match msg.type:
			"grant": _grant(msg)
			"resolved": _resolve(msg)
			"abort": session.failure = "Fishing session expired. Please rejoin."

func _intent(id: int, msg: Dictionary) -> void:
	var p: Dictionary = profiles[id]
	if not Progression.integer(msg.get("rev")) or msg.rev!=p.rev or active.has(id):
		return
	if not msg.get("op") is String or not msg.get("key") is String or msg.key.length()>64 or not msg.get("assist") is bool or not msg.get("group") is bool:
		return
	var reply := {"type":"grant","op":msg.op,"key":msg.key,"rev":p.rev}
	var next := {}
	if msg.op=="cast":
		var water := water_at(session.actors[id].position)
		var motor: Motor = session.motors[id]
		var mode := FishingTrial.MODES.find(msg.key)
		var day := Progression.today()
		var reason := Progression.blocked(p,mode,water,day)
		if motor.sit or motor.dash>0:
			reason = "Stand still on the pier to fish."
		if reason:
			reply.error = reason
		else:
			next = Progression.deploy(p,mode,water,day)
			reply.roll = randi_range(1,2147483646)
			reply.water = water
			reply.day = day
			var trial := Progression.start_trial(next,water,reply.roll,msg.assist,msg.group)
			active[id] = {"sim":trial,"opened":session.frame,"step":0}
			motor.direction = Vector2.ZERO
	elif msg.op in Tackle.OPS:
		var actor: Angler = session.actors[id]
		if actor.state in ["sit","dodge"] or not Tackle.in_reach(msg.op,msg.key,actor.position):
			reply.error = "Move closer and stand still."
		else:
			reply.at = int(Time.get_unix_time_from_system())
			var exchange := Tackle.exchange(p,msg.op,msg.key,reply.at)
			if exchange.has("error"):
				reply.error = exchange.error
			else:
				next = exchange.game
	else:
		next = Progression.change(p,msg.op,msg.key)
	if next.is_empty():
		if not reply.has("error"):
			reply.error = "That action is unavailable."
	else:
		profiles[id] = next
	_send(id,reply)

func _grant(msg: Dictionary) -> void:
	if pending.is_empty() or not Progression.integer(msg.get("rev")) or msg.rev!=pending.rev:
		return
	if not msg.get("op") is String or not msg.get("key") is String or msg.op!=pending.op or msg.key!=pending.key:
		return
	var req := pending
	pending = {}
	if msg.get("error") is String:
		updated.emit(msg.error.left(96))
		return
	var p: Dictionary = store.data.game
	var next := {}
	var confirmation := "Saved"
	if req.op=="cast":
		if not Progression.integer(msg.get("roll")) or not Progression.integer(msg.get("day")) or absi(int(msg.day)-Progression.today())>1 or not msg.get("water") is String:
			session.failure = "Invalid cast confirmation."
			return
		next = Progression.deploy(p,FishingTrial.MODES.find(req.key),msg.water,int(msg.day))
	elif req.op in Tackle.OPS:
		if not Progression.integer(msg.get("at"),4102444800) or absf(msg.at-Time.get_unix_time_from_system())>300:
			session.failure = "Exchange clock mismatch. Check the system time."
			return
		var exchange := Tackle.exchange(p,req.op,req.key,int(msg.at))
		next = exchange.get("game",{})
		confirmation = exchange.get("message","")
	else:
		next = Progression.change(p,req.op,req.key)
	if not store.commit(req.rev,next):
		session.failure = "Profile update failed. Your previous save is preserved."
		return
	if req.op=="cast":
		local = Progression.start_trial(next,msg.water,int(msg.roll),req.assist,req.group)
		samples.clear()
		sent = 0
		started.emit(local)
	else:
		updated.emit(confirmation)

# Samples contain held state, normalized tracking marker and optional press position.
func step(held: bool, marker: float, click: Variant, cancel := false) -> void:
	if not local or awaiting_end:
		return
	var sample := [held,roundi(clampf(marker,0,1)*10000)]
	if cancel:
		sample = []
	elif click is Vector2:
		sample.append(roundi(clampf(click.x,-10,10)*10000))
		sample.append(roundi(clampf(click.y,-10,10)*10000))
	_apply(local,sample)
	samples.append(sample)
	awaiting_end = local.stage==FishingTrial.Stage.IDLE
	if samples.size()>=4 or awaiting_end:
		_send(1,{"type":"steps","rev":store.data.game.rev,"offset":sent,"samples":samples})
		sent += samples.size()
		samples = []
		if awaiting_end:
			deadline = session.frame+600

static func _apply(sim: FishingTrial, sample: Array) -> bool:
	if sim.stage==FishingTrial.Stage.IDLE:
		return false
	if sample.is_empty():
		sim.cancel(sim.attempt)
		return true
	if not sample.size() in [2,4] or not sample[0] is bool or not Progression.integer(sample[1],10000):
		return false
	if sample.size()==4:
		for i in [2,3]:
			if not ProfileStore.number(sample[i],-100000,100000) or sample[i]!=int(sample[i]):
				return false
		sim.press(sim.attempt,Vector2(sample[2],sample[3])/10000)
	sim.steer(sim.attempt,sample[1]/10000.0)
	sim.advance(STEP,sample[0])
	return true

func _steps(id: int, msg: Dictionary) -> void:
	if not active.has(id):
		return
	var cast: Dictionary = active[id]
	var p: Dictionary = profiles[id]
	if not Progression.integer(msg.get("rev")) or msg.rev!=p.rev or not Progression.integer(msg.get("offset")) or msg.offset!=cast.step:
		return
	var sim: FishingTrial = cast.sim
	if not msg.get("samples") is Array or msg.samples.size()>4 or cast.step+msg.samples.size()>session.frame-cast.opened+12 or water_at(session.actors[id].position)!=sim.water:
		active.erase(id)
		_send(id,{"type":"abort"})
		return
	for sample in msg.samples:
		if not sample is Array or not _apply(sim,sample):
			active.erase(id)
			_send(id,{"type":"abort"})
			return
		cast.step += 1
	if sim.stage!=FishingTrial.Stage.IDLE:
		return
	active.erase(id)
	var row: Dictionary = sim.records.back()
	if row.count:
		var next := Progression.settle(p,p.rev,session.identities[id],row)
		if next.is_empty():
			_send(id,{"type":"abort"})
			return
		profiles[id] = next
	_send(id,{"type":"resolved","rev":p.rev,"ticks":cast.step,"reason":row.reason,"fish":row.fish,"fiber":row.fiber})

func _resolve(msg: Dictionary) -> void:
	if not awaiting_end or not local or not Progression.integer(msg.get("rev")) or msg.rev!=store.data.game.rev:
		return
	var row: Dictionary = local.records.back()
	if not Progression.integer(msg.get("ticks")) or sent!=msg.ticks or not msg.get("fish") is Array or msg.fish!=row.fish or not msg.get("reason") is String or msg.reason!=row.reason or not msg.get("fiber") is bool or msg.fiber!=row.fiber:
		session.failure = "Fishing result mismatch. Please rejoin."
		return
	awaiting_end = false
	local = null
	var first := []
	var best := []
	if row.count:
		var old: Dictionary = store.data.game
		var next := Progression.settle(old,old.rev,store.data.id,row)
		if not store.commit(old.rev,next):
			session.failure = "Could not save catch. Your earlier progress is preserved."
			return
		row.player_gain = int(next.xp-old.xp)
		row.leveled = Progression.level("player",next.xp)>Progression.level("player",old.xp)
		for key in next.book:
			if next.book[key].count>old.book[key].count:
				if not old.book[key].count:
					first.append(key)
				elif next.book[key].mm>old.book[key].mm or next.book[key].g>old.book[key].g:
					best.append(key)
	landed.emit(row,first,best)
