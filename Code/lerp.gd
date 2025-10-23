class_name Math

static func smaller(a: float, b: float) -> float:
	if abs(a) < abs(b):
		return a
	else:
		return b
		
static func smallerv(a: Vector3, b: Vector3)->Vector3:
	var x = smaller(a.x, b.x)
	var y = smaller(a.y, b.y)
	var z = smaller(a.z, b.z)
	return Vector3(x, y, z)

static func bigger(a: float, b: float) -> float:
	if abs(a) > abs(b):
		return a
	else:
		return b
		
static func is_bigger(a: float, b: float) -> bool:
	return abs(a) > abs(b)
	
static func is_biggerv(a: Vector3, b: Vector3) -> bool:
	return a.length() > b.length()

# returns the longests parts (pos or neg) of both vectors
static func biggerv(a: Vector3, b: Vector3) -> Vector3:
	var x = bigger(a.x, b.x)
	var y = bigger(a.y, b.y)
	var z = bigger(a.z, b.z)
	return Vector3(x, y, z)
	
static func lerpd(a: float, b: float, decay: float, dt: float) -> float:
	return b+(a-b)*exp(-decay*dt)

static func lerpdv(a: Vector3, b: Vector3, decay: float, dt: float) -> Vector3:
	var x = lerpd(a.x, b.x, decay, dt)
	var y = lerpd(a.y, b.y, decay, dt)
	var z = lerpd(a.z, b.z, decay, dt)
	return Vector3(x, y, z)
