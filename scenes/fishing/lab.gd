extends Node3D

signal leaving
signal browse
var channel: FishingChannel
var spot := ""
var journal_open := false
var queued_click: Variant = null
var discovery: Label
var notice_time := 0.0

const S := FishingTrial.Stage
const TITLES := ["A   Tracking","B   Timing","C   Relaxed","Fly","Net","Spear"]
const GUIDE := [
	"Follow the moving bracket with your mouse or arrow keys.",
	"Click inside the marked arc. One attempt per revolution.",
	"Hook at the bite. The fish lands %ds after casting.",
	"Hold left click to move left. Release to move right, even after hooking.",
	"Click drifting floats to pull them back inside the shrinking ring.",
	"Watch for a moving shadow. Click inside its outline to throw."
]
var ui := LandingUI.new()
var sim := FishingTrial.new()
var display := TrialDisplay.new()
var pole := Node3D.new()
var spear := Node3D.new()
var sound := AudioStreamPlayer.new()
var selected := 0
var trial_seed := 42
var pro := false
var trained := false
var pond := Node3D.new()
var coast := Node3D.new()
var familiar := false
var assist := false
var group_net := false
var audio_on := true
var spear_coast := true
var controls: Array[Button] = []
var heading: Label
var guide: Label
var counter: Label
var details: Label
var action_button: Button
var overlay: Control
var held := false
var result := ""
var last_stage := S.IDLE
var paused := false

func _ready() -> void:
	$Angler.setup("Angler",true,true)
	$Angler.heading = PI-0.24
	$Angler.rotation.y = $Angler.heading
	add_child(ui)
	add_child(sound)
	ui.clear("lab")
	display.sim = sim
	ui.get_node("Root").add_child(display)
	display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Angler.add_child(pole)
	pole.position = Vector3(-0.28,0.54,0.2)
	pole.rotation.z = 0.21
	pole.rotation.x = 1.14
	Shapes.tube(pole,Vector3.UP*0.99,Vector3(0.048,2.0,0.048),"72442c",0.38)
	Shapes.tube(pole,Vector3.UP*0.18,Vector3(0.074,0.38,0.074),"e5a457")
	Shapes.ball(pole,Vector3(0,0.37,-0.06),Vector3.ONE*0.135,"334144")
	$Angler.add_child(spear)
	spear.position = pole.position
	spear.rotation = Vector3(0.65,0,-0.08)
	Shapes.tube(spear,Vector3.UP*0.63,Vector3(0.049,1.97,0.049),"59371e")
	Shapes.tube(spear,Vector3.UP*1.71,Vector3(0.145,0.36,0.145),"dfdfcb",0.0,5)
	_shorelines()
	_build()
	if channel:
		channel.started.connect(_started)
		channel.landed.connect(_landed)
		channel.updated.connect(_updated)
		discovery = ui.badge("",Vector2(0.5,0),Vector2(0,215),18)
		discovery.hide()
		var saved := int(channel.store.data.game.mode)
		if saved<3:
			saved = Tackle.RODS.find(channel.store.data.game.shop.rod)
		$Angler.wear_cap(channel.store.data.game.shop.cap)
		for i in 3:
			if not _allowed(i):
				controls[i].tooltip_text = "Craft the "+Tackle.DATA.data.items[Tackle.RODS[i]].title+" at Pip’s stall."
		_select(saved if _allowed(saved) else (4 if spot=="coast" else 0))
	else:
		_select(0)

func _shorelines() -> void:
	add_child(pond)
	add_child(coast)
	# Both fixture waters keep the same casting station and sightline.
	for i in 16:
		var location := Vector3(-3.35 + 0.69*sin(i*7.1),-0.41,-8.4-i*0.41)
		var diameter := 0.35+0.19*cos(2.5*i)
		Shapes.tube(pond,location,Vector3(diameter,0.025,diameter),"42814c",1,8)
		if i%4 == 1:
			Shapes.ball(pond,location+Vector3.UP*0.036,Vector3(0.14,0.10,0.14),"ffcfce")
		Shapes.ball(coast,location-Vector3.UP*0.12,Vector3(1.42,0.68+diameter,1.1),"627579" if i%2 else "838e85")
	for i in 7:
		Shapes.ball(coast,Vector3(6.9+i*0.72,-0.53,-12.4-i*0.39),Vector3(1.8,1.3+0.8*sin(i),1.6),"627579")

