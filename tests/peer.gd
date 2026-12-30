extends SceneTree

var session := GameSession.new()
var host := false
var together := 0
var moved := false
var seated := false
var feedback := false
var disconnected := false
var start_time := 0
var done := false
var host_leaves := false

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	host_leaves = "host-leave" in args
	host = args[0] == "host"
	root.add_child(Landing.new())
	root.add_child(session)
	var profile := ProfileStore.new("user://tests/peer-%d" % OS.get_process_id()).load_profile()
	profile.name = "Cedar" if host else "Reed"
	session.ended.connect(func(reason: String):
		if host_leaves and not host and moved and seated and feedback and reason=="Connection to host lost.":
			print("PASS guest handled host shutdown")
			done = true
			quit()
		else:
			fail(reason))
	session.feedback.connect(func(_text): feedback = true)
	session.transport.departed.connect(func(_id): disconnected = true)
	start_time = Time.get_ticks_msec()
	session.start(args[0],"127.0.0.1",int(args[1]),profile)
	if host and session.failure.is_empty():
		print("LISTENING")

func fail(reason: String) -> void:
	printerr("FAIL ",reason)
	done = true
	quit(1)

func _process(_dt: float) -> bool:
	if done or not start_time:
		return false
	if Time.get_ticks_msec() - start_time > 13000:
		fail(str("timeout ",session.mode," actors ",session.actors.size()," together ",together," moved ",moved," seated ",seated," feedback ",feedback," departed ",disconnected))
	if session.actors.size() == 2:
		together += 1
		for id in session.actors:
			if id != session.own_id:
				var remote: Angler = session.actors[id]
				if remote.title != ("Reed" if host else "Cedar"):
					fail("incorrect remote name")
				moved = moved or remote.position.z < 2.55
				seated = seated or remote.state == "sit"
		if together < 22:
			session.move = Vector2.UP if host else Vector2(0.74,-0.67)
		elif together < 40:
			session.move = Vector2.ZERO
		elif together == 40:
			session.action("interact")
		elif together == 63:
			session.action("sit")
	if host == host_leaves and together > 100 and feedback and moved and seated:
		print("PASS host ended session after mutual replication" if host else "PASS guest received host motion, sit and interaction confirmation")
		session.queue_free()
		done = true
		quit()
	if host and disconnected and session.actors.size() == 1 and feedback and moved and seated:
		print("PASS host received guest motion, sit, interaction confirmation and departure")
		done = true
		quit()
	return false
