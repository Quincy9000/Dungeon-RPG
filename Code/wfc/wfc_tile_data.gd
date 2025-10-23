extends Resource

class_name WFCTileData

@export var scene: PackedScene
@export var n: int = -1
@export var s: int = -1
@export var e: int = -1
@export var w: int = -1
@export var angle: float = 0

func get_sides() -> PackedInt32Array:
	return [n, s, e, w].filter(func(a): return a > -1) as PackedInt32Array
