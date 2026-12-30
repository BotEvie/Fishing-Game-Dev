extends SceneTree

const S := FishingTrial.Stage
var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	if ok:
		passed += 1
		print("PASS ",title)
	else:
		failed += 1
		printerr("FAIL ",title)

func pointer(pos: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = pos
	event.global_position = pos
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	root.push_input(event,true)
	Input.flush_buffered_events()

func click(pos: Vector2) -> void:
	pointer(pos,true)
	pointer(pos,false)
	await process_frame
	await process_frame

func key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		root.push_input(event,true)
		Input.flush_buffered_events()
	await process_frame
	await process_frame

func run() -> void:
	change_scene_to_file("res://scenes/bootstrap/main.tscn")
	await scene_changed
	await process_frame
	await process_frame
	var menu = current_scene.ui.column
	for button in menu.get_children():
		if button is Button and button.text=="Fishing lab":
			await click(button.get_global_rect().get_center())
			break
	await process_frame
	check(current_scene and current_scene.name=="FishingLab","menu enters fishing lab")
	if failed:
		quit(1)
		return
	var lab = current_scene
	var sim: FishingTrial = lab.sim
	await click(lab.action_button.get_global_rect().get_center())
	check(sim.stage==S.DEPLOY and sim.presses==0,"cast click consumed")
	for i in 300:
		if sim.stage==S.BITE:
			break
		await physics_frame
	await click(lab.display.center())
	check(sim.stage==S.TRACK and sim.presses==1,"playfield click hooks")
	var motion := InputEventMouseMotion.new()
	motion.position = lab.display.center()+Vector2.RIGHT*100
	motion.global_position = motion.position
	root.push_input(motion,true)
	Input.flush_buffered_events()
	check(sim.marker>0.6,"mouse steers marker")
	await key(KEY_ESCAPE)
	check(sim.stage==S.IDLE and sim.records.size()==1,"escape cancels active attempt")
	for i in [1,2,3,4,5]:
		await click(lab.controls[i].get_global_rect().get_center())
		await key(KEY_SPACE)
		check(sim.mode==i and sim.stage==S.DEPLOY,"select and deploy "+sim.MODES[i])
		if i==3:
			var down := false
			for frame in 240:
				if sim.stage==S.TRACK:
					break
				if sim.stage==S.FLY and frame%10==0:
					down = sim.marker>=0.5
					pointer(lab.display.center(),down)
				await physics_frame
			check(sim.stage==S.TRACK,"click-controlled fly reaches moving zone")
			var start := sim.marker
			pointer(lab.display.center(),true)
			root.push_input(motion,true)
			check(sim.marker==start,"mouse motion does not steer hooked fly")
			for frame in 6:
				await physics_frame
			var left := sim.marker
			pointer(lab.display.center(),false)
			for frame in 6:
				await physics_frame
			check(left<start and sim.marker>left,"hooked fly obeys mouse hold and release")
		if i==5:
			for frame in 150:
				if sim.stage==S.AIM:
					break
				await physics_frame
			await click(lab.display.center()+sim.shadow*TrialDisplay.UNIT)
			check(sim.stage==S.IDLE and sim.records.back().count==1,"spear screen hit")
		else:
			var previous_presses := sim.presses
			await click(lab.action_button.get_global_rect().get_center())
			check(sim.stage==S.IDLE and sim.records.back().presses==previous_presses,"cancel click consumed")
	await click(lab.controls[6].get_global_rect().get_center())
	await key(KEY_SPACE)
	check(sim.stage==S.IDLE and lab.overlay!=null,"setup blocks world input")
	await key(KEY_ESCAPE)
	await click(lab.controls[7].get_global_rect().get_center())
	check(lab.overlay!=null and sim.records.size()==6,"results available")
	var message := Label.new()
	lab._save_log(message)
	var path := message.text.trim_prefix("Saved in ")
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(rows is Array and rows.size()==6 and rows.back().technique=="Spear" and rows.back().count==1,"log round trip")
	if path.begins_with("user://fishing-trials-"):
		DirAccess.remove_absolute(path)
	message.free()
	await key(KEY_ESCAPE)
	await click(lab.controls[8].get_global_rect().get_center())
	await process_frame
	check(current_scene and current_scene.name=="Bootstrap","return to menu")
	print("RESULT ",passed," passed, ",failed," failed, 0 skipped")
	quit(1 if failed else 0)
