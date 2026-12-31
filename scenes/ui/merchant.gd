class_name MerchantUI
extends LandingUI

signal closed
const C = preload("res://scripts/gameplay/tackle.gd")
const TABS := ["Buy","Sell","Workbench","Loadout"]
var channel: FishingChannel
var p: Dictionary
var tab := 0
var page := 0
var message := ""
var selection := ""
var entries := []

func _ready() -> void:
	super()
	layer = 7
	store = channel.store
	channel.updated.connect(_changed)
	_render()

func _changed(text: String) -> void:
	message = text
	selection = ""
	_render()

func dismiss() -> void:
	if not channel.busy():
		closed.emit()
		queue_free()

func _tab(i: int) -> void:
	tab = i
	page = 0
	selection = ""
	message = ""
	_render()

func _turn(delta: int) -> void:
	page += delta
	selection = ""
	_render()

func _request(op: String, key: String) -> void:
	if channel.busy():
		return
	if op=="choose":
		_tab(1)
		return
	if op in ["cut","sell_fish"] and selection!=op+key:
		selection = op+key
		message = "Confirm to consume this fish. Your records and XP are kept."
		_render()
		return
	channel.request(op,key)

func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",9)
	column.add_child(row)
	return row

func _entry(title: String, detail: String, actions: Array) -> void:
	entries.append([title,detail,actions])

func _render() -> void:
	p = store.data.game
	panel("merchant",945)
	var header := _row()
	label(header,"Pip’s Tackle",30,GOLD).custom_minimum_size.x = 322
	label(header,"%d coins    ·    Lv %d    ·    %d / %d slots" % [p.shop.coins,Progression.level("player",p.xp),Progression.used(p),Progression.capacity(p)],18).custom_minimum_size.x = 420
	button(header,"Leave   Esc",dismiss,false,42)
	var tabs := _row()
	for i in TABS.size():
		button(tabs,TABS[i],_tab.bind(i),tab==i,43)
	label(column,"Reeds  %d     Fiber  %d     Worms  %d     Flies  %d     Chum  %d" % [p.shop.reed,p.fiber,p.bait.Worm,p.bait["Dry fly"],p.shop.chum],16,GOLD)
	entries.clear()
	match tab:
		0: _buy()
		1: _sell()
		2: _recipes()
		3: _loadout()
	var last := maxi(0,ceili(entries.size()/6.0)-1)
	page = mini(page,last)
	for i in range(page*6,mini(entries.size(),page*6+6)):
		var item: Array = entries[i]
		var row := _row()
		label(row,item[0],17).custom_minimum_size.x = 192
		label(row,item[1],15,Color("c3ddd2")).custom_minimum_size.x = 415
		for action in item[2]:
			var confirm: bool = selection!="" and selection==action[1]+action[2]
			var b := button(row,"Confirm" if confirm else action[0],_request.bind(action[1],action[2]),confirm,39)
			b.disabled = action[1]==""
			b.add_theme_font_size_override("font_size",16)
	if last>0:
		var pager := _row()
		button(pager,"Previous",_turn.bind(-1),false,38).disabled = page==0
		label(pager,"%d / %d" % [page+1,last+1],16)
		button(pager,"Next",_turn.bind(1),false,38).disabled = page==last
	var tips := ["Bring me fish and I’ll pay in coins. Find rods at the workbench.","Bluegill and herring can also be cut into bait.","Gather reeds and flax across the path. Crafted gear equips immediately.","Switch rods here or select an owned rod on the pier."]
	label(column,message if message else tips[tab],16,GOLD)

func _buy() -> void:
	for key in C.DATA.data.items:
		var item: Dictionary = C.DATA.data.items[key]
		if C.price(key)<=0:
			continue
		var reason := C.access(p,key)
		var price := "%d coins" % C.price(key)
		_entry(item.title,item.effect,[[reason+"  ·  "+price if reason else "Buy   "+price,"" if reason else "buy",key]])

func _sell() -> void:
	for i in p.bag.size():
		var fish: Dictionary = p.bag[-1-i]
		var actions := [["Sell  %d" % C.DATA.data.fish[fish.species],"sell_fish",fish.id]]
		if fish.species in C.DATA.data.recipes.cut.fish:
			actions.append(["Cut  ×%d" % C.DATA.data.recipes.cut.count,"cut",fish.id])
		_entry(Progression.RULES.species[fish.species].title,"%.1f cm   ·   %d g" % [fish.mm/10.0,fish.g],actions)
	for key in C.STOCK:
		var item: Dictionary = C.DATA.data.items[key]
		if C.amount(p,key)>0:
			_entry(item.title,"%d in bag" % C.amount(p,key),[["Sell one   ·   %d" % item.sell,"sell",key]])
	if entries.is_empty():
		label(column,"Your bag is empty. Try the free spear or net on the pier.",18)

func _recipes() -> void:
	for key in C.DATA.data.recipes:
		var recipe: Dictionary = C.DATA.data.recipes[key]
		if not recipe.has("needs"):
			continue
		var item: Dictionary = C.DATA.data.items[recipe.output]
		var parts := PackedStringArray()
		for part in recipe.needs:
			parts.append("%d %s" % [recipe.needs[part],C.DATA.data.items[part].title.to_lower()])
		var detail: String = " + ".join(parts)
		if recipe.output in C.RODS:
			detail += "     /     "+item.effect
		elif recipe.output=="tide":
			detail += "     /     +0.6 s hook window"
		var reason := C.access(p,recipe.output)
		_entry(item.title+(" ×%d" % recipe.count if recipe.count>1 else ""),detail,[[reason if reason else "Craft","" if reason else "craft",key]])
	_entry("Chum ×%d" % C.DATA.data.recipes.cut.count,"Choose a bluegill or herring on the Sell tab.",[["Select fish","choose", ""]])

func _loadout() -> void:
	for key in C.RODS+["reel","tide","cap"]:
		var item: Dictionary = C.DATA.data.items[key]
		var owned: bool = p.shop.owned.has(key)
		var equipped: bool = p.shop.rod==key or p.shop.reel==key or (key=="cap" and p.shop.cap)
		var action := "Unequip" if equipped else "Equip"
		if not owned:
			action = "Craft first" if item.get("craft_only",false) else "Buy first"
		elif equipped and key in C.RODS:
			action = "Equipped"
		_entry(item.title,item.effect,[[action,"equip" if owned and action!="Equipped" else "",key]])
