extends Resource

class_name Stats

@export var run_speed: float = 10
@export var attack_speed: float = 1
@export var turn_speed: float = 25

var health: float = 100.0:
	get:
		return health
	set(value):
		health = clamp(value, 0, max_health)
var posture: int = 2
		
@export var max_health: float = 100.0
@export var max_damage: int = 10
@export var min_damage: int = 10
@export var posture_damage: int = 1
@export var max_posture: int = 2
@export var health_regeneration: float = 1 
@export var crit_chance: int = 0

# hesitation is a first time delay before an enemy attacks
@export var hesitation: float = 0

@export var attack_range: int = 2
@export var sight_range: float = 10

@export var field_of_view: float = 90

@export var team: String = "neutral"

@export var value: int = 0 # could be used for gold drop on death

func _init():
	health = max_health
	
var prev_damage = -1
var next_damage = -1

func get_damage():
	var rng = randi_range(1, 100)
	var damage = randi_range(min_damage, max_damage)
	if rng < crit_chance:
		#crit
		print(crit_chance)
		print(rng)
		print("crit")
		damage *= 2
	return damage