func _box(anchor: Vector2, offset: Vector2, dimensions: Vector2) -> PanelContainer:
	var box := PanelContainer.new()
	ui.get_node("Root").add_child(box)
	box.anchor_left = anchor.x
	box.anchor_right = anchor.x
	box.anchor_top = anchor.y
	box.anchor_bottom = anchor.y
	box.position = get_viewport().get_visible_rect().size*anchor+offset
	box.size = dimensions
	box.add_theme_stylebox_override("panel",ui.style(ui.DEEP,16,18))
	return box

func _build() -> void:
	var top := _box(Vector2(0.5,0),Vector2(-610,18),Vector2(1220,66))
	var bar := HBoxContainer.new()
	top.add_child(bar)
	bar.add_theme_constant_override("separation",8)
	ui.label(bar," Fishing   " if channel else " Fishing lab   ",23,ui.GOLD)
	for i in TITLES.size():
		var b := ui.button(bar,TITLES[i],_select.bind(i),false,46)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("disabled",ui.style(Color("234b43")))
		b.add_theme_color_override("font_disabled_color",Color("c9e0ce"))
		controls.append(b)
	var extra := [["Setup",_settings],["Results",_results],["Exit",_exit]]
	if channel:
		extra = [["Options",_settings],["Journal",_browse],["Leave",_exit]]
	for pair in extra:
		var b := ui.button(bar,pair[0],pair[1],false,46)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("disabled",ui.style(Color("234b43")))
		b.add_theme_color_override("font_disabled_color",Color("c9e0ce"))
		controls.append(b)
	var meta := _box(Vector2.ZERO,Vector2(30,104),Vector2(280,97))
	var rows := VBoxContainer.new()
	meta.add_child(rows)
	details = ui.label(rows,"",16)
	counter = ui.label(rows,"",15,ui.GOLD)
	var bottom := _box(Vector2(0.5,1),Vector2(-484,-122),Vector2(968,98))
	var line := HBoxContainer.new()
	bottom.add_child(line)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(info)
	heading = ui.label(info,"",23,ui.GOLD)
	guide = ui.label(info,"",17)
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide.custom_minimum_size = Vector2(714,47)
	action_button = ui.button(line,"Cast",_action,true,52)
	action_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	action_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action_button.custom_minimum_size.x = 190
	action_button.focus_mode = Control.FOCUS_NONE

func _water() -> String:
	if channel:
		return spot
	return "coast" if selected==4 or (selected==5 and spear_coast) else "pond"

func _allowed(index: int) -> bool:
	if channel and index<3 and not channel.store.data.game.shop.owned.has(Tackle.RODS[index]):
		return false
	return not channel or FishingTrial.METHODS[index] in sim.rules.waters[spot].methods

func _select(index: int) -> void:
	if sim.stage != S.IDLE or not _allowed(index):
		return
	selected = index
	display.technique = index
	result = ""
	for i in TITLES.size():
		controls[i].add_theme_color_override("font_disabled_color",ui.GOLD if i==index else Color("c9e0ce"))
		controls[i].add_theme_stylebox_override("normal",ui.style(ui.GOLD if i==index else Color("24544b")))
		controls[i].add_theme_color_override("font_color",ui.INK if i==index else ui.CREAM)
	pole.visible = index <= 3
	display.throw_time = 0
	spear.visible = index == 5
	_refresh()

func _action() -> void:
	if channel:
		if channel.awaiting_end or not channel.pending.is_empty():
			return
		if channel.local:
			channel.step(false,0.5,null,true)
			_syncing()
		else:
			discovery.hide()
			channel.request("cast",FishingTrial.MODES[selected],assist,group_net)
			if channel.busy():
				_syncing()
		return
	if sim.stage != S.IDLE:
		sim.cancel(sim.attempt)
		_transition()
		return
	var kit: Dictionary = sim.rules.equipment[sim.METHODS[selected]]
	if not sim.begin(selected,_water(),kit.tool,kit.bait,trial_seed,pro,familiar,assist,group_net,trained):
		result = "Out of bait • refill in Setup"
	else:
		result = ""
		display.throw_time = 0
		held = false
		_transition()
	_refresh()

