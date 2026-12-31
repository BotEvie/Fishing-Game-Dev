class_name Angler
extends CharacterBody3D

const S = preload("res://scripts/core/shapes.gd")
const BODY_SCALE := 0.81
var cap: MeshInstance3D
var brim: MeshInstance3D
var gold_cap := false
var title: String
var authority: bool
var target: Vector3
var heading := 0.0
var state := "idle"
var rig := Node3D.new()
var torso := Node3D.new()
var limbs: Array[Node3D] = []
var phase := 0.0
var roll := 0.0
var previous := ""

func setup(display: String, own: bool, host: bool) -> void:
	title = display
	authority = host
	target = position
	# Scale around the feet, including the sit and roll offsets.
	var model := Node3D.new()
	model.scale = Vector3.ONE * BODY_SCALE
	add_child(model)
	model.add_child(rig)
	var collider: CollisionShape3D = $CollisionShape3D
	var capsule := collider.shape.duplicate() as CapsuleShape3D
	capsule.radius *= BODY_SCALE
	capsule.height *= BODY_SCALE
	collider.shape = capsule
	collider.position.y *= BODY_SCALE
	rig.add_child(torso)
	var coat := "e77438" if own else "33898a"
	var fur := "947060"
	var dark := "382c32"
	var cream := "ffedc5"
	for i in [-1,1]:
		var foot := Node3D.new()
		foot.position = Vector3(i * 0.14, 0.49, 0)
		rig.add_child(foot)
		limbs.append(foot)
		S.tube(foot,Vector3(0,-0.14,0),Vector3(0.213,0.3,0.21),"324451")
		S.ball(foot,Vector3(0,-0.36,0.04),Vector3(0.25,0.255,0.36),"583e34")
		var arm := Node3D.new()
		arm.position = Vector3(i * 0.325,0.89,0)
		torso.add_child(arm)
		limbs.append(arm)
		S.ball(arm,Vector3(0,-0.14,0),Vector3(0.22,0.41,0.25),coat)
		S.ball(arm,Vector3(0,-0.31,0),Vector3(0.17,0.2,0.2),dark)
	S.tube(torso,Vector3(0,0.69,0),Vector3(0.67,0.55,0.54),coat,0.81)
	S.tube(torso,Vector3(0,0.98,0),Vector3(0.65,0.16,0.58),"fbc354")
	S.ball(torso,Vector3(0,1.32,0),Vector3(1.02,0.84,0.83),fur)
	for i in [-1,1]:
		S.ball(torso,Vector3(i*0.35,1.63,0),Vector3(0.32,0.36,0.21),dark)
		S.ball(torso,Vector3(i*0.35,1.635,0.05),Vector3(0.23,0.25,0.17),"d69e84")
		S.ball(torso,Vector3(i*0.22,1.3,0.305),Vector3(0.43,0.29,0.18),dark).rotation.z = -i * 0.25
		S.ball(torso,Vector3(i*0.185,1.32,0.39),Vector3(0.107,0.145,0.07),"18191e")
		S.ball(torso,Vector3(i*0.185,1.35,0.422),Vector3.ONE*0.036,"ffffff")
		S.ball(torso,Vector3(i*0.105,1.18,0.376),Vector3(0.32,0.205,0.18),cream)
	S.ball(torso,Vector3(0,1.245,0.454),Vector3(0.14,0.11,0.1),dark)
	cap = S.tube(torso,Vector3(0,1.69,0),Vector3(0.68,0.18,0.67),"3b6756",0.71)
	brim = S.ball(torso,Vector3(0,1.64,0.32),Vector3(0.68,0.057,0.43),"345647")
	S.box(torso,Vector3(0,1.707,0.292),Vector3(0.13,0.085,0.022),"ffd576")
	S.box(torso,Vector3(0,0.71,-0.292),Vector3(0.48,0.47,0.21),"634137")
	S.box(torso,Vector3(0,0.8,-0.33),Vector3(0.51,0.2,0.19),"ac6840")
	S.box(torso,Vector3(0,0.72,-0.43),Vector3(0.085,0.13,0.02),"ffca65")
	for i in 5:
		S.ball(torso,Vector3(0.09*i,0.45+0.017*i*i,-0.24-0.095*i),Vector3.ONE*(0.21+0.028*i),dark if i%2==0 else fur)
	if not own:
		var label := Label3D.new()
		label.text = title
		label.position.y = 2.15 * BODY_SCALE
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 40
		label.outline_size = 10
		add_child(label)

func _process(dt: float) -> void:
	if not authority:
		position = position.lerp(target, 1-exp(-22*dt))
	rotation.y = lerp_angle(rotation.y,heading,1-exp(-18*dt))
	var moving := state in ["run","walk"]
	phase += dt * (15 if state == "run" else 10 if moving else 3)
	var stride := sin(phase)*0.65 if moving else 0.0
	var seated := state == "sit"
	rig.position.y = lerpf(rig.position.y,-0.34 if seated else 0.0,1-exp(-16*dt))
	torso.position.y = absf(sin(phase))*0.058 if moving else sin(phase)*0.012
	for i in 4:
		limbs[i].rotation.x = -1.42 if seated and i%2==0 else stride * (1 if i in [0,3] else -1)
	if state == "dodge" and previous != state:
		roll = 0
	previous = state
	if state == "dodge":
		roll = minf(1.0,roll+dt/Motor.ROLL_TIME)
		rig.rotation.x = TAU*roll
		rig.position = Vector3.UP*0.9 - rig.basis.y*0.9
	else:
		rig.rotation.x = 0
		rig.position.z = 0

func wear_cap(gold: bool) -> void:
	if gold_cap==gold:
		return
	gold_cap = gold
	for part in [cap,brim]:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("ffad30" if gold else ("3b6756" if part==cap else "345647"))
		part.material_override = material
