extends Node3D
class_name Model

signal on_animation_finished(animation_name: StringName)
signal on_animation_started(animation_name: StringName)

@export var stats: Stats

@onready var anim: AnimationTree = $AnimationTree

func get_playback() -> AnimationNodeStateMachinePlayback:
	return anim.get("parameters/playback")

func _ready():
	anim.animation_started.connect(_on_anim_start)
	anim.animation_finished.connect(_on_anim_finished)

func _on_anim_start(animation):
	on_animation_started.emit(animation)

func _on_anim_finished(animation):
	on_animation_finished.emit(animation)
	
func has_animation(animation_name: String) -> bool:
	return anim.tree_root.has_node(animation_name)
	
func set_anim_length(animmation_name: String, seconds: float):
	if has_animation(animmation_name):
		var sm = anim.tree_root as AnimationNodeStateMachine
		var an: AnimationNodeAnimation = sm.get_node(animmation_name)
		an.stretch_time_scale = true
		an.timeline_length = seconds

func play(animation: String, immediate: bool = false, reset: bool = true):
	var playback: AnimationNodeStateMachinePlayback = anim.get("parameters/playback")
	if not has_animation(animation):
		printerr("WARNING: NO ANIMATION %s EXISTS" % animation)
		return
	if immediate:
		playback.start(animation, reset)
	else:
		playback.travel(animation, reset)

func is_playing(animation_name: StringName):
	var playback:AnimationNodeStateMachinePlayback = anim.get("parameters/playback")
	return playback.get_current_node().to_lower().contains(animation_name.to_lower())
