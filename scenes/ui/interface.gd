class_name LandingUI
extends CanvasLayer

const INK := Color("133932")
const CREAM := Color("fff3d4")
const GOLD := Color("ffc66c")
const DEEP := Color("103831ee")
var column: VBoxContainer
var hint: Label
var status: Label
var prompt: Label
var toast: Label
var timer := 0.0
var screen := ""
var remap := ""
var store: ProfileStore
var mode := ""
var address := "127.0.0.1"
var port := "24567"

signal play(kind: String, address: String, port: int, nickname: String)
signal leave
signal resume

func _ready() -> void:
	var theme := Theme.new()
	theme.default_font_size = 18
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.37
	theme.default_font = font
	var root := Control.new()
	root.name = "Root"
	root.theme = theme
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

func clear(page: String) -> void:
	for c in $Root.get_children():
		$Root.remove_child(c)
		c.queue_free()
	screen = page
	remap = ""
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if page == "game" else Input.MOUSE_MODE_VISIBLE

func style(color: Color, pad := 15, radius := 13) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func label(parent: Node, text: String, size: int, color := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color",color)
	l.add_theme_font_size_override("font_size",size)
	parent.add_child(l)
	return l

func button(parent: Control, text: String, callback: Callable, primary := false, height := 52) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = height
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg := GOLD if primary else Color("24544b")
	for state in ["normal","hover","pressed","focus"]:
		var shade := bg if state == "normal" else bg.lightened(0.16)
		if state == "pressed":
			shade = bg.darkened(0.08)
		var box := style(shade)
		if state == "focus":
			box.set_border_width_all(2)
			box.border_color = CREAM
			box.bg_color = Color.TRANSPARENT
		b.add_theme_stylebox_override(state,box)
	for state in ["","hover_","pressed_","focus_","hover_pressed_"]:
		b.add_theme_color_override("font_"+state+"color",INK if primary else CREAM)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func line(parent: Node, value: String, limit: int) -> LineEdit:
	var l := LineEdit.new()
	l.max_length = limit
	l.text = value
	l.add_theme_stylebox_override("normal",style(Color("0d2e2b")))
	l.add_theme_stylebox_override("focus",style(Color("19463e")))
	l.add_theme_color_override("font_color",CREAM)
	parent.add_child(l)
	return l

func panel(page: String, width := 375) -> void:
	clear(page)
	var shade := ColorRect.new()
	shade.color = Color("082b2b55")
	$Root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	$Root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := PanelContainer.new()
	center.add_child(box)
	var bg := style(DEEP,28,22)
	bg.content_margin_top = 22
	bg.content_margin_bottom = 22
	box.add_theme_stylebox_override("panel",bg)
	column = VBoxContainer.new()
	column.custom_minimum_size.x = width
	column.add_theme_constant_override("separation",10)
	box.add_child(column)

func menu(info := "") -> void:
	clear("menu")
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color("082b2bf5"),Color("092d2cce"),Color("082b2b00")])
	gradient.offsets = PackedFloat32Array([0,0.22,0.63])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	var shade := TextureRect.new()
	shade.texture = tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	$Root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var area := CenterContainer.new()
	$Root.add_child(area)
	area.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	area.offset_left = 82
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	area.add_child(column)
	label(column,"C E D A R    L A N D I N G",16,GOLD)
	var title := label(column,"Pinewater",74)
	title.add_theme_color_override("font_shadow_color",Color("09292777"))
	title.add_theme_constant_override("shadow_offset_y",5)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 20
	column.add_child(spacer)
	button(column,"Play solo",func(): play.emit("solo","",0,""),true,59)
	button(column,"Fishing lab",func(): get_tree().change_scene_to_file("res://scenes/fishing/lab.tscn"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	column.add_child(row)
	button(row,"Host",func(): connect_page("host"))
	button(row,"Join",func(): connect_page("join"))
	button(column,"Settings",func(): settings(false))
	button(column,"Quit",func(): get_tree().quit())
	hint = label(column,info,15,GOLD)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size.y = 46

func connect_page(kind: String) -> void:
	panel("connect")
	label(column,"Host a session" if kind == "host" else "Join a session",31)
	label(column,"Display name",15,GOLD)
	var nick := line(column,store.data.name,20)
	var ip: LineEdit
	if kind == "join":
		label(column,"Host IPv4 address",15,GOLD)
		ip = line(column,address,45)
	label(column,"UDP port",15,GOLD)
	var field := line(column,port,5)
	hint = label(column,"Direct connection   •   Up to 16 players",15)
	if ip:
		var guest := ProfileStore.new(store.local_guest_path())
		guest.load_profile()
		var guest_name: String = guest.data.name if guest.active>=0 else "Guest"
		var update_profile := func(value: String):
			var local := store.needs_local_guest(value.strip_edges())
			hint.text = "This PC  •  Separate guest save" if local else "Direct connection   •   Up to 16 players"
			if nick.text==store.data.name or nick.text==guest_name:
				nick.text = guest_name if local else store.data.name
		ip.text_changed.connect(update_profile)
		update_profile.call(address)
	button(column,"Start hosting" if kind == "host" else "Connect",func():
		if not ProfileStore.valid_name(nick.text.strip_edges()):
			hint.text = "Choose a valid name without special symbols."
			return
		if ip:
			address = ip.text.strip_edges()
		port = field.text
		if not address.is_valid_ip_address() or not port.is_valid_int() or int(port)<1024 or int(port)>65535:
			hint.text = "Check IP address and port (1024–65535)."
			return
		play.emit(kind,address,int(port),nick.text.strip_edges()),true)
	button(column,"Back",menu)

func settings(in_game: bool, info := "") -> void:
	panel("options",430)
	label(column,"Settings",30)
	label(column,"Camera sensitivity",15,GOLD)
	var slider := HSlider.new()
	slider.min_value = 0.25
	slider.max_value = 3
	slider.step = 0.05
	slider.value = store.data.sensitivity
	slider.value_changed.connect(func(v): store.data.sensitivity = v)
	column.add_child(slider)
	var toggle := CheckBox.new()
	toggle.text = "Invert vertical look"
	toggle.button_pressed = store.data.invert
	toggle.toggled.connect(func(v): store.data.invert = v)
	column.add_child(toggle)
	var grid := GridContainer.new()
	grid.columns = 2
	column.add_child(grid)
	for action in ProfileStore.DEFAULT_KEYS:
		button(grid,action.capitalize()+"   "+key_name(action),select_key.bind(action),false,42)
	hint = label(column,info if info else "Select an action to rebind its key.",15,GOLD)
	button(column,"Restore defaults",func():
		store.data.keys = ProfileStore.DEFAULT_KEYS.duplicate()
		store.data.sensitivity = 1.0
		store.data.invert = false
		settings(in_game),false,43)
	button(column,"Done",finish_settings.bind(in_game),true)

func key_name(action: String) -> String:
	return OS.get_keycode_string(int(store.data.keys[action]))

func select_key(action: String) -> void:
	remap = action
	hint.text = "Press a key for "+action+" or Esc to cancel."

func finish_settings(in_game: bool) -> void:
	store.bind_actions()
	var info := "" if store.save() else "Changes could not be saved."
	if in_game:
		pause_menu(info)
	else:
		menu(info)

func pause_menu(info := "") -> void:
	panel("pause")
	label(column,"Paused" if mode=="solo" else "Session menu",30)
	label(column,info if info else ("Solo session" if mode=="solo" else "Online play continues"),16,GOLD)
	button(column,"Resume",func(): resume.emit(),true)
	button(column,"Settings",func(): settings(true))
	button(column,"End session" if mode=="host" else "Leave session",func(): leave.emit())

func badge(text: String, anchor: Vector2, offset: Vector2, size: int) -> Label:
	var l := label($Root,text,size)
	l.add_theme_stylebox_override("normal",style(DEEP,18,16))
	l.anchor_left = anchor.x
	l.anchor_right = anchor.x
	l.anchor_top = anchor.y
	l.anchor_bottom = anchor.y
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH if anchor.x == 0.5 else Control.GROW_DIRECTION_END
	l.grow_vertical = Control.GROW_DIRECTION_BEGIN if anchor.y == 1 else Control.GROW_DIRECTION_END
	l.offset_left = offset.x
	l.offset_right = offset.x
	l.offset_top = offset.y
	l.offset_bottom = offset.y
	return l

func hud() -> void:
	clear("game")
	status = badge("Cedar Landing",Vector2.ZERO,Vector2(24,22),17)
	prompt = badge("",Vector2(0.5,1),Vector2(0,-86),18)
	toast = badge("",Vector2(0.5,0),Vector2(0,83),18)
	toast.hide()
	prompt.hide()
	var keys := []
	for a in ["forward","left","back","right"]:
		keys.append(key_name(a))
	badge(" ".join(keys)+"   Move      "+key_name("sprint")+"   Sprint      "+key_name("dodge")+"   Dodge      "+key_name("sit")+"   Sit / stand      Mouse   Look      "+key_name("journal")+"   Journal      Esc   Menu",Vector2(0.5,1),Vector2(0,-22),15)

func notify(message: String) -> void:
	if screen == "game":
		timer = 3
		toast.text = message
		toast.show()
