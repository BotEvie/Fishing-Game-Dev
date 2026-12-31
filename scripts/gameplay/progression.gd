class_name Progression
extends RefCounted

const RULES = preload("res://data/fishing/trials.tres")
const BALANCE = preload("res://data/balance/progression.json")
const STYLES := ["rod","fly","net","spear"]

static func fresh() -> Dictionary:
	var book := {}
	for key in RULES.species:
		book[key] = {"count":0,"mm":0,"g":0,"xp":0}
	return {"shop":Tackle.fresh(),"rev":0,"xp":0,"styles":{"rod":0,"fly":0,"net":0,"spear":0},
		"book":book,"bag":[],"skills":{"pockets":0,"focus":0,"control":0},
		"stock":{},"day":0,"gear":false,"mode":0,"fiber":0,
		"bait":{"Worm":int(BALANCE.data.bait),"Dry fly":int(BALANCE.data.bait)}}

static func level(track: String, xp: int) -> int:
	var rank := 0
	for threshold in BALANCE.data[track]:
		if xp >= threshold:
			rank += 1
	return rank

static func points(p: Dictionary) -> int:
	var left := level("player",p.xp)-1
	for value in p.skills.values():
		left -= int(value)
	return left

static func unlocked(p: Dictionary, island: String) -> bool:
	return BALANCE.data.islands.has(island) and level("player",p.xp)>=BALANCE.data.islands[island]

static func capacity(p: Dictionary) -> int:
	return int(BALANCE.data.slots)+4*int(p.shop.owned.has("pack"))+4*int(p.skills.pockets)

static func used(p: Dictionary) -> int:
	return p.bag.size()+int(p.shop.reed>0)+int(p.shop.chum>0)+int(p.fiber>0)+int(p.bait.Worm>0)+int(p.bait["Dry fly"]>0)

static func today() -> int:
	return floori(Time.get_unix_time_from_system()/86400.0)

static func remaining(p: Dictionary, water: String, day: int) -> Dictionary:
	var out := {}
	for key in RULES.waters[water].weights:
		var count := 0 if day>p.day else int(p.stock.get(water+"/"+key,0))
		out[key] = maxi(0,int(RULES.species[key].stock)-count)
	return out

static func integer(n: Variant, high := 2147483646) -> bool:
	return (n is int or n is float) and is_finite(n) and n>=0 and n<=high and int(n)==n

static func _counts(values: Variant, keys: Array, cap: int) -> bool:
	if not values is Dictionary or values.size()!=keys.size():
		return false
	for key in keys:
		if not integer(values.get(key),cap):
			return false
	return true

static func valid(p: Variant) -> bool:
	if not p is Dictionary or p.size()!=13 or not Tackle.valid(p.get("shop")) or not integer(p.get("rev")) or not integer(p.get("day"),1000000):
		return false
	if not integer(p.get("xp"),BALANCE.data.player.back()) or not integer(p.get("mode"),5) or not p.get("gear") is bool:
		return false
	for key in p.shop.owned:
		if level("player",p.xp)<Tackle.DATA.data.items[key].get("level",1):
			return false
	if p.gear and level("player",p.xp)<BALANCE.data.gear_level:
		return false
	if not _counts(p.get("styles"),STYLES,BALANCE.data.style.back()) or not _counts(p.get("skills"),BALANCE.data.skills.keys(),100):
		return false
	if not integer(p.get("fiber"),999999) or not _counts(p.get("bait"),["Worm","Dry fly"],9999) or points(p)<0:
		return false
	for skill in p.skills:
		if p.skills[skill]>BALANCE.data.skills[skill].cap:
			return false
	if not p.get("stock") is Dictionary or not p.get("book") is Dictionary or p.book.size()!=RULES.species.size():
		return false
	for key in p.stock:
		if not key is String:
			return false
		var pair: PackedStringArray = key.split("/")
		if pair.size()!=2 or not RULES.waters.has(pair[0]) or not RULES.waters[pair[0]].weights.has(pair[1]) or not integer(p.stock[key],RULES.species[pair[1]].stock):
			return false
	for key in RULES.species:
		var entry: Variant = p.book.get(key)
		if not _counts(entry,["count","mm","g","xp"],2147483646) or entry.xp>BALANCE.data.species.back():
			return false
		for unit in ["mm","g"]:
			var bounds: Array = RULES.species[key][unit]
			if entry[unit]>bounds[1] or (entry.count>0 and entry[unit]<bounds[0]) or (entry.count==0 and entry[unit]!=0):
				return false
	if not p.get("bag") is Array or used(p)>capacity(p):
		return false
	var seen := {}
	for fish in p.bag:
		if not fish is Dictionary or fish.size()!=4 or not RULES.species.has(fish.get("species")):
			return false
		if not fish.get("id") is String or fish.id.length()>64 or fish.id.is_empty() or seen.has(fish.id):
			return false
		seen[fish.id] = true
		for unit in ["mm","g"]:
			if not integer(fish.get(unit),p.book[fish.species][unit]) or fish[unit]<RULES.species[fish.species][unit][0]:
				return false
	return true

