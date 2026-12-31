class_name LandingMarket
extends Node3D

const S = preload("res://scripts/core/shapes.gd")
var signs := {}
var plants := {}
var store: ProfileStore
var last_second := -1

func _ready() -> void:
	var stall := Node3D.new()
	add_child(stall)
	stall.position = Tackle.STALL
	stall.rotation.y = 0.82
	for x in [-1,1]:
		S.box(stall,Vector3(x*1.36,1.28,-0.57),Vector3(0.12,2.72,0.12),"824925")
		S.box(stall,Vector3(x*1.36,1.1,0.43),Vector3(0.12,2.24,0.12),"824925")
		S.box(stall,Vector3(x*1.36,2.44,-0.17),Vector3(0.1,0.13,1.87),"96582e").rotation.x = 0.22
	for i in 9:
		var color := "df6538" if i%2==0 else "ffdf9c"
		S.box(stall,Vector3((i-4)*0.36,2.49,-0.12),Vector3(0.36,0.088,2.17),color).rotation.x = 0.22
		S.ball(stall,Vector3((i-4)*0.36,2.22,0.92),Vector3(0.37,0.33,0.1),color)
	S.box(stall,Vector3(0,0.34,0.23),Vector3(2.87,0.74,0.67),"985433")
	S.box(stall,Vector3(0,0.72,0.23),Vector3(3,0.12,0.78),"df9856")
	S.box(stall,Vector3(0,0.4,0.58),Vector3(2.33,0.44,0.08),"22564c")
	var sign := Label3D.new()
	sign.position = Vector3(0,0.4,0.63)
	sign.text = "PIP’S  TACKLE"
	sign.pixel_size = 0.007
	sign.font_size = 34
	sign.modulate = Color("ffdf9c")
	stall.add_child(sign)
	# Pip, a river otter in a blue apron.
	S.ball(stall,Vector3(0,0.91,-0.38),Vector3(0.78,0.94,0.68),"327786")
	S.ball(stall,Vector3(0,1.48,-0.32),Vector3(1.05,0.88,0.85),"a56036")
	for side in [-1,1]:
		S.ball(stall,Vector3(0.44*side,1.68,-0.36),Vector3.ONE*0.26,"81412b")
		S.ball(stall,Vector3(0.22*side,1.53,0.066),Vector3(0.093,0.14,0.078),"292025")
		S.ball(stall,Vector3(0.11*side,1.35,0.055),Vector3(0.31,0.27,0.18),"ffe2b5")
		S.ball(stall,Vector3(0.34*side,0.86,0.06),Vector3(0.23,0.19,0.36),"a56036")
		S.tube(stall,Vector3(0.91*side,0.92,0.26),Vector3(0.41,0.28,0.41),"885739")
		for i in 3:
			S.ball(stall,Vector3(0.91*side+0.12*(i-1),1.09,0.28),Vector3(0.09,0.23,0.09),"f4ad39" if side<0 else "eee6d1").rotation.z = (1-i)*0.3
	S.ball(stall,Vector3(0,1.42,0.16),Vector3(0.15,0.108,0.1),"382429")
	S.tube(stall,Vector3(0,1.87,-0.29),Vector3(0.73,0.24,0.72),"23514b",0.75)
	S.tube(stall,Vector3(0,1.79,-0.29),Vector3(0.8,0.08,0.81),"e8ae3f")
	S.solid(stall,Vector3(0,0.92,0),Vector3(2.83,1.92,1.37))
	for key in Tackle.PATCHES:
		_patch(key)

func _patch(key: String) -> void:
	var patch: Dictionary = Tackle.PATCHES[key]
	var plant := Node3D.new()
	add_child(plant)
	plant.position = patch.at
	plants[key] = plant
	S.ball(self,patch.at,Vector3(1.4,0.19,1.05),"96653c" if key=="worms" else "5c893e")
	for i in 9:
		var offset := Vector3(cos(i*2.4)*0.35,0,sin(i*2.4)*0.28)
		if key=="worms":
			S.ball(plant,offset+Vector3.UP*0.107,Vector3(0.18,0.077,0.08),"f68e69").rotation.y = i
		else:
			var h := 0.69+0.22*sin(i*1.35)
			S.tube(plant,offset+Vector3.UP*h*0.5,Vector3(0.076,h,0.076),"729539",0.42,6)
			var reed := key=="reeds"
			S.ball(plant,offset+Vector3.UP*h,Vector3(0.12,0.34,0.12) if reed else Vector3.ONE*0.17,"aa5d21" if reed else "989bff")
	var tag := Label3D.new()
	add_child(tag)
	tag.position = patch.at+Vector3.UP*1.31
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 38
	tag.outline_size = 10
	tag.modulate = Color("fff4c7")
	tag.visibility_range_end = 10
	signs[key] = tag

func _process(_dt: float) -> void:
	var now := int(Time.get_unix_time_from_system())
	if not store or (now==last_second and store.data.game.rev==last_rev):
		return
	last_second = now
	last_rev = store.data.game.rev
	for key in signs:
		var delay := int(store.data.game.shop.harvest.get(key,0))-now
		plants[key].visible = delay<=0
		signs[key].text = key.capitalize()+("   %ds"%delay if delay>0 else "   +")

var last_rev := -1
