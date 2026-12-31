extends SceneTree

var session := GameSession.new()
var store: ProfileStore
var server := false
var joined_at := 0
var started := 0
var finished := false
var left := false
var market := false
var interrupted := false
var done := false
var folder: String
var requested := false

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	server = args[0]=="host"
	interrupted = args[2]=="cast-leave"
	folder = "user://tests/online-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	store = ProfileStore.new(folder)
	store.load_profile()
	market = args[2]=="market"
	if market:
		store.data.game.shop.coins = 10
	store.save()
	root.add_child(Landing.new())
	root.add_child(session)
	session.fishing.store = store
	session.ended.connect(_fail)
	session.transport.departed.connect(func(_id): left = true)
	if not market:
		session.fishing.updated.connect(_fail)
	session.fishing.landed.connect(_landed)
	session.start(args[0],"127.0.0.1",int(args[1]),store.data)
	if server and session.failure.is_empty():
		print("LISTENING")

func _fail(reason: String) -> void:
	printerr("FAIL ",reason)
	done = true
	quit(1)

func _landed(row: Dictionary, first: Array, _best: Array) -> void:
	var saved := ProfileStore.new(folder).load_profile()
	if row.count!=1 or first.size()!=1 or saved.game.bag.size()!=1 or saved.game.rev!=2 or saved.game.stock.size()!=1:
		_fail("unexpected settlement")
		return
	# A stale packet after settlement cannot reopen the cast or re-award it.
	session.transport.send(1,{"type":"steps","session":session.session_id,"rev":1,"offset":0,"samples":[[]]})
	finished = true

func _physics_process(_dt: float) -> bool:
	if done or not session.ready_to_play:
		return false
	if session.frame>700:
		_fail("timeout "+str(session.fishing.pending))
		return false
	if not joined_at and session.actors.size()==2:
		joined_at = session.frame
	if not joined_at:
		return false
	var t := session.frame-joined_at
	if market:
		market_step(t)
		return false
	if t<125:
		session.move = Vector2(0.16,-0.98) if not server else Vector2.UP
		return false
	session.move = Vector2.ZERO
	if t<150:
		return false
	var channel := session.fishing
	if not requested:
		requested = true
		if interrupted and server:
			return false
		channel.request("cast","Tracking" if interrupted else "Spear")
	var sim := channel.local
	if sim and not channel.awaiting_end:
		started += 1
		channel.step(false,0.5,sim.shadow if sim.stage==FishingTrial.Stage.AIM else null)
	if not server and ((finished and t>345) or (interrupted and started>20)):
		var saved := ProfileStore.new(folder).load_profile()
		if interrupted and (saved.game.bait.Worm!=29 or saved.game.rev!=1 or not saved.game.bag.is_empty()):
			_fail("disconnect did not preserve the single debit")
			return false
		_pass("guest","disconnect after debit" if interrupted else "private catch and reload")
	if server and left and session.actors.size()==1 and (finished or interrupted):
		var saved := ProfileStore.new(folder).load_profile()
		if not channel.active.is_empty() or channel.profiles.size()!=1 or saved.game.bag.size()!=(0 if interrupted else 1):
			_fail("guest state leaked")
			return false
		_pass("host","abandoned cast cleanup" if interrupted else "independent catch and duplicate suppression")
	return false

func _pass(role: String, title: String) -> void:
	print("PASS ",role," ",title)
	done = true
	session.queue_free()
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	quit()

func market_step(t: int) -> void:
	session.move = Vector2.LEFT if t<(56 if server else 34) else Vector2.ZERO
	if t<85:
		return
	var channel := session.fishing
	if not requested:
		requested = true
		channel.request("buy","worm" if server else "fiber")
		# Duplicate the request with its original revision.
		channel._send(1,channel.pending.duplicate(true))
		return
	if t<145 or channel.busy():
		return
	var saved: Dictionary = ProfileStore.new(folder).load_profile().game
	if saved.rev!=1 or saved.shop.coins!=(8 if server else 6) or saved.fiber!=(0 if server else 1) or saved.bait.Worm!=(31 if server else 30):
		_fail("incorrect balance or inventory "+str(session.actors[session.own_id].position))
		return
	if server and not finished and channel.profiles.size()==2:
		for id in channel.profiles:
			if channel.profiles[id].rev!=1 or channel.profiles[id].shop.coins!=(8 if id==1 else 6):
				_fail("projection mismatch")
				return
		finished = true
	if not server and t>190:
		_pass("guest","private purchase saved once")
	elif server and left and finished:
		_pass("host","independent balances and stale requests ignored")