func _transition() -> void:
	if last_stage == sim.stage:
		return
	last_stage = sim.stage
	match sim.stage:
		S.DEPLOY: _cue(360,0.09)
		S.BITE,S.AIM,S.NET: _cue(1060,0.22)
		S.TRACK:
			if selected==3:
				_cue(1060,0.22)
		S.IDLE:
			var row: Dictionary = sim.records.back()
			if row.count:
				var name_text: String = sim.rules.species[row.fish[0]].title if row.count==1 else "%d fish" % row.count
				result = "Landed %s%s  ·  %.1fs" % [name_text," + fiber" if row.fiber else "",row.seconds]
				_cue(830,0.28)
			else:
				result = "%s  ·  %.1fs" % [row.reason.capitalize(),row.seconds]
				_cue(185,0.14)
			held = false
	_refresh()

func _refresh() -> void:
	pond.visible = _water()=="pond"
	coast.visible = not pond.visible
	var idle := sim.stage == S.IDLE and (not channel or not channel.busy())
	for i in controls.size():
		controls[i].disabled = not idle or (i<TITLES.size() and not _allowed(i))
	action_button.disabled = false
	var kit: Dictionary = sim.rules.equipment[sim.METHODS[selected]]
	var bait_text := "  ·  %s × %d" % [kit.bait,sim.supplies[kit.bait]] if kit.bait else ""
	details.text = "%s   /   Seed %d\n%s%s" % [sim.rules.waters[_water()].title,trial_seed,kit.tool,bait_text]
	if channel:
		var p: Dictionary = channel.store.data.game
		pro = p.gear
		trained = Progression.level("style",p.styles[sim.METHODS[selected]])>1
		familiar = sim.familiar if not idle else false
		bait_text = "  ·  %s × %d" % [kit.bait,p.bait[kit.bait]] if kit.bait else ""
		var tool: String = kit.tool
		if selected<3:
			tool = Tackle.DATA.data.items[Tackle.RODS[selected]].title
			if p.shop.chum>0:
				bait_text = "  ·  Chum × %d" % p.shop.chum
		details.text = "%s    ·    Lv %d\n%s%s" % [sim.rules.waters[spot].title,Progression.level("player",p.xp),tool,bait_text]
	var options := ["Tuned" if pro else "Starter"]
	if channel and selected<4 and channel.store.data.game.shop.reel:
		options.append(Tackle.DATA.data.items[channel.store.data.game.shop.reel].title)
	if trained:
		options.append("Skilled")
	if familiar and selected != 4:
		options.append("Familiar")
	if assist:
		options.append("Assist")
	counter.text = "  ·  ".join(options)
	action_button.text = (["Cast","Cast","Cast","Cast fly","Deploy net","Look for fish"][selected]+"   [Space]") if idle else "Cancel   [Esc]"
	heading.text = result if result else TITLES[selected]+"   /   Ready"
	guide.text = GUIDE[selected] % sim.rules.relaxed_total_seconds if selected == 2 else GUIDE[selected]
	if selected==4 and group_net:
		guide.text = "Click to pull all floats inward. Allow 0.85s between pulls."
	match sim.stage:
		S.DEPLOY: heading.text = "Deploying…" if selected==4 else "Getting ready…" if selected==5 else "Casting…"
		S.WAIT:
			heading.text = "Watch the water" if selected==5 else "Wait for the bite"
			guide.text = "Click when the shadow appears." if selected==5 else "Let the float bob. Click when you see the exclamation mark."
		S.BITE:
			heading.text = "!   Bite   •   Click now"
			guide.text = "Left click or Space to hook the fish."
		S.TRACK:
			heading.text = "Reel in"
			guide.text = GUIDE[0] if sim.direct_steering() else "Follow the moving zone. Hold left click to move left, release to move right."
		S.CIRCLE: heading.text = "Time each click"
		S.REEL:
			heading.text = "Reeling in"
			guide.text = "The fish is hooked. No further input needed."
		S.FLY: heading.text = "Keep the fly steady"
		S.NET: heading.text = "Keep floats inside"
		S.RETRIEVE:
			heading.text = "Lifting the net…"
			guide.text = "The catch depends on time spent inside the ring."
		S.AIM: heading.text = "Aim at the shadow"