static func change(p: Dictionary, op: String, key: String) -> Dictionary:
	var next := p.duplicate(true)
	match op:
		"learn":
			if not p.skills.has(key) or points(p)<1 or p.skills[key]>=BALANCE.data.skills[key].cap:
				return {}
			next.skills[key] += 1
		"release":
			var index := -1
			for i in p.bag.size():
				if p.bag[i].id==key:
					index = i
			if index<0:
				return {}
			next.bag.remove_at(index)
		"gear":
			if level("player",p.xp)<BALANCE.data.gear_level:
				return {}
			next.gear = not p.gear
		_: return {}
	next.rev += 1
	return next

static func blocked(p: Dictionary, mode: int, water: String, day: int) -> String:
	if mode<0 or mode>=FishingTrial.METHODS.size() or not RULES.waters.has(water):
		return "Choose a fishing spot."
	var method: String = FishingTrial.METHODS[mode]
	if not method in RULES.waters[water].methods:
		return "This method needs another spot."
	var lure: String = RULES.equipment[method].bait
	if method=="rod" and not p.shop.owned.has(Tackle.RODS[mode]):
		return "Craft this rod at Pip’s tackle stall."
	if lure and p.bait[lure]<=0 and not (method=="rod" and p.shop.chum>0):
		return "Out of bait. Spear or net needs no bait."
	var total := 0
	for value in remaining(p,water,day).values():
		total += int(value)
	if not total:
		return "No stock left here today."
	var slots := mini(4,total)+int(p.fiber==0) if method=="net" else 1
	if used(p)+slots>capacity(p):
		return "Need %d free slot(s). Open the journal to release fish." % slots
	return ""

static func deploy(p: Dictionary, mode: int, water: String, day: int) -> Dictionary:
	if blocked(p,mode,water,day):
		return {}
	var next := p.duplicate(true)
	if day>p.day:
		next.day = day
		next.stock = {}
	next.mode = mode
	var lure: String = RULES.equipment[FishingTrial.METHODS[mode]].bait
	next.shop.boost = mode<3 and p.shop.chum>0
	if mode<3:
		next.shop.rod = Tackle.RODS[mode]
	if next.shop.boost:
		next.shop.chum -= 1
	elif lure:
		next.bait[lure] -= 1
	next.rev += 1
	return next

static func start_trial(p: Dictionary, water: String, roll: int, assist: bool, group: bool) -> FishingTrial:
	var sim := FishingTrial.new()
	var method: String = sim.METHODS[int(p.mode)]
	var kit: Dictionary = RULES.equipment[method]
	sim.available = remaining(p,water,p.day)
	for key in p.book:
		sim.familiarity[key] = level("species",p.book[key].xp)-1
	sim.style_rank = level("style",p.styles[method])-1
	sim.focus_rank = int(p.skills.focus)
	sim.control_rank = int(p.skills.control)
	if method in ["rod","fly"]:
		sim.reel_rank = ["","reel","tide"].find(p.shop.reel)
	sim.begin(int(p.mode),water,kit.tool,kit.bait,roll,p.gear,false,assist,group,sim.style_rank>0)
	if method=="rod" and p.shop.boost:
		sim.wait *= 0.7
		sim.bait = "Chum"
	return sim

static func _award(track: String, xp: int, amount: int) -> int:
	return mini(xp+amount,int(BALANCE.data[track].back()))

# Only called for the terminal result of the matching, locally simulated deployment.
static func settle(p: Dictionary, revision: int, owner: String, row: Dictionary) -> Dictionary:
	if revision!=p.rev or row.mode!=p.mode or row.count!=row.fish.size() or row.count<1 or row.reason!="landed":
		return {}
	var method: String = FishingTrial.METHODS[row.mode]
	if not RULES.waters.has(row.water) or not method in RULES.waters[row.water].methods:
		return {}
	if row.count>(4 if method=="net" else 1) or (row.fiber and method!="net"):
		return {}
	var next := p.duplicate(true)
	var stock := remaining(p,row.water,p.day)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(row.seed)+11731
	for i in row.count:
		var key: String = row.fish[i]
		if stock.get(key,0)<=0:
			return {}
		stock[key] -= 1
		var species: Dictionary = RULES.species[key]
		var ratio := rng.randf()
		var length := roundi(lerpf(species.mm[0],species.mm[1],ratio))
		var weight := roundi(lerpf(species.g[0],species.g[1],pow(ratio,2.5)))
		var fish := {"id":"%s-%d-%d" % [owner,revision,i],"species":key,"mm":length,"g":weight}
		next.bag.append(fish)
		next.stock[row.water+"/"+key] = int(species.stock)-stock[key]
		var record: Dictionary = next.book[key]
		record.count += 1
		record.mm = maxi(record.mm,length)
		record.g = maxi(record.g,weight)
		record.xp = _award("species",record.xp,species.xp[2])
		next.xp = _award("player",next.xp,species.xp[0])
		next.styles[method] = _award("style",next.styles[method],species.xp[1])
	if row.fiber:
		next.fiber += 1
	next.rev += 1
	return next if valid(next) else {}
