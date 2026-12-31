class_name FishingTrial
extends RefCounted

# The simulated authority owns targeting, timers, costs and terminal records.
enum Stage { IDLE, DEPLOY, WAIT, BITE, FLY, TRACK, CIRCLE, REEL, NET, RETRIEVE, AIM }
const MODES := ["Tracking", "Timing", "Relaxed", "Fly", "Net", "Spear"]
const METHODS := ["rod","rod","rod","fly","net","spear"]
const DEFAULT := preload("res://data/fishing/trials.tres")
var rules: FishingFixture = DEFAULT
var stage := Stage.IDLE
var mode := 0
var water := ""
var trial_seed := 42
var pro := false
var familiar := false
var trained := false
var assist := false
var group_net := false
var rng := RandomNumberGenerator.new()
var attempt := 0
var available := {}
var familiarity := {}
var style_rank := 0
var reel_rank := 0
var focus_rank := 0
var control_rank := 0
var targets: Array[String] = []
var supplies := {"Worm":30, "Dry fly":30}
var bait := ""
var spent := false
var records: Array[Dictionary] = []
var elapsed := 0.0
var time := 0.0
var wait := 0.0
var progress := 0.0
var width := 0.0
var speed := 1.0
var marker := 0.5
var zone := 0.5
var angle := 0.0
var last_lap := -1
var floats: Array[Vector2] = []
var radius := 1.0
var last_pull := -1.0
var score := 0.0
var shadow := Vector2.ZERO
var aim_radius := 0.0
var presses := 0
var misses := 0
var adjustments := 0
var hook_delay := -1.0
var feedback := ""
var flash := 0.0

func begin(index: int, place: String, tool: String, lure: String, seed_value: int,
		upgraded := false, known := false, easy := false, group := false, practiced := false) -> bool:
	if stage != Stage.IDLE or index < 0 or index >= METHODS.size():
		return false
	if not rules.eligible(METHODS[index],place,tool,lure):
		return false
	if lure != "" and supplies.get(lure,0) < 1:
		return false
	attempt += 1
	mode = index
	water = place
	bait = lure
	trial_seed = seed_value
	rng.seed = trial_seed
	pro = upgraded
	familiar = known
	trained = practiced
	assist = easy
	group_net = group
	spent = false
	elapsed = 0
	progress = 0
	presses = 0
	misses = 0
	adjustments = 0
	hook_delay = -1
	last_lap = -1
	last_pull = -1
	score = 0
	radius = 1
	marker = 0.5
	zone = 0.5
	angle = 0
	flash = 0
	wait = rng.randf_range(rules.wait_min,rules.wait_max)
	if rules.charge_at == "deploy":
		_debit()
	_enter(Stage.DEPLOY)
	return true

func _debit() -> void:
	if bait != "" and not spent:
		supplies[bait] -= 1
		spent = true

func _enter(next: Stage) -> void:
	stage = next
	time = 0

func _reserve() -> void:
	if not targets.is_empty():
		return
	if rules.charge_at == "bite":
		_debit()
	for i in (4 if mode == 4 else 1):
		var key := rules.select(water,rng,available)
		if key.is_empty():
			break
		targets.append(key)
		if available.has(key):
			available[key] -= 1
	var ranks := int(familiarity.get(targets[0],0)) if mode!=4 else 0
	familiar = mode!=4 and (familiar or ranks>0)
	var difficulty: float = rules.species[targets[0]].difficulty
	var bonus := (0.035 if trained else 0.0) + (0.07 if pro else 0.0) + (0.045 if familiar and mode != 4 else 0.0) + (0.11 if assist else 0.0)
	bonus += reel_rank*0.045 + 0.014*maxi(0,ranks-1) + 0.012*maxi(0,style_rank-1)
	width = clampf((rules.arc_width if mode == 1 else rules.tracking_width)/difficulty + bonus,0.12,0.65)
	speed = difficulty * (0.82 if pro else 1.0) * (0.78 if assist else 1.0)
	aim_radius = 0.20 + bonus

