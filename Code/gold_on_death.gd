extends Node3D

var coin = preload("res://Scenes/gold_coin.tscn")

@export var amount = 10

const sideways_vel = 5
const up_vel = 5

func spawn_coins():
	for i in amount:
		spawn_coin(i)
		await get_tree().create_timer(i * 0.01).timeout
		
func spawn_coin(i):
	var coin_instance: RigidBody3D = coin.instantiate()
	get_tree().current_scene.add_child(coin_instance)
	var rand_vel = Vector3(randf_range(-sideways_vel, sideways_vel), 0, randf_range(-sideways_vel, sideways_vel))
	coin_instance.linear_velocity = Vector3.UP * up_vel + rand_vel
	coin_instance.angular_velocity = Vector3(randf() * 10, randf() * 10, randf() * 10)
	coin_instance.global_position = global_position + Vector3(0, 0.05 * i, 0)
