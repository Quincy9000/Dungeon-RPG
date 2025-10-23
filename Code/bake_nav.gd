extends NavigationRegion3D

@export var bake_on_start = true

func _ready():
	Globals.rebake_scene.connect(bake)
	if bake_on_start:
		call_deferred("bake")

func bake():
	if not is_baking():
		bake_navigation_mesh(true)
