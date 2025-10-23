class_name Layers

static func get_layer(layer: int) -> int:
	return 1 << layer

static func get_layers(layers: Array[int]) -> int:
	var total_layers = 0
	for i in layers:
		total_layers |= 1 << (i-1)
	return total_layers
