class_name AnglerJournal
extends LandingUI

signal closed
const R = preload("res://scripts/gameplay/progression.gd")
const TABS := ["Fish bag","Field guide","Skills","Equipment"]
var channel: FishingChannel
var tab := 0
var page := 0
var confirm := ""
var p: Dictionary
var message := ""

func _ready() -> void:
	super()
	layer = 8
	store = channel.store
	channel.updated.connect(_changed)
	show_tab(0)

func _changed(text: String) -> void:
	message = text
	confirm = ""
	_render()

func show_tab(index: int) -> void:
	tab = index
	page = 0
	confirm = ""
	message = ""
	_render()

func _row() -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",12)
	column.add_child(line)
	return line

func _cell(row: Control, text: String, width: int, color := CREAM) -> Label:
	var item := label(row,text,16,color)
	item.custom_minimum_size.x = width
	return item

func _bar(row: Control, track: String, xp: int, width: int) -> void:
	var curve: Array = R.BALANCE.data[track]
	var rank := R.level(track,xp)
	var maxed := rank==curve.size()
	var meter := ProgressBar.new()
	meter.custom_minimum_size = Vector2(width,12)
	meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter.show_percentage = false
	meter.max_value = 1 if maxed else curve[rank]-curve[rank-1]
	meter.value = 1 if maxed else xp-curve[rank-1]
	meter.add_theme_stylebox_override("background",style(Color("092e29"),0,6))
	meter.add_theme_stylebox_override("fill",style(GOLD,0,6))
	row.add_child(meter)
	_cell(row,"Lv %d   ·   " % rank+("MAX" if maxed else "%d / %d XP" % [xp,curve[rank]]),150)

func _render() -> void:
	p = store.data.game
	panel("journal",875)
	var header := _row()
	_cell(header,store.data.name+"   /   Journal",255,GOLD)
	_bar(header,"player",p.xp,200)
	_cell(header,"%d skill points" % R.points(p),132,GOLD)
	button(header,"Close",dismiss,false,40)
	var tabs := _row()
	for i in TABS.size():
		button(tabs,TABS[i],show_tab.bind(i),tab==i,43)
	match tab:
		0: _bag()
		1: _guide()
		2: _skills()
		3: _gear()
	if message:
		label(column,message,15,GOLD)

func dismiss() -> void:
	if not channel.busy():
		closed.emit()
		queue_free()

func _bag() -> void:
	label(column,"%d / %d slots    ·    Worms  %d      Dry flies  %d      Fiber  %d" % [R.used(p),R.capacity(p),p.bait.Worm,p.bait["Dry fly"],p.fiber],18,GOLD)
	label(column,"%d coins     ·     Reeds  %d     ·     Chum  %d     ·     Visit Pip beside the pier to sell or craft." % [p.shop.coins,p.shop.reed,p.shop.chum],16)
	if p.bag.is_empty():
		label(column,"Your bag has room for a first catch. Walk onto the pier and interact to fish.",17)
		return
	label(column,"Newest first. Releasing frees a slot and keeps XP, discovery and records. Stock stays spent.",16)
	var last := floori((p.bag.size()-1)/6.0)
	page = mini(page,last)
	for k in range(page*6,mini(p.bag.size(),page*6+6)):
		var fish: Dictionary = p.bag[p.bag.size()-1-k]
		var row := _row()
		_cell(row,R.RULES.species[fish.species].title,245)
		_cell(row,"%.1f cm" % (fish.mm/10.0),140)
		_cell(row,"%.3f kg" % (fish.g/1000.0),140)
		button(row,"Confirm release" if confirm==fish.id else "Release",_release.bind(fish.id),confirm==fish.id,38)
	if last>0:
		var pager := _row()
		button(pager,"Previous",_turn.bind(-1),false,38).disabled = page==0
		_cell(pager,"Page %d of %d" % [page+1,last+1],120)
		button(pager,"Next",_turn.bind(1),false,38).disabled = page==last

func _turn(direction: int) -> void:
	page += direction
	confirm = ""
	_render()

func _release(id: String) -> void:
	if confirm==id:
		channel.request("release",id)
	else:
		confirm = id
		_render()

func _guide() -> void:
	var known := 0
	for entry in p.book.values():
		known += int(entry.count>0)
	label(column,"%d / %d species discovered    ·    Personal stock resets at midnight UTC" % [known,p.book.size()],17,GOLD)
	for water in R.RULES.waters:
		label(column,R.RULES.waters[water].title+"     /     Catch records and familiarity",15,GOLD)
		var left := R.remaining(p,water,R.today())
		for key in left:
			var entry: Dictionary = p.book[key]
			var row := _row()
			_cell(row,R.RULES.species[key].title if entry.count else "Undiscovered",182)
			_cell(row,"%d left" % left[key],70)
			_cell(row,"%d caught" % entry.count,102)
			_cell(row,"%.1f cm   %d g" % [entry.mm/10.0,entry.g] if entry.count else "—",156)
			_bar(row,"species",entry.xp,117)
	label(column,"Records track the longest and heaviest catches separately.",15)

func _skills() -> void:
	label(column,"Spend one point per rank. All ranks are available by level %d." % R.BALANCE.data.player.size(),17,GOLD)
	for key in R.BALANCE.data.skills:
		var item: Dictionary = R.BALANCE.data.skills[key]
		var row := _row()
		_cell(row,item.name,180)
		_cell(row,item.description,340)
		_cell(row,"%d / %d" % [p.skills[key],item.cap],90)
		var learn := button(row,"Learn",channel.request.bind("learn",key),true,40)
		learn.disabled = p.skills[key]>=item.cap or R.points(p)==0
	label(column,"Island eligibility   /   Travel opens in a later phase",17,GOLD)
	var row := _row()
	for island in R.BALANCE.data.islands:
		_cell(row,island+"\n"+("Eligible" if R.unlocked(p,island) else "Level %d" % R.BALANCE.data.islands[island]),153,GOLD if R.unlocked(p,island) else CREAM)

func _gear() -> void:
	label(column,"Permanent kit     /     Style proficiency",17,GOLD)
	for method in R.STYLES:
		var line := _row()
		_cell(line,method.capitalize(),100)
		_cell(line,R.RULES.equipment[method].tool,175)
		_bar(line,"style",p.styles[method],295)
	var reel: String = Tackle.DATA.data.items[p.shop.reel].title if p.shop.reel else "Standard reel"
	label(column,"%s   ·   %s   ·   %s" % [Tackle.DATA.data.items[p.shop.rod].title,reel,"Marigold cap" if p.shop.cap else "Green cap"],16)
	label(column,"Last equipped    ·    "+FishingTrial.MODES[int(p.mode)]+"    /    "+("Tuned kit" if p.gear else "Starter kit"),17,GOLD)
	label(column,"Tuned gear widens targets, improves reeling and slows net drift.",16)
	var level_needed: int = R.BALANCE.data.gear_level
	if R.level("player",p.xp)>=level_needed:
		button(column,"Equip starter kit" if p.gear else "Equip tuned kit",channel.request.bind("gear"),true,43)
	else:
		label(column,"Tuned kit unlocks at player level %d." % level_needed,16)
