class_name Tackle
extends RefCounted

const DATA = preload("res://data/commerce/tackle.json")
const RODS := ["tracking","timing","relaxed"]
const STOCK := ["worm","fly","reed","fiber","chum"]
const OPS := ["buy","sell","sell_fish","craft","cut","gather","equip"]
const STALL := Vector3(-3.65,0,1.65)
const PATCHES := {
	"reeds":{"at":Vector3(4.3,0,1.55),"item":"reed","count":3},
	"flax":{"at":Vector3(4.35,0,5.0),"item":"fiber","count":3},
	"worms":{"at":Vector3(-4.0,0,6.1),"item":"worm","count":4}
}

static func fresh() -> Dictionary:
	return {"coins":0,"reed":0,"chum":0,"owned":{"tracking":true},
		"rod":"tracking","reel":"","cap":false,"harvest":{},"boost":false}

static func valid(shop: Variant) -> bool:
	if not shop is Dictionary or shop.size()!=9:
		return false
	if not Progression.integer(shop.get("coins")) or not Progression.integer(shop.get("reed"),9999) or not Progression.integer(shop.get("chum"),9999):
		return false
	if not shop.get("owned") is Dictionary or not shop.get("harvest") is Dictionary or not shop.get("boost") is bool or not shop.get("cap") is bool:
		return false
	for key in shop.owned:
		if not key in ["tracking","timing","relaxed","reel","tide","cap","pack"] or not shop.owned[key] is bool or not shop.owned[key]:
			return false
	if not shop.owned.has("tracking") or not shop.get("rod") in RODS or not shop.owned.has(shop.rod):
		return false
	if not shop.get("reel") in ["","reel","tide"] or (shop.reel and not shop.owned.has(shop.reel)):
		return false
	if (shop.cap and not shop.owned.has("cap")) or (shop.owned.has("tide") and not shop.owned.has("reel")):
		return false
	for key in shop.harvest:
		if not PATCHES.has(key) or not Progression.integer(shop.harvest[key],4102444800):
			return false
	return true

static func amount(p: Dictionary, key: String) -> int:
	match key:
		"worm": return int(p.bait.Worm)
		"fly": return int(p.bait["Dry fly"])
		"fiber": return int(p.fiber)
		"reed","chum": return int(p.shop[key])
	return int(p.shop.owned.has(key))

static func _add(p: Dictionary, key: String, n: int) -> void:
	match key:
		"worm": p.bait.Worm += n
		"fly": p.bait["Dry fly"] += n
		"fiber": p.fiber += n
		"reed","chum": p.shop[key] += n
		_:
			p.shop.owned[key] = true
			_equip(p,key)

static func _equip(p: Dictionary, key: String) -> void:
	var shop: Dictionary = p.shop
	match key:
		"tracking","timing","relaxed":
			shop.rod = key
			p.mode = RODS.find(key)
		"reel","tide": shop.reel = "" if shop.reel==key else key
		"cap": shop.cap = not shop.cap

static func nearby(pos: Vector3) -> String:
	if pos.distance_to(STALL)<=2.1:
		return "stall"
	for key in PATCHES:
		if pos.distance_to(PATCHES[key].at)<=1.65:
			return key
	return ""

static func in_reach(op: String, key: String, pos: Vector3) -> bool:
	if op=="equip":
		return true
	if op=="gather":
		return PATCHES.has(key) and nearby(pos)==key
	return nearby(pos)=="stall"

static func price(key: String) -> int:
	var items: Dictionary = DATA.data.items
	var item: Dictionary = items.get(key,{})
	if item.get("craft_only",false) or item.get("reserved",false):
		return 0
	if not item.has("from_recipe"):
		return int(item.get("buy",0))
	var recipe: Dictionary = DATA.data.recipes[item.from_recipe]
	var cost := 0
	for part in recipe.needs:
		cost += int(items[part].buy)*int(recipe.needs[part])
	return ceili(cost*float(DATA.data.markup)/recipe.count)

