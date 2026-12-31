extends Node

var store := ProfileStore.new()
var primary_store: ProfileStore
var ui := LandingUI.new()
var session: GameSession
var orbit: Orbit
var fishing_view
var journal: AnglerJournal
var market: LandingMarket
var merchant: MerchantUI
var preview := Node3D.new()
var menu_camera := Camera3D.new()

func _ready() -> void:
	if OS.is_debug_build() and "--guest" in OS.get_cmdline_user_args():
		store = ProfileStore.new(store.local_guest_path())
	store.load_profile()
	store.bind_actions()
	add_child(Landing.new())
	add_child(preview)
	var model := preload("res://scenes/player/angler.tscn").instantiate() as Angler
	preview.add_child(model)
	model.setup("Angler",true,true)
	model.position = Vector3(0,0,-3)
	model.heading = -0.22
	preview.add_child(menu_camera)
	menu_camera.position = Vector3(1.8,1.48,0.1)
	menu_camera.fov = 43
	menu_camera.look_at(Vector3(-1.15,0.89,-2.34))
	add_child(ui)
	ui.store = store
	ui.play.connect(start)
	ui.leave.connect(finish)
	ui.resume.connect(resume)
	ui.menu(store.notice)

func start(kind: String, address: String, port: int, nickname := "") -> void:
	if session:
		return
	if kind=="join" and store.needs_local_guest(address):
		primary_store = store
		store = ProfileStore.new(primary_store.local_guest_path())
		store.load_profile()
		store.bind_actions()
		ui.store = store
	if nickname:
		store.data.name = nickname
	# A rejected join must never advance the active player's save revision.
	var saved := kind!="join" and store.save()
	preview.hide()
	market = LandingMarket.new()
	market.store = store
	add_child(market)
	ui.mode = kind
	ui.panel("connecting")
	ui.label(ui.column,"Connecting…",28)
	ui.button(ui.column,"Cancel",finish)
	session = GameSession.new()
	session.fishing.store = store
	add_child(session)
	session.ended.connect(finish)
	session.feedback.connect(ui.notify)
	session.fishing.updated.connect(func(text):
		if ui.screen=="game":
			ui.notify(text))
	session.joined.connect(func():
		orbit = Orbit.new()
		add_child(orbit)
		resume()
		if saved or (kind=="join" and store.save()):
			ui.notify("Fish at the pier. Visit Pip on the left to sell and craft.")
		else:
			ui.notify("Profile could not be saved. Changes are temporary."))
	session.start(kind,address,port,store.data)

func finish(message := "") -> void:
	if merchant:
		merchant.queue_free()
		merchant = null
	if market:
		market.queue_free()
		market = null
	if fishing_view:
		fishing_view.queue_free()
		fishing_view = null
	if journal:
		journal.queue_free()
		journal = null
	if session:
		session.queue_free()
		session = null
	if orbit:
		orbit.queue_free()
		orbit = null
	if primary_store:
		store = primary_store
		primary_store = null
		store.load_profile()
		store.bind_actions()
		ui.store = store
	preview.show()
	menu_camera.current = true
	ui.menu(message)

func resume() -> void:
	session.set_physics_process(true)
	ui.hud()

func pause() -> void:
	session.move = Vector2.ZERO
	session.sprint = false
	if session.mode == "solo":
		session.set_physics_process(false)
	ui.pause_menu()

func open_journal() -> void:
	if journal or session.fishing.busy():
		return
	session.move = Vector2.ZERO
	ui.clear("journal")
	if fishing_view:
		fishing_view.journal_open = true
	journal = AnglerJournal.new()
	journal.channel = session.fishing
	journal.closed.connect(func():
		journal = null
		if fishing_view:
			ui.clear("fishing")
			fishing_view.journal_open = false
			fishing_view._refresh()
		else:
			resume())
	add_child(journal)