func _input(event: InputEvent) -> void:
	if journal_open:
		return
	if channel and event.is_action_pressed("journal") and not overlay and not channel.busy():
		get_viewport().set_input_as_handled()
		_browse()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		if overlay:
			_close()
		elif sim.stage != S.IDLE:
			_action()
		else:
			_exit()
		get_viewport().set_input_as_handled()
		return
	if overlay or paused or (channel and (channel.awaiting_end or not channel.pending.is_empty())):
		return
	if channel and discovery.visible and event is InputEventMouseButton and event.pressed:
		discovery.hide()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		held = false
	if event is InputEventMouseMotion:
		display.pointer = event.position
		if sim.direct_steering():
			sim.steer(sim.attempt,0.5+(event.position.x-display.center().x)/TrialDisplay.BAR)
	if event is InputEventKey and not event.echo and event.keycode==KEY_SPACE:
		if sim.stage==S.IDLE and event.pressed:
			_action()
		elif sim.stage!=S.IDLE:
			held = event.pressed
			if held and sim.stage!=S.AIM:
				_press(display.point(display.pointer))
				_transition()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if overlay or paused or journal_open or sim.stage == S.IDLE:
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		held = true
		if sim.stage == S.AIM:
			display.throw_at = event.position
			display.throw_time = 0.55
		_press(display.point(event.position))
		_transition()

func _press(point: Vector2) -> void:
	if channel:
		queued_click = point
	else:
		sim.press(sim.attempt,point)

func _physics_process(dt: float) -> void:
	if channel and (not channel.local or channel.awaiting_end):
		return
	if paused and (not channel or channel.session.mode=="solo"):
		return
	if sim.direct_steering():
		var direction := int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT))
		sim.steer(sim.attempt,sim.marker+direction*dt*0.92)
	if channel:
		channel.step(held,sim.marker,queued_click)
		queued_click = null
		if channel.awaiting_end:
			_syncing()
			return
	else:
		sim.advance(dt,held)
	_transition()

func _process(dt: float) -> void:
	if channel and discovery.visible:
		notice_time -= dt
		if notice_time<=0:
			discovery.hide()
	display.throw_time = maxf(0,display.throw_time-dt)
	spear.visible = selected==5 and display.throw_time<=0
	if sim.stage == S.DEPLOY:
		pole.rotation.x = lerpf(-0.5,1.14,minf(1,sim.time/sim.deploy_time()*2.0))
	else:
		pole.rotation.x = 1.14
	var origin := pole.to_global(Vector3.UP*2) if selected<=3 else pole.global_position
	display.tip = $Camera.unproject_position(origin)
	if sim.stage == S.REEL:
		heading.text = "Reeling in   ·   %ds" % ceili(sim.reel_remaining())
	display.queue_redraw()

func _notification(what: int) -> void:
	if channel and channel.session.mode=="solo" and what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_IN]:
		channel.session.set_physics_process(what==NOTIFICATION_APPLICATION_FOCUS_IN)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		held = false
		paused = true
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		paused = false

func _cue(frequency: float, duration: float) -> void:
	if not audio_on or DisplayServer.get_name()=="headless":
		return
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 22050
	var bytes := PackedByteArray()
	for i in int(stream.mix_rate*duration):
		var t := float(i)/stream.mix_rate
		bytes.append(int(46*sin(TAU*frequency*t)*sin(PI*t/duration)) & 255)
	stream.data = bytes
	sound.stream = stream
	sound.play()

func _exit() -> void:
	if channel:
		if not channel.busy():
			leaving.emit()
		return
	if sim.stage == S.IDLE:
		get_tree().change_scene_to_file("res://scenes/bootstrap/main.tscn")

func _exit_tree() -> void:
	sim.cancel(sim.attempt)

func _panel(title: String, width: int) -> VBoxContainer:
	overlay = ColorRect.new()
	overlay.color = Color("0928208a")
	ui.get_node("Root").add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel",ui.style(ui.DEEP,26,21))
	center.add_child(box)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",10)
	list.custom_minimum_size.x = width
	box.add_child(list)
	ui.label(list,title,27,ui.GOLD)
	return list

func _close() -> void:
	overlay.queue_free()
	overlay = null
	_refresh()

func _settings() -> void:
	if channel:
		var panel := _panel("Fishing options",480)
		for i in [2,3,5]:
			var toggle := CheckBox.new()
			toggle.text = {2:"Assist • larger targets and more time",3:"Net • pull all floats together",5:"Sound cues"}[i]
			toggle.button_pressed = [assist,group_net,audio_on][[2,3,5].find(i)]
			toggle.toggled.connect(_toggle.bind(i))
			panel.add_child(toggle)
		ui.button(panel,"Done",_close,true)
		return
	var list := _panel("Trial setup",490)
	ui.label(list,"Same seed and settings give matched bobber trials.",16)
	var seeds := HBoxContainer.new()
	list.add_child(seeds)
	for value in [42,73,5]:
		ui.button(seeds,"Seed "+str(value),_seed.bind(value),trial_seed==value,40)
	var names := ["Tuned equipment","Species familiarity (excludes net)","Assist • wider targets and extra time","Net • pull all floats together","Spear • coastal water (off for pond)","Sound cues","Practiced style"]
	var values := [pro,familiar,assist,group_net,spear_coast,audio_on,trained]
	for i in names.size():
		var toggle := CheckBox.new()
		toggle.text = names[i]
		toggle.button_pressed = values[i]
		toggle.toggled.connect(_toggle.bind(i))
		list.add_child(toggle)
	ui.button(list,"Refill trial bait",_refill,false,42)
	ui.button(list,"Done",_close,true,44)

