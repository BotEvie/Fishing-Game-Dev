extends SceneTree

const S := FishingTrial.Stage
const STEP := 1.0/60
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

func begin(mode: int, fixture_seed := 42, familiar := false, group := false) -> FishingTrial:
	var s := FishingTrial.new()
	var kit: Dictionary = s.rules.equipment[s.METHODS[mode]]
	s.begin(mode,"pond" if mode<4 else "coast",kit.tool,kit.bait,fixture_seed,false,familiar,false,group)
	return s

func advance(s: FishingTrial, seconds: float) -> void:
	for i in ceili(seconds*60):
		s.advance(STEP)

func wait_target(s: FishingTrial) -> void:
	for i in 360:
		if s.stage not in [S.DEPLOY,S.WAIT]:
			break
		s.advance(STEP)

# Drive the same public control methods used by the lab, with no UI or reward bypass.
func fish(s: FishingTrial, reaction_frames := 1) -> void:
	var held := false
	var pending := false
	for i in 3000:
		if s.stage == S.IDLE:
			return
		if i%reaction_frames==0:
			match s.stage:
				S.BITE:
					if s.time>=0.25:
						s.press(s.attempt)
				S.CIRCLE:
					if s.in_arc() and s.last_lap!=floori(s.time/s.lap_time()):
						s.press(s.attempt)
				S.FLY,S.TRACK:
					if s.direct_steering():
						s.steer(s.attempt,s.zone)
					elif held != (s.marker>=s.zone):
						held = not held
						if held:
							s.press(s.attempt)
				S.NET:
					if s.time-s.last_pull >= (0.86 if s.group_net else 0.12):
						for f in s.floats:
							if f.length() >= s.radius*0.78:
								s.press(s.attempt,f)
								break
				S.AIM:
					if s.time > 0.45:
						s.press(s.attempt,s.shadow)
		s.advance(STEP,held)

func validation() -> void:
	var s := FishingTrial.new()
	check(not s.begin(3,"coast","Fly rod","Dry fly",42) and not s.begin(4,"pond","Cast net","",42),"habitats")
	check(not s.begin(0,"pond","Shore spear","Worm",42) and not s.begin(2,"pond","Pond rod","Dry fly",42),"gear and bait")
	check(not s.begin(99,"pond","","",1) and not s.begin(0,"void","Pond rod","Worm",42),"unknown method and water")
	check(s.supplies.Worm==30 and s.attempt==0,"rejections are free")
	s = begin(0)
	check(s.supplies.Worm==29 and not s.begin(0,"pond","Pond rod","Worm",42),"single deployment cost")
	advance(s,1.0)
	check(s.stage==S.WAIT and s.targets.is_empty(),"no early selection")
	s.press(1)
	wait_target(s)
	var lock := s.targets.duplicate()
	check(s.stage==S.BITE and lock.size()==1 and s.misses==1,"bite selects exactly once")
	s.press(1)
	s.press(1)
	check(s.targets==lock and s.stage==S.TRACK and is_equal_approx(s.progress,0.15),"locked target and 15 percent start")
	s.cancel(1)
	s.cancel(1)
	check(s.supplies.Worm==29 and s.records.size()==1 and s.targets.is_empty() and s.records[0].count==0,"cancel exactly once")
	s.begin(0,"pond","Pond rod","Worm",42)
	wait_target(s)
	s.press(1)
	s.cancel(1)
	check(s.stage==S.BITE and s.supplies.Worm==28,"stale input ignored")
	advance(s,2)
	check(s.records.back().reason=="late hook" and s.targets.is_empty(),"hook window timeout cleanup")
	s.supplies.Worm = 0
	check(not s.begin(0,"pond","Pond rod","Worm",42),"empty bait rejected")
	s = FishingTrial.new()
	s.rules = FishingTrial.DEFAULT.duplicate(true)
	s.rules.charge_at = "bite"
	s.begin(0,"pond","Pond rod","Worm",42)
	s.cancel(s.attempt)
	check(s.supplies.Worm==30,"alternative bait policy before bite")
	s.begin(0,"pond","Pond rod","Worm",42)
	wait_target(s)
	s.cancel(s.attempt)
	check(s.supplies.Worm==29,"alternative policy charges once at bite")

