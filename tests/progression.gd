extends SceneTree

const R = preload("res://scripts/gameplay/progression.gd")
var passed := 0
var failed := 0
var folder := "user://tests/progress-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
var owner := "0123456789abcdef0123456789abcdef"

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	if ok:
		passed += 1
		print("PASS ",title)
	else:
		failed += 1
		printerr("FAIL ",title)

func row(mode := 0, key := "perch", amount := 1, roll := 12) -> Dictionary:
	var fish := []
	for i in amount:
		fish.append(key)
	return {"mode":mode,"water":"coast" if mode==4 else "pond","count":amount,
		"seed":roll,"reason":"landed","fish":fish,"fiber":mode==4}

func rules() -> void:
	var p := R.fresh()
	check(R.valid(p) and R.used(p)==2 and R.capacity(p)==12,"fresh defaults")
	var q := R.deploy(p,0,"pond",21)
	var a := R.settle(q,q.rev,owner,row())
	check(R.valid(a) and a.bag.size()==1 and a.styles.rod==12 and a.xp==14 and a.book.perch.xp==8,"three independent XP awards")
	check(a.book.perch.count==1 and a.book.perch.g==a.bag[0].g and a.book.perch.mm==a.bag[0].mm,"first records")
	check(a.stock["pond/perch"]==1 and p.stock.is_empty() and q.stock.is_empty(),"individual counters")
	check(R.remaining(a,"pond",22).perch==32 and R.remaining(a,"pond",20).perch==31,"period rollover and rollback guard")
	check(R.settle(a,q.rev,owner,row()).is_empty(),"settled revision rejected")
	var b := R.deploy(a,3,"pond",21)
	b = R.settle(b,b.rev,owner,row(3,"perch",1,48))
	check(b.bag[0].id!=b.bag[1].id and b.styles.fly==12 and b.styles.rod==12 and b.book.perch.count==2,"unique instances and actual style")
	check(b.book.perch.mm==maxi(b.bag[0].mm,b.bag[1].mm) and b.book.perch.g==maxi(b.bag[0].g,b.bag[1].g),"maxima monotonic")
	var released := R.change(b,"release",b.bag[0].id)
	check(released.bag.size()==1 and released.book==b.book and released.stock==b.stock and released.xp==b.xp,"release retains history")
	check(R.change(released,"release",b.bag[0].id).is_empty(),"release replay")
	check(R.change(p,"learn","focus").is_empty() and R.change(p,"gear","").is_empty(),"no unearned skills or gear")
	check(R.unlocked(p,"Woodland") and not R.unlocked(p,"Jungle") and R.unlocked(b,"Jungle") and not R.unlocked(b,"missing"),"level-only access")
	var bigger := R.change(b,"learn","pockets")
	check(R.capacity(bigger)==16 and R.points(bigger)==0,"bag expansion costs a point")
	var known := R.start_trial(R.deploy(b,0,"pond",21),"pond",42,false,false)
	for i in 190:
		known.advance(1.0/60)
	check(known.targets==["perch"] and known.familiar,"real species bonus after bite")
	var spent := b.duplicate(true)
	spent.stock = {"pond/perch":32,"pond/bass":20}
	var partial := R.start_trial(R.deploy(spent,0,"pond",21),"pond",42,false,false)
	for i in 190:
		partial.advance(1.0/60)
	check(partial.targets==["bluegill"] and not partial.familiar,"filter depleted rows before familiarity")
	spent.stock["pond/bluegill"]=40
	check(R.deploy(spent,0,"pond",21).is_empty() and R.deploy(spent,0,"pond",22).stock.is_empty(),"depleted water and reset")
	var net := R.deploy(p,4,"coast",21)
	net = R.settle(net,net.rev,owner,row(4,"herring",4))
	check(net.bag.size()==4 and net.fiber==1 and net.styles.net==32 and net.book.herring.xp==32 and net.xp==40,"batch material and per-fish XP")
	var near := net.duplicate(true)
	near.stock = {"coast/herring":39,"coast/mackerel":32}
	var final_net := R.start_trial(near,"coast",42,false,false)
	for i in 100:
		final_net.advance(1.0/60)
	check(final_net.targets==["herring"] and not final_net.familiar,"net reserves last fish once and excludes familiarity")
	check(R.settle(near,near.rev,owner,row(4,"herring",2)).is_empty(),"oversubscribed batch rejected atomically")
	var full := R.fresh()
	for i in 10:
		full = R.deploy(full,5,"pond",21)
		full = R.settle(full,full.rev,owner,row(5))
		if i==5:
			check(R.deploy(full,4,"coast",21).is_empty(),"net reserves material slot too")
	check(R.used(full)==R.capacity(full) and R.deploy(full,1,"pond",21).is_empty() and full.bait.Worm==30,"full bag rejects before cost")
	for i in 60:
		full = R.change(full,"release",full.bag.front().id)
		full = R.deploy(full,5,"pond",22+i)
		full = R.settle(full,full.rev,owner,row(5))
	check(full.xp==335 and full.styles.spear==150 and full.book.perch.xp==96 and full.book.perch.count==70,"XP capped independently of records")
	for skill in R.BALANCE.data.skills:
		for rank in int(R.BALANCE.data.skills[skill].cap):
			full = R.change(full,"learn",skill)
	check(R.points(full)==0 and R.valid(full) and R.capacity(full)==20,"all skills maxable")
	var tuned := R.change(full,"gear","")
	check(tuned.gear and R.start_trial(tuned,"pond",42,false,false).hook_window()>R.RULES.bite_seconds,"tuned equipment and skill effects")
	var invalid := full.duplicate(true)
	invalid.bag[0].id=invalid.bag[1].id
	check(not R.valid(invalid),"duplicate fish IDs rejected")
	invalid = full.duplicate(true)
	invalid.stock["pond/bluegill"]=41
	check(not R.valid(invalid),"invalid stock rejected")