func interact() -> void:
	var avatar: Angler = session.actors[session.own_id]
	if session.fishing.busy():
		return
	var site := Tackle.nearby(avatar.position)
	if site and not avatar.state in ["sit","dodge"]:
		session.move = Vector2.ZERO
		session.sprint = false
		if site=="stall":
			ui.clear("merchant")
			merchant = MerchantUI.new()
			merchant.channel = session.fishing
			merchant.closed.connect(func():
				merchant = null
				resume())
			add_child(merchant)
		else:
			session.fishing.request("gather",site)
		return
	var water := FishingChannel.water_at(avatar.position)
	if water.is_empty() or avatar.state in ["sit","dodge"]:
		session.action("interact")
		return
	session.move = Vector2.ZERO
	session.sprint = false
	ui.clear("fishing")
	session.hide()
	fishing_view = preload("res://scenes/fishing/lab.tscn").instantiate()
	fishing_view.get_node("Landing").free()
	fishing_view.channel = session.fishing
	fishing_view.spot = water
	fishing_view.leaving.connect(func():
		fishing_view.queue_free()
		fishing_view = null
		session.show()
		orbit.camera.current = true
		resume())
	fishing_view.browse.connect(open_journal)
	add_child(fishing_view)
	fishing_view.get_node("Camera").current = true

func _input(event: InputEvent) -> void:
	if merchant:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			merchant.dismiss()
		return
	if journal:
		if event.is_action_pressed("journal") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			journal.dismiss()
		return
	if fishing_view:
		return
	if ui.screen=="game" and event.is_action_pressed("journal"):
		get_viewport().set_input_as_handled()
		open_journal()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if ui.remap:
			get_viewport().set_input_as_handled()
			var key: int = event.physical_keycode
			if key == KEY_ESCAPE:
				ui.settings(session != null)
			elif int(key) in store.data.keys.values().map(func(k): return int(k)):
				ui.hint.text = "Already assigned. Press another key or Esc."
			elif key > 0:
				store.data.keys[ui.remap] = int(key)
				ui.settings(session != null)
			return
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			match ui.screen:
				"connect": ui.menu()
				"connecting": finish()
				"options": ui.finish_settings(session != null)
				"game": pause()
				"pause": resume()
			return
	if ui.screen != "game" or not session or not session.actors.has(session.own_id):
		return
	if event is InputEventMouseMotion:
		orbit.orbit(event.relative,store.data)
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if ui.prompt.visible:
					interact()
			MOUSE_BUTTON_WHEEL_UP: orbit.spring.spring_length = maxf(2.6,orbit.spring.spring_length-0.45)
			MOUSE_BUTTON_WHEEL_DOWN: orbit.spring.spring_length = minf(7,orbit.spring.spring_length+0.45)
	for action in ["sit","dodge","interact"]:
		if event.is_action_pressed(action):
			read_motion()
			if action=="interact":
				interact()
			else:
				session.action(action)

func read_motion() -> void:
	var axis := Input.get_vector("left","right","forward","back")
	session.move = axis.rotated(-orbit.yaw)
	session.sprint = Input.is_action_pressed("sprint")

func _physics_process(_dt: float) -> void:
	if ui.screen == "game":
		read_motion()

func _process(dt: float) -> void:
	if ui.screen != "game" or not session.actors.has(session.own_id):
		return
	var avatar: Angler = session.actors[session.own_id]
	orbit.follow(avatar.position)
	ui.status.text = "Cedar Landing    /    " + ("Solo" if session.mode == "solo" else "%s   •   %d/16" % ["Hosting" if session.mode=="host" else "Guest", session.actors.size()])
	var spot := FishingChannel.water_at(avatar.position)
	ui.status.text += "    /    Lv %d    ·    %d/%d slots" % [Progression.level("player",store.data.game.xp),Progression.used(store.data.game),Progression.capacity(store.data.game)]
	ui.prompt.visible = (not spot.is_empty() or session.sign.available(avatar.position)) and not avatar.state in ["dodge","sit"]
	ui.prompt.text = ui.key_name("interact")+"   or click    ·    "+(session.sign.prompt if spot.is_empty() else "Fish at "+Progression.RULES.waters[spot].title)
	ui.status.text += "    ·    %d coins" % store.data.game.shop.coins
	var site := Tackle.nearby(avatar.position)
	if site and not avatar.state in ["dodge","sit"]:
		ui.prompt.visible = true
		ui.prompt.text = ui.key_name("interact")+"   or click    ·    "+("Pip’s Tackle  /  Shop & craft" if site=="stall" else "Gather "+site)
	ui.timer -= dt
	if ui.timer < 0:
		ui.toast.hide()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and ui.screen == "game":
		pause()