func _track() -> void:
	_enter(Stage.TRACK)
	progress = minf(0.4,rules.tracking_start+style_rank*0.025)
	zone = 0.5

func _flash(message: String) -> void:
	feedback = message
	flash = 0.48

func press(id: int, point := Vector2.ZERO) -> void:
	if id != attempt or stage == Stage.IDLE or not point.is_finite():
		return
	presses += 1
	match stage:
		Stage.WAIT:
			_flash("Wait for !")
			misses += 1
		Stage.BITE:
			hook_delay = time
			flash = 0
			match mode:
				0: _track()
				1:
					zone = rng.randf_range(0.28,0.72)
					_enter(Stage.CIRCLE)
				2: _enter(Stage.REEL)
		Stage.CIRCLE:
			var lap := floori(time / lap_time())
			if last_lap == lap:
				return
			last_lap = lap
			if in_arc():
				progress += rules.hit_gain * (1.36 if pro or trained else 1.0)
				_flash("Hit!")
				if progress >= 1:
					_finish("landed",1)
			else:
				misses += 1
				_flash("Miss • next lap")
		Stage.NET:
			if time - last_pull < (0.85 if group_net else 0.09):
				return
			last_pull = time
			if group_net:
				for i in floats.size():
					floats[i] *= 0.64
			else:
				for i in floats.size():
					if point.distance_to(floats[i]) <= (0.24 if assist else 0.17):
						floats[i] *= 0.24
						return
				misses += 1
		Stage.AIM:
			if point.distance_to(shadow) <= aim_radius:
				_finish("landed",1)
			else:
				misses += 1
				_finish("missed throw")

func lap_time() -> float:
	return rules.lap_seconds / speed

func in_arc() -> bool:
	return absf(wrapf(angle-zone,-0.5,0.5)) <= width/2

func deploy_time() -> float:
	return rules.net_deploy if mode == 4 else rules.cast_seconds

func hook_window() -> float:
	return (rules.bite_seconds+focus_rank*0.25+reel_rank*0.3) * (1.8 if assist else 1.0)

func direct_steering() -> bool:
	return stage == Stage.TRACK and mode == 0

func reel_remaining() -> float:
	return maxf(0, rules.relaxed_total_seconds - elapsed)

func steer(id: int, value: float) -> void:
	if id == attempt and direct_steering() and is_finite(value):
		var previous := marker
		marker = clampf(value,0,1)
		if not is_equal_approx(marker,previous):
			adjustments += 1

