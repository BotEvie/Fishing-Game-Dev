class_name Orbit
extends Node3D

var yaw := 0.0
var pitch := -0.27
var spring := SpringArm3D.new()
var camera := Camera3D.new()

func _ready() -> void:
	add_child(spring)
	spring.collision_mask = 5
	spring.spring_length = 4.9
	spring.margin = 0.16
	spring.add_child(camera)
	camera.fov = 59
	camera.near = 0.05
	camera.current = true

func follow(at: Vector3) -> void:
	position = at + Vector3.UP*1.22
	rotation = Vector3(pitch,yaw,0)

func orbit(delta: Vector2, profile: Dictionary) -> void:
	yaw -= delta.x * 0.003 * profile.sensitivity
	pitch = clampf(pitch + delta.y * 0.003 * profile.sensitivity * (1 if profile.invert else -1), -1.14,0.25)