func mechanics() -> void:
	var a := begin(0)
	var b := begin(1)
	var c := begin(2)
	for s in [a,b,c]:
		wait_target(s)
		s.press(s.attempt)
	check(a.targets==b.targets and b.targets==c.targets and a.wait==c.wait and b.wait==a.wait,"matched rod fixtures")
	a.steer(1,0)
	advance(a,1.5)
	check(a.stage==S.IDLE and a.records[0].reason=="line slipped" and a.progress<=0,"tracking loses at zero")
	check(b.angle==0 and b.progress==0,"circle starts at top")
	b.press(1)
	while not b.in_arc():
		b.advance(STEP)
	b.press(1)
	check(b.progress==0 and b.misses==1,"miss costs one lap")
	advance(b,16)
	check(b.records[0].reason=="out of laps","six-lap timeout")
	advance(c,14.9-c.elapsed)
	check(c.stage==S.REEL and c.records.is_empty(),"relaxed delay")
	advance(c,0.2)
	check(c.records[0].count==1 and c.records[0].presses==1,"passive reel after hook")
	for value in [42,73,5]:
		var relaxed := begin(2,value)
		wait_target(relaxed)
		advance(relaxed,1.2)
		relaxed.press(relaxed.attempt)
		check(is_equal_approx(relaxed.reel_remaining()+relaxed.elapsed,15.0),"countdown includes bite delay %d" % value)
		advance(relaxed,15)
		check(absf(relaxed.records[0].seconds-15.0)<STEP and relaxed.records[0].count==1,"15s total even with late hook %d" % value)
	a = begin(0)
	fish(a)
	a.press(1)
	a.cancel(1)
	check(a.progress>=1 and a.records.size()==1 and a.records[0].count==1,"tracking wins at 100 percent once")
	var fly := begin(3)
	wait_target(fly)
	advance(fly,0.15)
	var right := fly.marker
	for i in 12:
		fly.advance(STEP,true)
	check(fly.stage==S.FLY and right>0.5 and fly.marker<0.5 and fly.targets.is_empty(),"fly hold left release right")
	for i in 180:
		fly.advance(STEP,fly.marker>0.5)
		if fly.stage==S.TRACK:
			break
	check(fly.stage==S.TRACK and fly.targets.size()==1 and fly.progress==0.15,"fly links to moving target")
	var hook_marker := fly.marker
	fly.steer(fly.attempt,0.0)
	check(fly.marker==hook_marker,"fly rejects direct positioning")
	for i in 6:
		fly.advance(STEP,true)
	var left := fly.marker
	var zone := fly.zone
	advance(fly,0.1)
	check(left<hook_marker and fly.marker>left and fly.zone!=zone,"moving fly zone with hold left and release right")
	var net := begin(4)
	var known := begin(4,42,true)
	var unattended := begin(4)
	fish(net)
	fish(known)
	advance(unattended,15)
	check(net.records[0].count==4 and net.records[0].count>unattended.records[0].count,"net quantity depends on retention")
	check(known.score==net.score and known.records[0].fish==net.records[0].fish,"net ignores familiarity")
	check(net.floats.is_empty() and net.targets.is_empty() and net.records.size()==1,"batch cleanup")
	var group := begin(4,42,false,true)
	fish(group)
	check(group.records[0].count>1,"group net controls")
	var spear := begin(5)
	wait_target(spear)
	spear.press(1,Vector2(3,3))
	check(spear.records[0].count==0,"spear miss")
	spear = begin(5)
	wait_target(spear)
	spear.press(1,spear.shadow)
	spear.press(1,spear.shadow)
	check(spear.records.size()==1 and spear.records[0].count==1,"single validated spear hit")
	var assisted := FishingTrial.new()
	assisted.begin(1,"pond","Pond rod","Worm",42,true,true,true)
	wait_target(assisted)
	check(assisted.width>b.width and assisted.hook_window()>b.hook_window(),"tuning modifiers")
	var trained := FishingTrial.new()
	trained.begin(1,"pond","Pond rod","Worm",42,false,false,false,false,true)
	wait_target(trained)
	trained.press(1)
	while not trained.in_arc():
		trained.advance(STEP)
	trained.press(1)
	check(trained.progress>b.rules.hit_gain and trained.width>b.width,"style practice changes gain and arc")
	var veteran := begin(0,42,true)
	wait_target(veteran)
	check(veteran.width>a.width,"species familiarity widens tracking")
	var coastal := begin(5)
	advance(coastal,8)
	check(coastal.records[0].reason=="target escaped","spear timeout")
	var material := false
	for value in range(1,15):
		var batch := begin(4,value)
		fish(batch)
		if batch.records[0].fiber:
			material = true
			break
	check(material,"net fiber fixture")
	for i in 6:
		var s := begin(i)
		wait_target(s)
		s.cancel(1)
		check(s.stage==S.IDLE and s.targets.is_empty() and s.floats.is_empty() and s.records.size()==1,"cancel "+s.MODES[i])

func compare() -> void:
	var rates := []
	for i in 6:
		var total := 0.0
		var count := 0
		var wins := 0
		for value in [42,73,5]:
			var s := begin(i,value)
			fish(s)
			if s.records.is_empty():
				continue
			total += s.records[0].seconds
			count += s.records[0].count
			wins += int(s.records[0].count>0)
		var rate := 3600*count/maxf(0.01,total)
		rates.append(rate)
		print("BENCH ",FishingTrial.MODES[i],"   %.2fs   %.1f fish/h   %d/3" % [total/3,rate,wins])
		check(wins==3,"scripted success "+FishingTrial.MODES[i])
	check(rates[2]<minf(rates[0],rates[1]) and is_equal_approx(rates[2],240.0),"relaxed pace of 240 per active hour")
	check(rates[3]>maxf(rates[0],rates[1]),"precise fly throughput")
	for cadence in [12,36]:
		var total := 0.0
		var count := 0
		for value in [42,73,5]:
			var fly := begin(3,value)
			fish(fly,cadence)
			total += fly.records[0].seconds
			count += fly.records[0].count
		print("FLY every %d ticks   %.2fs   %.1f fish/h   %d/3" % [cadence,total/3,3600*count/total,count])

func run() -> void:
	validation()
	mechanics()
	compare()
	print("RESULT ",passed," passed, ",failed," failed, 0 skipped")
	quit(1 if failed else 0)
