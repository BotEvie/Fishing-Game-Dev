extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, title: String) -> void:
	if ok:
		passed += 1
		print("PASS ",title)
	else:
		failed += 1
		printerr("FAIL ",title)

func reject(p: Dictionary, op: String, key: String) -> void:
	var before := p.duplicate(true)
	check(Tackle.exchange(p,op,key,100).has("error") and p==before,"atomic rejection "+op+" "+key)

func apply(p: Dictionary, op: String, key: String) -> Dictionary:
	return Tackle.exchange(p,op,key,100).game

func catch_one(p: Dictionary, species: String) -> Dictionary:
	var q := Progression.deploy(p,5,"pond",12)
	return Progression.settle(q,q.rev,"test",{"mode":5,"water":"pond","fish":[species],"count":1,"reason":"landed","fiber":false,"seed":12})

func rules() -> void:
	var p := Progression.fresh()
	check(Tackle.price("fly")==3 and Tackle.price("chum")==3,"rounded recipe markup")
	check(Progression.deploy(p,1,"pond",1).is_empty() and Progression.deploy(p,2,"pond",1).is_empty(),"rod ownership required")
	reject(p,"buy","worm")
	reject(p,"craft","relaxed")
	reject(p,"equip","timing")
	reject(p,"trade","worm")
	reject(p,"sell","fiber")
	p.shop.coins = 150
	for key in ["timing","relaxed","tide","master","keepsake","missing","reel"]:
		reject(p,"buy",key)
	p = apply(p,"gather","reeds")
	reject(p,"craft","timing")
	reject(p,"gather","reeds")
	check(Tackle.exchange(p,"gather","reeds",125).game.shop.reed==6,"regrowth boundary")
	p = apply(p,"gather","flax")
	p = apply(p,"craft","timing")
	p = apply(p,"craft","relaxed")
	check(p.shop.reed==0 and p.fiber==0 and p.shop.rod=="relaxed" and p.shop.owned.timing,"two crafted rods")
	reject(p,"craft","timing")
	p = apply(p,"equip","tracking")
	check(p.shop.rod=="tracking","return to starter")
	p = apply(p,"buy","cap")
	check(p.shop.cap and not apply(p,"equip","cap").shop.cap,"cosmetic toggle")
	reject(p,"buy","cap")
	p.xp = 60
	p = Tackle.exchange(p,"gather","reeds",126).game
	p = Tackle.exchange(p,"gather","flax",126).game
	reject(p,"craft","tide")
	p = apply(p,"buy","reel")
	check(p.shop.reel=="reel" and p.shop.coins==110,"brass reel")
	p = apply(p,"craft","tide")
	check(p.shop.reel=="tide" and p.shop.owned.reel and p.fiber==0 and p.shop.reed==0,"reel upgrade")
	p = apply(apply(p,"buy","fiber"),"buy","reed")
	p = apply(p,"craft","tie")
	check(p.bait["Dry fly"]==33 and p.fiber==0 and p.shop.coins==103,"tie flies")
	var basic := Progression.start_trial(Progression.deploy(p,0,"pond",12),"pond",42,false,false)
	p = apply(apply(p,"buy","reed"),"craft","scent")
	var cast := Progression.deploy(p,0,"pond",12)
	var sim := Progression.start_trial(cast,"pond",42,false,false)
	check(sim.reel_rank==2 and is_equal_approx(sim.wait,basic.wait*0.7) and cast.shop.chum==1 and cast.bait.Worm==29,"chum and reel applied")
	p = catch_one(Progression.fresh(),"perch")
	reject(p,"cut",p.bag[0].id)
	for i in 9:
		p = catch_one(p,"bluegill")
	check(Progression.used(p)==Progression.capacity(p),"full bag fixture")
	p.shop.coins = 40
	reject(p,"gather","reeds")
	reject(p,"buy","fiber")
	var id: String = p.bag[3].id
	var q := apply(p,"cut",id)
	check(q.bag.size()==9 and q.shop.chum==4 and q.book==p.book and Progression.used(q)==12,"cut into freed slot")
	reject(q,"sell_fish",id)
	p = apply(p,"buy","pack")
	check(Progression.capacity(p)==16 and p.shop.coins==8,"permanent capacity upgrade")
	reject(p,"buy","pack")
	p = apply(p,"sell_fish",id)
	check(p.shop.coins==16 and p.bag.size()==9,"exact fish sale")
	reject(p,"sell_fish",id)
	p.shop.reed = 9999
	reject(p,"buy","reed")
	p.shop.coins = -1
	check(not Progression.valid(p),"negative balance invalid")

func migration() -> void:
	var folder := "user://tests/shop-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var old := ProfileStore.new(folder).load_profile()
	old.schema = 2
	old.game.erase("shop")
	old.game.mode = 2
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join("profile_0.json")
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var saved := ProfileStore.new(folder).load_profile()
	check(saved.id==old.id and saved.schema==3 and saved.game.shop.rod=="relaxed" and saved.game.shop.owned.relaxed,"schema 2 retains equipped rod")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(folder)

func _initialize() -> void:
	rules()
	migration()
	print("RESULT ",passed," passed, ",failed," failed, 0 skipped")
	quit(1 if failed else 0)
