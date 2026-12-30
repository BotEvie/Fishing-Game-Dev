extends SceneTree

const S := FishingTrial.Stage
var passed := 0
var failed := 0
var game
var folder := "user://tests/pier-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
var discoveries := []
var catches := 0
var valid_discoveries := true

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	if ok:
		passed += 1
		print("PASS ",title)
	else:
		failed += 1
		printerr("FAIL ",title)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func tap(key: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.pressed = down
		e.keycode = key
		e.physical_keycode = key
		root.push_input(e,true)
	await frames(3)

func _caught(row: Dictionary, first: Array, _best: Array) -> void:
	catches += row.count
	for key in first:
		valid_discoveries = valid_discoveries and not key in discoveries and game.store.data.game.book[key].count>0
		discoveries.append(key)

func play(mode: int) -> void:
	var view = game.fishing_view
	var before: int = game.store.data.game.bag.size()
	view._select(mode)
	view._action()
	for i in 1400:
		await physics_frame
		if not game.session or not game.session.fishing.busy():
			break
		var sim: FishingTrial = view.sim
		match sim.stage:
			S.BITE: view._press(Vector2.ZERO)
			S.TRACK:
				if sim.direct_steering():
					sim.steer(sim.attempt,sim.zone)
				else:
					view.held = sim.marker>=sim.zone
			S.FLY:
				view.held = sim.marker>=0.5
			S.CIRCLE:
				if sim.in_arc() and floori(sim.time/sim.lap_time())!=sim.last_lap:
					view._press(Vector2.ZERO)
			S.NET:
				if i%10==0:
					view._press(sim.floats[(i/10)%4])
			S.AIM: view._press(sim.shadow)
	check(game.session!=null and game.store.data.game.bag.size()>before and view.heading.text.begins_with("Landed"),"saved "+FishingTrial.MODES[mode])

func run() -> void:
	game = load("res://scenes/bootstrap/main.tscn").instantiate()
	root.add_child(game)
	game.store = ProfileStore.new(folder)
	game.store.load_profile()
	game.ui.store = game.store
	game.start("solo","",0)
	await frames(5)
	var session: GameSession = game.session
	session.fishing.landed.connect(_caught)
	session.fishing.request("cast","Relaxed")
	await frames(3)
	check(not session.fishing.busy() and game.store.data.game.rev==0,"out of range denied")
	session.actors[1].position.z = -3
	await tap(KEY_E)
	check(game.fishing_view!=null and game.fishing_view.controls[4].disabled,"pond station opens via interact")
	game.fishing_view._action()
	await frames(5)
	await tap(KEY_ESCAPE)
	check(game.store.data.game.bait.Worm==29 and game.store.data.game.xp==0 and not session.fishing.busy(),"cancel keeps only the debit")
	for m in [0,1,2,3]:
		await play(m)
	check(catches==4 and game.store.data.game.bait.Worm==26 and game.store.data.game.bait["Dry fly"]==29,"all rod and fly costs")
	await tap(KEY_Q)
	check(game.journal!=null and game.journal.p.bag.size()==4,"journal while fishing")
	game.journal.show_tab(2)
	session.fishing.request("learn","pockets")
	await frames(4)
	check(game.journal.p.skills.pockets==1 and Progression.capacity(game.journal.p)==16,"skill point transaction")
	game.journal.show_tab(3)
	session.fishing.request("gear")
	await frames(4)
	check(game.journal.p.gear,"equipped tuned kit")
	await tap(KEY_ESCAPE)
	await tap(KEY_ESCAPE)
	check(game.fishing_view==null and game.ui.screen=="game","return to walking")
	session.actors[1].position.z = -7
	await tap(KEY_E)
	check(game.fishing_view.controls[3].disabled and not game.fishing_view.controls[4].disabled,"coastal eligibility")
	await play(4)
	await play(5)
	await tap(KEY_ESCAPE)
	await tap(KEY_Q)
	var id: String = game.journal.p.bag[0].id
	game.journal._release(id)
	check(game.journal.p.bag.size()==catches,"first release click asks for confirmation")
	game.journal._release(id)
	await frames(5)
	check(game.journal.p.bag.size()==catches-1,"confirmed release")
	await tap(KEY_Q)
	game.finish()
	await frames(3)
	var saved := ProfileStore.new(folder).load_profile()
	check(valid_discoveries and discoveries.size()>=2,"unique discoveries follow commit")
	check(saved.game==JSON.parse_string(JSON.stringify(game.store.data.game)) and saved.game.bag.size()==catches-1,"complete progression survives reload")
	game.store.load_profile()
	game.start("solo","",0)
	await frames(4)
	game.session.actors[1].position.z = -3
	await tap(KEY_E)
	game.session.fishing.landed.connect(_caught)
	await play(5)
	check(game.store.data.game.rev==saved.game.rev+2 and game.store.data.game.gear,"rejoin from disk with equipped gear")
	game.finish()
	await frames(2)
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	print("RESULT ",passed," passed, ",failed," failed, 0 skipped")
	quit(1 if failed else 0)
