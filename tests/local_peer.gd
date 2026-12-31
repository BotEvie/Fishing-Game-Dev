extends SceneTree

# Both game windows open the same profile directory, just like two normal launches.
var game
var host := false
var folder: String
var port: String

func _initialize() -> void:
	call_deferred("run")

func fail(reason: String) -> void:
	printerr("FAIL ",reason)
	quit(1)

func connect_window() -> void:
	game.ui.connect_page("host" if host else "join")
	var fields: Array = game.ui.column.find_children("*","LineEdit",false,false)
	fields[0].text = "Pine" if host else "Willow"
	fields.back().text = port
	for button in game.ui.column.find_children("*","Button",false,false):
		if button.text==("Start hosting" if host else "Connect"):
			button.pressed.emit()
			return

func run() -> void:
	var args := OS.get_cmdline_user_args()
	host = args[0]=="host"
	port = args[1]
	folder = args[3].path_join("local")
	game = load("res://scenes/bootstrap/main.tscn").instantiate()
	root.add_child(game)
	game.store = ProfileStore.new(folder)
	game.store.load_profile()
	game.ui.store = game.store
	var original: String = game.store.data.id
	connect_window()
	var first := ""
	var left := false
	for tick in 660:
		await physics_frame
		if not game.session:
			fail(game.ui.hint.text)
			return
		if host and tick==4:
			print("LISTENING")
		if game.session.actors.size()!=2:
			if first and host:
				left = true
			continue
		if host:
			if not first:
				first = original
			elif left:
				if game.store.data.name!="Pine" or not game.store.save():
					fail("guest overwrote host save")
					return
				for i in 12:
					await physics_frame
				print("PASS host kept profile through local guest reconnect")
				game.finish()
				quit()
				return
		elif not first:
			first = game.store.data.id
			if first==original or game.store.data.name!="Willow" or game.store.folder==folder:
				fail("guest did not receive its own profile")
				return
			game.finish()
			for i in 35:
				await physics_frame
			if game.store.data.id!=original or game.store.data.name!="Pine":
				fail("primary character not restored")
				return
			connect_window()
		else:
			if game.store.data.id!=first or game.store.data.name!="Willow":
				fail("guest identity changed")
				return
			print("PASS guest joined twice with independent persistent profile")
			game.finish()
			quit()
			return
	fail("local connection timed out")
