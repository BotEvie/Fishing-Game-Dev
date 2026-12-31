class_name Motor
extends RefCounted

const SPRINT_SPEED := 5.8
const ROLL_TIME := 0.32
const ROLL_START := 14.5
const ROLL_END := 9.0

var direction := Vector2.ZERO
var sprint := false
var sit := false
var facing := Vector2.UP
var dash := 0.0
var cooldown := 0.0
var state := "idle"
var stale := 0.0

func action(kind: String) -> bool:
	if dash > 0:
		return false
	if kind == "sit":
		sit = not sit
		return true
	if kind == "dodge" and cooldown <= 0 and not sit:
		dash = ROLL_TIME
		cooldown = 0.95
		if direction.length() > 0.01:
			facing = direction.normalized()
		return true
	return false

func advance(body: CharacterBody3D, dt: float) -> void:
	stale += dt
	if stale > 0.4:
		direction = Vector2.ZERO
	cooldown = maxf(0, cooldown - dt)
	var motion := Vector2.ZERO
	state = "idle"
	if dash > 0:
		state = "dodge"
		motion = facing * lerpf(ROLL_END,ROLL_START,dash/ROLL_TIME)
		dash -= dt
	elif sit:
		state = "sit"
	elif direction.length_squared() > 0.001:
		state = "run" if sprint else "walk"
		facing = direction.normalized()
		motion = direction * (SPRINT_SPEED if sprint else 3.25)
	body.velocity = Vector3(motion.x, 0, motion.y)
	body.move_and_slide()
