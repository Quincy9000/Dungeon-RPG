extends Node3D

var closed = true

@onready var anim = $"../AnimationPlayer"

const door_delay = 500

@onready var cooldown = Time.get_ticks_msec() + door_delay

func interact():
	if cooldown > Time.get_ticks_msec():
		return
	cooldown = Time.get_ticks_msec() + door_delay
	if closed:
		anim.play("open")
		closed = false
	else:
		anim.play("close")
		closed = true

func _on_animation_player_animation_finished(anim_name):
	if anim_name != "RESET":
		Globals.rebake_scene.emit()
