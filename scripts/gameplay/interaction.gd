class_name Interaction
extends RefCounted

var point: Vector3
var prompt: String
var message: String

func _init(at: Vector3, label: String, text: String) -> void:
	point = at
	prompt = label
	message = text

func available(origin: Vector3) -> bool:
	return origin.distance_to(point) <= 2.65
