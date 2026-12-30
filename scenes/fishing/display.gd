class_name TrialDisplay
extends Control

const S := FishingTrial.Stage
const INK := Color("103833")
const WHITE := Color("fff6dd")
const GOLD := Color("ffcb70")
const CORAL := Color("f56042")
const MINT := Color("85ebc9")
const GLASS := Color("0e332fe6")
const BAR := 490.0
const UNIT := 120.0

var sim: FishingTrial
var tip := Vector2.ZERO
var technique := 0
var throw_at := Vector2.ZERO
var throw_time := 0.0
var pointer := Vector2.ZERO

func center() -> Vector2:
	return size*Vector2(0.66,0.49)

func point(pos: Vector2) -> Vector2:
	return (pos-center())/UNIT

func _draw() -> void:
	if throw_time > 0:
		var u := clampf((0.55-throw_time)*4,0,1)
		var head := tip.lerp(throw_at,u) - Vector2.DOWN*90*sin(u*PI)
		var dir := tip.direction_to(throw_at)
		draw_line(head-dir*94,head,Color("64351b"),5,true)
		draw_line(head-dir*17,head,WHITE,6,true)
		if u>=1:
			ring(throw_at,10+(0.30-throw_time)*130,Color(1,1,1,throw_time/0.30),3)
	var c := center()
	var t := sim.time
	var stage := sim.stage
	if stage == S.IDLE:
		return
	if technique == 4 and stage == S.DEPLOY:
		var u := clampf(t/sim.deploy_time(),0,1)
		var at := tip.lerp(c,u)-Vector2.DOWN*120*sin(u*PI)
		ring(at,12+u*108,WHITE,3)
		for i in 4:
			draw_circle(at+Vector2.from_angle(i*PI/2+0.5)*(12+u*42),12,GOLD)
	if technique <= 3:
		var fraction := clampf(t/sim.deploy_time(),0,1) if stage == S.DEPLOY else 1.0
		var at := tip.lerp(c,fraction) - Vector2.DOWN*sin(fraction*PI)*142
		if stage == S.WAIT:
			at.y += 3*sin(t*4)+10*pow(maxf(0,sin(5*t)),12)
		if stage == S.BITE:
			at.y += 14+4*sin(t*24)
		if stage == S.REEL:
			at = at.lerp(tip,sim.progress*0.83)
		if stage in [S.TRACK,S.CIRCLE,S.FLY]:
			at.y += 152 if stage==S.CIRCLE else 120
		draw_line(tip,at,Color("ffffffbd"),1.7,true)
		for i in 2:
			var phase := fposmod(t+i*0.6,1.2)/1.2
			ring(at+Vector2.DOWN*4,20+phase*42,Color(1,1,1,1-phase),2)
		draw_line(at,at+Vector2.UP*29,INK,5,true)
		draw_circle(at,13,INK,true,-1,true)
		draw_circle(at,10,WHITE,true,-1,true)
		draw_arc(at,6,PI,TAU,30,CORAL,9,true)
		draw_circle(at+Vector2.UP*29,5,CORAL)
		if stage == S.BITE or (technique==3 and stage==S.TRACK and t<0.48):
			var bubble := at+Vector2.UP*77
			draw_circle(bubble,32,INK,true,-1,true)
			draw_circle(bubble,28,GOLD,true,-1,true)
			word(bubble+Vector2.DOWN*14,"!",43,INK)
	match stage:
		S.TRACK,S.FLY:
			card(c-Vector2(275,68),Vector2(550,136))
			var origin := c-Vector2(BAR/2,0)
			draw_line(origin,origin+Vector2.RIGHT*BAR,Color("37635b"),26)
			var p := origin+Vector2.RIGHT*BAR*sim.zone
			var half := BAR*sim.width*0.5
			draw_rect(Rect2(p-Vector2(half,15),Vector2(half*2,30)),MINT)
			for side in [-1,1]:
				var end: Vector2 = p+Vector2.RIGHT*half*side
				draw_line(end+Vector2.UP*21,end+Vector2.DOWN*21,WHITE,3)
			var marker := origin+Vector2.RIGHT*sim.marker*BAR
			draw_circle(marker,15,INK,true,-1,true)
			draw_circle(marker,11,GOLD,true,-1,true)
			draw_line(marker+Vector2.UP*26,marker+Vector2.UP*13,GOLD,4)
			word(c+Vector2.UP*36,"HOOK" if stage==S.FLY else "REEL",16,MINT)
			meter(c+Vector2.DOWN*40)
		S.CIRCLE:
			draw_circle(c,136,GLASS,true,-1,true)
			ring(c,108,Color("557d73"),19)
			var start := (sim.zone-sim.width*0.5)*TAU-PI/2
			var stop := start+sim.width*TAU
			draw_arc(c,108,start,stop,80,MINT,23,true)
			for a in [start,stop]:
				draw_line(c+Vector2.from_angle(a)*90,c+Vector2.from_angle(a)*126,WHITE,4,true)
			var v := Vector2.UP.rotated(sim.angle*TAU)
			draw_line(c+v*80,c+v*128,GOLD,5,true)
			draw_circle(c+v*108,12,GOLD,true,-1,true)
			word(c-Vector2(0,1),"%d%%" % roundi(sim.progress*100),35,WHITE)
			word(c+Vector2.DOWN*32,"Lap %d / %d" % [1+floori(t/sim.lap_time()),sim.rules.lap_limit],17,MINT)
		S.NET,S.RETRIEVE:
			var r := sim.radius*UNIT
			draw_circle(c,r,Color("0a363985"))
			ring(c,r,WHITE,4)
			for i in 4:
				var f := c+UNIT*sim.floats[i]
				draw_line(f,c+UNIT*sim.floats[(i+1)%4],Color("f8f4dbbc"),2,true)
			for i in 4:
				var f := c+UNIT*sim.floats[i]
				draw_circle(f,19,INK,true,-1,true)
				draw_circle(f,15,MINT if sim.floats[i].length() <= sim.radius else GOLD,true,-1,true)
				word(f+Vector2.DOWN*7,str(i+1) if sim.floats[i].length()<=sim.radius else "!",18,INK)
			word(c+Vector2.DOWN*7,"%ds" % ceili(sim.rules.net_duration-t) if stage==S.NET else "Lift",20,WHITE)
		S.AIM:
			var fish := c+sim.shadow*UNIT
			var extent := UNIT*sim.aim_radius
			var flip := 1 if cos(t*sim.speed*1.52+sim.trial_seed)>0 else -1
			draw_set_transform(fish,0,Vector2(flip,0.58))
			draw_circle(Vector2.ZERO,extent,INK,true,-1,true)
			draw_colored_polygon(PackedVector2Array([Vector2(-0.68,0)*extent,Vector2(-1.55,-1)*extent,Vector2(-1.55,1)*extent]),INK)
			draw_circle(Vector2.RIGHT*extent*0.53,3,WHITE)
			draw_set_transform(Vector2.ZERO)
			ring(fish,extent,WHITE,2)
			ring(pointer,12,GOLD,2)
	if sim.flash > 0:
		word(c+Vector2.UP*157,sim.feedback,24,GOLD)

func ring(at: Vector2, r: float, color: Color, thickness: float) -> void:
	draw_arc(at,r,0,TAU,72,color,thickness,true)

func word(at: Vector2, text: String, font_size: int, color: Color) -> void:
	var p := at-Vector2.RIGHT*200
	draw_string_outline(ThemeDB.fallback_font,p,text,HORIZONTAL_ALIGNMENT_CENTER,400,font_size,4,INK if color!=INK else Color.TRANSPARENT)
	draw_string(ThemeDB.fallback_font,p,text,HORIZONTAL_ALIGNMENT_CENTER,400,font_size,color)

func card(pos: Vector2, dimensions: Vector2) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = GLASS
	box.set_corner_radius_all(22)
	draw_style_box(box,Rect2(pos,dimensions))

func meter(at: Vector2) -> void:
	draw_line(at-Vector2(230,0),at+Vector2(150,0),Color("456c63"),9)
	draw_line(at-Vector2(230,0),at+Vector2(-230+380*sim.progress,0),GOLD,9)
	word(at+Vector2(202,7),"%d%%" % roundi(sim.progress*100),18,WHITE)