static func access(p: Dictionary, key: String) -> String:
	var item: Dictionary = DATA.data.items.get(key,{})
	if item.is_empty() or item.get("reserved",false):
		return "Unavailable"
	if not key in STOCK and amount(p,key)>0:
		return "Owned"
	if Progression.level("player",p.xp)<item.get("level",1):
		return "Level %d" % item.level
	if item.has("requires") and not p.shop.owned.has(item.requires):
		return "Needs "+DATA.data.items[item.requires].title
	return ""

static func _error(text: String) -> Dictionary:
	return {"error":text}

# Compute the full exchange on a private copy. The channel validates location
# and commits one revision after both peers obtain the same result.
static func exchange(p: Dictionary, op: String, key: String, now: int) -> Dictionary:
	var next := p.duplicate(true)
	var items: Dictionary = DATA.data.items
	var recipes: Dictionary = DATA.data.recipes
	var label := ""
	match op:
		"buy":
			var item: Dictionary = items.get(key,{})
			var cost := price(key)
			if cost<=0:
				return _error("This item cannot be purchased.")
			var reason := access(p,key)
			if reason: return _error(reason)
			if p.shop.coins<cost: return _error("Not enough coins.")
			next.shop.coins -= cost
			_add(next,key,1)
			label = "Bought "+item.title
		"sell":
			if not key in STOCK or not items[key].has("sell") or amount(p,key)<1:
				return _error("You cannot sell that item.")
			_add(next,key,-1)
			next.shop.coins += int(items[key].sell)
			label = "Sold "+items[key].title
		"sell_fish","cut":
			var index := -1
			for i in p.bag.size():
				if p.bag[i].id==key:
					index = i
					break
			if index<0: return _error("Fish no longer in bag.")
			var species: String = p.bag[index].species
			next.bag.remove_at(index)
			if op=="sell_fish":
				if not DATA.data.fish.has(species): return _error("No offer for this fish.")
				var price := int(DATA.data.fish[species])
				next.shop.coins += price
				label = "Sold for %d coins" % price
			else:
				if not species in recipes.cut.fish: return _error("Use a bluegill or herring.")
				_add(next,recipes.cut.output,recipes.cut.count)
				label = "Prepared %d chum" % recipes.cut.count
		"craft":
			if not recipes.has(key) or not recipes[key].has("needs"):
				return _error("Unknown recipe.")
			var recipe: Dictionary = recipes[key]
			var reason := access(p,recipe.output)
			if reason: return _error(reason)
			for part in recipe.needs:
				if amount(p,part)<recipe.needs[part]:
					return _error("Need more "+items[part].title.to_lower()+".")
				_add(next,part,-int(recipe.needs[part]))
			_add(next,recipe.output,recipe.count)
			label = "Made "+items[recipe.output].title
			if not recipe.output in STOCK:
				label += "  ·  Equipped"
		"gather":
			if not PATCHES.has(key): return _error("Unknown patch.")
			var wait := int(p.shop.harvest.get(key,0))-now
			if wait>0: return _error("Growing back • %ds" % wait)
			var patch: Dictionary = PATCHES[key]
			_add(next,patch.item,patch.count)
			next.shop.harvest[key] = now+int(DATA.data.cooldown)
			label = "Gathered %d × %s" % [patch.count,items[patch.item].title]
		"equip":
			if not key in ["tracking","timing","relaxed","reel","tide","cap"] or not p.shop.owned.has(key):
				return _error("Equipment unavailable.")
			_equip(next,key)
			label = "Equipment saved"
		_: return _error("Unknown exchange.")
	next.rev += 1
	if Progression.used(next)>Progression.capacity(next):
		return _error("Bag full. Sell a fish or free a slot.")
	if not Progression.valid(next):
		return _error("Storage limit reached.")
	return {"game":next,"message":label}
