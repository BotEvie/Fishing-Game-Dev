extends SceneTree

var passed := 0
var failed := 0
var messages := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	if ok:
		passed += 1
		print("PASS ",title)
	else:
		failed += 1
		printerr("FAIL ",title)

func write(path: String, content: String) -> void:
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(content)
	f.close()

func profiles() -> void:
	var path := "user://tests/%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var store := ProfileStore.new(path)
	var profile := store.load_profile()
	check(store.needs_local_guest("127.0.0.1") and not ProfileStore.new(store.local_guest_path()).needs_local_guest("127.0.0.1"),"local join uses guest once")
	check(not store.needs_local_guest("192.0.2.123"),"remote join retains main profile")
	check(store.valid(profile) and store.save(),"create schema 3")
	var stale := ProfileStore.new(path)
	stale.load_profile()
	profile.name = "Juniper"
	profile.invert = true
	profile.keys.forward = KEY_I
	check(store.save(),"second generation")
	check(not stale.save(),"stale profile writer rejected")
	var loaded := ProfileStore.new(path)
	var restored := loaded.load_profile()
	check(restored.id == profile.id and restored.name == "Juniper" and restored.invert and restored.keys.forward == KEY_I,"profile round trip")
	restored.keys.forward = KEY_S
	check(not loaded.save(),"duplicate key rejected")
	write(path+"/profile_1.json.tmp","partial")
	check(ProfileStore.new(path).load_profile().revision == 2,"interrupted write ignored")
	write(path+"/profile_1.json","{")
	loaded = ProfileStore.new(path)
	check(loaded.load_profile().revision == 1 and loaded.notice != "","recover prior generation")
	check(loaded.save(),"repair damaged generation")
	write(path+"/profile_0.json",'{"schema":4}')
	loaded = ProfileStore.new(path)
	loaded.load_profile()
	check(not loaded.save(),"preserve future schema")
	write(path+"/profile_0.json","null")
	write(path+"/profile_1.json","[]")
	loaded = ProfileStore.new(path)
	check(loaded.valid(loaded.load_profile()) and not loaded.save(),"both generations malformed")
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func run() -> void:
	profiles()
	var game = load("res://scenes/bootstrap/main.tscn").instantiate()
	root.add_child(game)
	await frames(2)
	check(game.ui.screen == "menu" and game.menu_camera.current,"menu bootstrap")
	game.store = ProfileStore.new("user://tests/solo-%d" % OS.get_process_id())
	game.store.load_profile()
	game.store.bind_actions()
	game.ui.store = game.store
	game.ui.connect_page("host")
	game.ui.connect_page("join")
	game.ui.menu()
	game.start("solo","",0)
	await frames(4)
	var s: GameSession = game.session
	check(s.ready_to_play and s.transport.peer == null and s.actors.size()==1,"offline session without socket")
	var actor: Angler = s.actors[1]
	var m: Motor = s.motors[1]
	check(game.orbit.camera.current and game.ui.screen == "game","orbit camera active")
	game.orbit.orbit(Vector2(0,5000),s.profile)
	check(is_equal_approx(game.orbit.pitch,-1.14),"camera pitch clamp")
	game.orbit.pitch = -0.27
	s.feedback.connect(func(_msg): messages += 1)
	s.action("interact")
	await frames(3)
	check(messages==1,"sign interaction")
	await frames(9)
	var click_sign := InputEventMouseButton.new()
	click_sign.button_index = MOUSE_BUTTON_LEFT
	click_sign.pressed = true
	game._input(click_sign)
	await frames(2)
	check(messages==2,"left-click interaction")

	s._receive(1,{"type":"act","action":"interact","session":s.session_id,"seq":s.seq})
	await frames(9)
	s._receive(1,{"type":"act","action":"interact","session":s.session_id,"seq":s.sequences[1].act})
	check(messages==2,"rate limit and replay suppression")
	s._receive(999,{"type":"move","session":s.session_id,"x":1,"z":0,"seq":500,"sprint":true})
	s._receive(1,{"type":"move","session":"bad","x":1,"z":0,"seq":500,"sprint":true})
	s._receive(1,{"type":"move","session":s.session_id,"x":4,"z":0,"seq":500,"sprint":true})
	check(m.direction == Vector2.ZERO and s.sequences[1].move < 500,"sender, session and range validation")
	var wrong := {"type":"hello","version":"old","id":s.profile.id,"name":"Wrong","game":s.profile.game}
	s._receive(45,wrong)
	wrong.version = GameSession.VERSION
	s._receive(46,wrong)
	check(s.actors.size()==1,"version and duplicate join rejected")
	var z := actor.position.z
	Input.action_press("forward")
	await frames(12)
	var walk := z-actor.position.z
	check(walk>0.4 and actor.state=="walk","walk")
	z = actor.position.z
	Input.action_press("sprint")
	await frames(12)
	var sprint_distance := z-actor.position.z
	check(z-actor.position.z > walk*1.4 and actor.state=="run","sprint")
	Input.action_release("sprint")
	Input.action_release("forward")
	await frames(2)
	z = actor.position.z
	s.action("dodge")
	await frames(4)
	check(actor.state=="dodge" and not m.action("dodge"),"forward dodge and cooldown")
	await frames(8)
	check(z-actor.position.z > sprint_distance*2.0,"first 12 roll ticks exceed twice sprint distance")
	await frames(11)
	check(z-actor.position.z>3.6 and actor.state=="idle","roll ends after burst")
	s.action("interact")
	await frames(8)
	check(messages == 2,"out of reach denied")
	s.action("sit")
	await frames(4)
	check(actor.state=="sit" and not m.action("dodge"),"sit blocks dodge")
	game.pause()
	game.ui.settings(true)
	var seq := s.seq
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	game._input(click)
	await frames(3)
	check(seq == s.seq and not s.is_physics_processing(),"modal suppresses actions and pauses solo")
	game.ui.select_key("forward")
	var new_key := InputEventKey.new()
	new_key.physical_keycode = KEY_I
	new_key.keycode = KEY_I
	new_key.pressed = true
	game._input(new_key)
	game.ui.finish_settings(true)
	check(InputMap.action_has_event("forward",new_key),"rebind and apply settings")
	game.resume()
	await frames(6)
	s.action("sit")
	await frames(3)
	check(actor.state=="idle","stand and resume")
	Input.action_press("forward")
	await frames(155)
	Input.action_release("forward")
	check(actor.position.z >= -8.5 and actor.position.z < -8.0,"pier boundary")
	game.finish()
	await frames(3)
	check(game.session==null and game.menu_camera.current and game.ui.screen=="menu","clean teardown")
	for file in DirAccess.get_files_at(game.store.folder):
		DirAccess.remove_absolute(game.store.folder.path_join(file))
	DirAccess.remove_absolute(game.store.folder)
	print("RESULT ",passed," passed, ",failed," failed, 0 skipped")
	quit(1 if failed else 0)