func advance(dt: float, held := false) -> void:
	if stage == Stage.IDLE or dt <= 0 or not is_finite(dt):
		return
	elapsed += dt
	time += dt
	flash = maxf(0,flash-dt)
	if mode == 3 and stage in [Stage.FLY, Stage.TRACK]:
		var drift := rules.fly_drift if stage == Stage.FLY else rules.fly_reel_drift
		drift *= 0.72 if assist else 1.0
		marker = clampf(marker + dt * drift * (-1 if held else 1),0,1)
	match stage:
		Stage.DEPLOY:
			if time >= deploy_time():
				match mode:
					3:
						width = 0.38 if assist else 0.29
						_enter(Stage.FLY)
					4:
						_reserve()
						for i in 4:
							floats.append(Vector2.RIGHT.rotated(i*TAU/4+0.5)*0.45)
						_enter(Stage.NET)
					_: _enter(Stage.WAIT)
		Stage.WAIT:
			if time >= (1.0 if mode == 5 else wait):
				_reserve()
				if mode == 5:
					_enter(Stage.AIM)
					_move_shadow()
				else:
					_enter(Stage.BITE)
		Stage.BITE:
			if time >= hook_window():
				_finish("late hook")
		Stage.FLY:
			var inside := absf(marker-0.5) <= width/2
			progress = maxf(0,progress + dt * ((1.18 if trained else 1.0)/rules.fly_hook_seconds if inside else -rules.fly_penalty))
			if progress >= 1:
				_reserve()
				_track()
				_flash("!  Hooked")
			elif time >= 12:
				_finish("lost fly")
		Stage.TRACK:
			var t := time * speed * rules.tracking_speed
			zone = 0.5 + (0.5-width/2)*(0.66*sin(t)+0.24*sin(2.31*t)+0.10*sin(3.69*t))
			var gain := rules.tracking_gain * (1.0+control_rank*0.06) * (1.15 if trained else 1.0) * (rules.fly_gain_factor if mode == 3 else 1.0) * (1.2 if pro else 1.0)
			progress += dt * (gain if absf(marker-zone)<=width/2 else -rules.tracking_loss)
			if progress >= 1:
				_finish("landed",1)
			elif progress <= 0:
				_finish("line slipped")
			elif time >= rules.tracking_timeout:
				_finish("tracking timeout")
		Stage.CIRCLE:
			angle = fposmod(time/lap_time(),1)
			if time >= lap_time()*rules.lap_limit:
				_finish("out of laps")
		Stage.REEL:
			# The deadline starts at deployment, but reel progress starts at the hook.
			progress = time / (time + reel_remaining())
			if progress >= 1:
				_finish("landed",1)
		Stage.NET:
			_net(dt)
		Stage.RETRIEVE:
			if time >= rules.net_retrieve:
				var count := clampi(floori(score*4.6),0,targets.size())
				_finish("landed" if count else "empty net",count)
		Stage.AIM:
			_move_shadow()
			if time >= rules.spear_window * (1.6 if assist else 1.0):
				_finish("target escaped")

func _net(dt: float) -> void:
	radius = lerpf(1,0.49,clampf(time/rules.net_duration,0,1))
	var inside := 0
	for i in floats.size():
		var drift := (0.167 + i*0.017) * (0.8 if pro or trained else 1.0) * (0.75 if assist else 1.0)
		floats[i] = floats[i].rotated(dt*0.22).normalized()*minf(1.23,floats[i].length()+dt*drift)
		if floats[i].length() <= radius:
			inside += 1
	score += dt * inside/(4.0*rules.net_duration)
	progress = minf(time/rules.net_duration,1)
	if progress >= 1:
		_enter(Stage.RETRIEVE)

func _move_shadow() -> void:
	var t := time * speed
	shadow = Vector2(1.42*sin(t*1.52+trial_seed),0.58*cos(t*2.1))

func cancel(id: int) -> void:
	if id == attempt and stage != Stage.IDLE:
		_finish("cancelled")

func _finish(reason: String, count := 0) -> void:
	if stage == Stage.IDLE:
		return
	var material := count > 0 and mode == 4 and rng.randf() < 0.35
	records.append({"id":attempt,"mode":mode,"technique":MODES[mode],"water":water,"seed":trial_seed,"pro":pro,
		"familiar":familiar,"trained":trained,"assist":assist,"group":group_net,"reason":reason,
		"seconds":elapsed,"presses":presses,"misses":misses,"adjustments":adjustments,
		"hook":hook_delay,"count":count,"fish":targets.slice(0,count),"fiber":material,
		"bait":bait if spent else "", "cost_policy":rules.charge_at,
		"selected":targets.duplicate(),"tool":rules.equipment[METHODS[mode]].tool})
	targets.clear()
	floats.clear()
	flash = 0
	_enter(Stage.IDLE)

func summary(index: int) -> Dictionary:
	var result := {"attempts":0,"wins":0,"seconds":0.0,"fish":0,"actions":0,"cancelled":0}
	for row in records:
		if row.mode != index:
			continue
		result.attempts += 1
		result.seconds += row.seconds
		result.fish += row.count
		result.actions += row.presses
		if row.count > 0:
			result.wins += 1
		if row.reason == "cancelled":
			result.cancelled += 1
	return result
