class_name Landing
extends Node3D

const S = preload("res://scripts/core/shapes.gd")
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 976
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("4b9dd4")
	sky.sky_horizon_color = Color("fff2ca")
	sky.sky_curve = 0.32
	e.sky.sky_material = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("ffefd9")
	e.ambient_light_energy = 0.42
	e.fog_enabled = true
	e.fog_light_color = Color("bde1de")
	e.fog_density = 0.005
	e.fog_sky_affect = 0.1
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	sun.light_color = Color("ffedcf")
	sun.light_energy = 0.86
	add_child(sun)
	var lake := MeshInstance3D.new()
	lake.mesh = PlaneMesh.new()
	lake.scale = Vector3(160,1,160)
	lake.position.y = -0.43
	var water := ShaderMaterial.new()
	water.shader = preload("res://scenes/world/lake.gdshader")
	lake.material_override = water
	add_child(lake)
	for i in 40:
		var angle := TAU*i/40
		var at := Vector3(sin(angle),0,cos(angle))
		var h := rng.randf_range(14,39)
		S.tube(self,at*68+Vector3.DOWN*2,Vector3(41,h*2,38),"679497" if i%2 else "729e9f",0.085,7)
		S.ball(self,at*43+Vector3.DOWN*2,Vector3(23, rng.randf_range(5,12),26),"56857a")
		for j in 5:
			var loc := at.rotated(Vector3.UP,j*0.032)*rng.randf_range(30,37)
			var ht := rng.randf_range(3.0,8.0)
			var shade: String = ["235650","326858","528164"][i%3]
			for tier in 3:
				var w := ht*(0.59-tier*0.105)
				S.tube(self,loc+Vector3.UP*ht*(0.23+tier*0.245),Vector3(w,ht*0.57,w),shade,0,7)
	for i in 14:
		var at := Vector3(rng.randf_range(-46,46),rng.randf_range(5,12),-48)
		for j in 3:
			S.ball(self,at+Vector3.RIGHT*4*j,Vector3(12, 5 if j==1 else 3,6),"fff7df")
	S.box(self,Vector3(0,-1,10),Vector3(30,1.88,20),"78a643")
	S.box(self,Vector3(0,-0.56,0.2),Vector3(30,0.9,1.45),"eac681")
	S.solid(self,Vector3(0,-0.57,10),Vector3(30,1,20),4)
	for i in 14:
		S.ball(self,Vector3(sin(i*0.69)*0.31,-0.049,1+i*1.3),Vector3(3.4,0.05,3.8),"c19b63")
	for i in 25:
		S.box(self,Vector3(0,-0.085,0.22-i*0.36),Vector3(2.8,0.165,0.343),["bd7949","d18e55","d6975b"][i%3])
	for x in [-1,1]:
		for i in 4:
			var at := Vector3(1.31*x,-0.28,-i*2.77)
			S.tube(self,at,Vector3(0.23,1.42,0.23),"724532")
			S.tube(self,at+Vector3.UP*0.56,Vector3(0.25,0.14,0.25),"e1bc79")
		# The shore and pier form a T-shaped walkable region.
		S.solid(self,Vector3(8.8*x,1,-5),Vector3(15,3,10),2)
		S.solid(self,Vector3(14.9*x,1,10),Vector3(1,3,20),2)
	S.solid(self,Vector3(0,1,-9),Vector3(30,3,1),2)
	S.solid(self,Vector3(0,1,19),Vector3(30,3,1),2)
	S.solid(self,Vector3(0,-0.55,-4),Vector3(2.8,1,9),4)
	for i in 54:
		var x := rng.randf_range(3.9,14.5) * (-1 if i%2 else 1)
		var z := rng.randf_range(0.6,19)
		if absf(x)<6 and z<9:
			continue
		tree_at(Vector3(x,0,z),rng.randf_range(0.65,1.52),i)
	for i in 70:
		var x := rng.randf_range(-15,15)
		if absf(x)<2:
			continue
		var r := rng.randf_range(0.28,1.3)
		var at := Vector3(x,-0.27,rng.randf_range(-1.6,0.35))
		S.ball(self,at,Vector3(r,r*0.82,r*1.15),"81857a" if i%2 else "a7a38f")
		if i%3 == 0:
			for j in 4:
				S.tube(self,at+Vector3(j*0.1,0.23,0),Vector3(0.08,rng.randf_range(0.5,1.25),0.08),"849538",0.5,5).rotation.z = (j-2)*0.17
	for i in 270:
		var at := Vector3(rng.randf_range(-14,14),0,rng.randf_range(0.45,18))
		if absf(at.x)<1.95:
			continue
		for j in 3:
			S.tube(self,at+Vector3(j*0.07,0.055,0),Vector3(0.105,rng.randf_range(0.16,0.43),0.08),"638d38",0,4).rotation.z = (j-1)*0.44
		if i%3 == 0:
			S.ball(self,at+Vector3.UP*0.20,Vector3(0.16,0.125,0.16),"fff1bd" if i%2 else "ffab38")
	var sign := Vector3(1.6,0,2.1)
	S.box(self,sign+Vector3.UP*0.67,Vector3(0.16,1.5,0.11),"794633")
	S.box(self,sign+Vector3.UP*1.25,Vector3(1.54,0.59,0.14),"9b582f")
	S.solid(self,sign+Vector3.UP*0.72,Vector3(0.32,1.54,0.26))
	var label := Label3D.new()
	label.position = sign + Vector3(0,1.26,0.089)
	label.text = "CEDAR\nLANDING"
	label.font_size = 32
	label.pixel_size = 0.006
	label.modulate = Color("fff4cc")
	label.outline_size = 0
	add_child(label)

func tree_at(at: Vector3, scale_factor: float, index: int) -> void:
	var stem := Node3D.new()
	add_child(stem)
	stem.position = at
	stem.scale = Vector3.ONE * scale_factor
	S.tube(stem,Vector3.UP*1.1,Vector3(0.58,2.6,0.58),"754937",0.65,8)
	S.solid(self,at+Vector3.UP*2,Vector3(0.52*scale_factor,4,0.52*scale_factor))
	var shades := ["226654","307d57","51934f"] if index%3 else ["477846","669538","8ba535"]
	for j in 3:
		var w := 3.45-0.67*j
		S.tube(stem,Vector3.UP*(2.47+j*1.12),Vector3(w,2.84,w),shades[j],0.025,9).rotation.y = j*0.4