func _seed(value: int) -> void:
	trial_seed = value
	_close()
	_settings()

func _toggle(on: bool, index: int) -> void:
	match index:
		0: pro = on
		1: familiar = on
		2: assist = on
		3: group_net = on
		4: spear_coast = on
		5: audio_on = on
		6: trained = on
	_refresh()

func _refill() -> void:
	sim.supplies = {"Worm":30,"Dry fly":30}
	_close()

func _results() -> void:
	var list := _panel("Trial results",850)
	ui.label(list,"All settings this visit. Cancelled attempts count. Rates use active trial time.",16)
	var table := GridContainer.new()
	table.columns = 8
	table.add_theme_constant_override("h_separation",20)
	list.add_child(table)
	for title in ["Method","Trials","Success","Fish","Avg time","Fish/h","Presses","Cancels"]:
		ui.label(table,title,16,ui.GOLD)
	for i in TITLES.size():
		var r := sim.summary(i)
		var n: int = r.attempts
		for cell in [TITLES[i],str(n),("%.0f%%" % (100.0*r.wins/n)) if n else "—",str(r.fish),
			("%.1fs" % (r.seconds/n)) if n else "—",str(roundi(3600*r.fish/r.seconds)) if r.seconds>0 else "—",str(r.actions),str(r.cancelled)]:
			ui.label(table,cell,16)
	ui.label(list,"Recent attempts",17,ui.GOLD)
	for row in sim.records.slice(-4):
		ui.label(list,"%s   ·   Seed %d   ·   %s   ·   %.1fs   ·   %d misses" % [TITLES[row.mode],row.seed,row.reason,row.seconds,row.misses],16)
	var actions := HBoxContainer.new()
	list.add_child(actions)
	ui.button(actions,"Save trial log",_save_log.bind(ui.label(list,"",15,ui.GOLD)))
	ui.button(actions,"Back",_close,true)

func _save_log(label: Label) -> void:
	var path := "user://fishing-trials-%s-%d.json" % [Time.get_datetime_string_from_system().replace(":","-"),Time.get_ticks_usec()]
	var file := FileAccess.open(path,FileAccess.WRITE)
	if not file:
		label.text = "Could not write trial log."
		return
	file.store_string(JSON.stringify(sim.records,"  "))
	file.flush()
	label.text = "Saved in "+path if file.get_error()==OK else "Write failed."

func _browse() -> void:
	if not channel.busy():
		browse.emit()

func _syncing() -> void:
	for b in controls:
		b.disabled = true
	action_button.disabled = true
	heading.text = "Confirming cast…" if not channel.awaiting_end else "Saving result…"
	guide.text = ""

func _updated(text: String) -> void:
	result = text
	_refresh()

func _started(trial: FishingTrial) -> void:
	sim = trial
	display.sim = trial
	held = false
	queued_click = null
	result = ""
	_transition()

func _landed(row: Dictionary, first: Array, best: Array) -> void:
	_transition()
	if not row.count:
		return
	var p: Dictionary = channel.store.data.game
	var fish: Dictionary = p.bag[-row.count]
	var species: Dictionary = sim.rules.species[fish.species]
	var xp: int = row.player_gain
	guide.text = "%s   ·   %.1f cm   ·   %d g      +%d XP    /    %d of %d slots" % [species.title,fish.mm/10.0,fish.g,xp,Progression.used(p),Progression.capacity(p)]
	if first or best or row.leveled:
		var lines := PackedStringArray()
		if row.leveled:
			lines.append("Level %d   ·   %d skill points available in the journal" % [Progression.level("player",p.xp),Progression.points(p)])
		for key in first:
			var item: Dictionary = sim.rules.species[key]
			lines.append("Discovered %s!   %s" % [item.title,item.discovery])
		for key in best:
			lines.append("Personal best   ·   "+sim.rules.species[key].title)
		discovery.text = "\n".join(lines)
		notice_time = 5
		discovery.show()