func migration() -> void:
	var store := ProfileStore.new(folder)
	var old := store.load_profile().duplicate(true)
	old.erase("game")
	old.keys.erase("journal")
	old.schema = 1
	old.id = owner
	old.name = "Alder"
	old.keys.forward = KEY_Q
	old.revision = 44
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(folder+"/profile_0.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var p := store.load_profile()
	check(p.schema==2 and p.name=="Alder" and p.id==owner and p.keys.forward==KEY_Q and p.keys.journal!=KEY_Q and store.valid(p),"schema 1 migration preserves custom controls")
	check(store.save() and FileAccess.get_file_as_string(folder+"/profile_0.json")==JSON.stringify(old),"migration leaves original generation intact")
	var cast := R.deploy(p.game,0,"pond",10)
	check(store.commit(0,cast),"persist deployment")
	var after := R.settle(cast,cast.rev,owner,row())
	check(store.commit(cast.rev,after),"persist catch")
	store = ProfileStore.new(folder)
	var restored := store.load_profile()
	check(restored.game.bag.size()==1 and restored.game.stock["pond/perch"]==1 and not store.commit(cast.rev,after),"reload and receipt replay")
	store.writable = false
	check(not store.commit(2,R.deploy(restored.game,0,"pond",10)) and restored.game.rev==2 and restored.game.bait.Worm==29,"storage failure rollback")
	var broken := restored.duplicate(true)
	broken.game.bag[0].mm=-99
	file = FileAccess.open(store._path(store.active),FileAccess.WRITE)
	file.store_string(JSON.stringify(broken))
	file.close()
	check(store.load_profile().game.rev==1 and store.notice!="","invalid fish falls back to previous valid generation")

func run() -> void:
	rules()
	migration()
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	print("RESULT ",passed," passed, ",failed," failed, 0 skipped")
	quit(1 if failed else 0)
