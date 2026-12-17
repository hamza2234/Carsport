class_name Traffic
extends Node3D
## Ambient traffic: CC0 Kenney cars spread over every lane, ahead of and behind
## the player. They cruise slower than the player so they get overtaken, and they
## pull aside when the player closes in, so the road feels alive without crashes.

const COUNT := 12
const SPAWN_AHEAD := 150.0
const SPAWN_BEHIND := 34.0
const DODGE_DISTANCE := 22.0
const GATE_CLEARANCE := 26.0
const DESPAWN_BEHIND := 34.0
const LANE_WIDTH := 3.0
## Open source vehicles: CarConcept (Khronos, CC BY 4.0), Cesium ground vehicle
## and milk truck (Apache 2.0). Painted per instance so the road stays varied.
const MODELS := ["carconcept", "carconcept", "carconcept", "ground-vehicle", "milk-truck"]

var car: CarController
var active := false
var _cars: Array[TrafficCar] = []
var _rng := RandomNumberGenerator.new()


class TrafficCar:
	var node: Node3D
	var wheels: Array = []
	var lane := 1
	var speed := 14.0
	var target_lane := 1


func _ready() -> void:
	_rng.randomize()


func setup(car_ref: CarController) -> void:
	car = car_ref


func start(base_speed: float) -> void:
	active = true
	if _cars.is_empty():
		_build_pool()
	for i in _cars.size():
		# Spread the whole field along the road: a third behind, the rest ahead.
		var t := float(i) / float(maxi(_cars.size() - 1, 1))
		var z_off := lerpf(SPAWN_BEHIND, -SPAWN_AHEAD, t) + _rng.randf_range(-6.0, 6.0)
		_place(_cars[i], z_off, base_speed)


func stop() -> void:
	active = false
	for c in _cars:
		c.node.visible = false


func _build_pool() -> void:
	for i in COUNT:
		var model_id: String = MODELS[i % MODELS.size()]
		var root: Node3D = _build_model(model_id)
		if root == null:
			root = CarBuilder.build(Color.WHITE, Color.WHITE, "")["root"]
		root.name = "Traffic%d" % i
		add_child(root)
		var tc := TrafficCar.new()
		tc.node = root
		tc.wheels = root.get_meta("wheels", [])
		tc.node.visible = false
		_cars.append(tc)


func _build_model(model_id: String) -> Node3D:
	var packed := ModelKit.scene("real", model_id)
	if packed == null:
		return null
	var holder := Node3D.new()
	var model: Node3D = packed.instantiate()
	model.scale = Vector3.ONE * 0.94
	model.rotation_degrees.y = 180.0
	holder.add_child(model)
	var tint := Color.from_hsv(_rng.randf(), _rng.randf_range(0.1, 0.7), _rng.randf_range(0.5, 0.95))
	if model_id == "carconcept":
		ModelKit.paint(model, "paint", tint)
	var box := ModelKit.aabb_in(holder)
	model.position.y = -box.position.y
	var wheels: Array = []
	for n in model.find_children("*", "Node3D", true, false):
		var node := n as Node3D
		var lname := String(node.name).to_lower()
		if not lname.begins_with("wheel"):
			continue
		var parent := node.get_parent() as Node3D
		if parent != null and String(parent.name).to_lower().begins_with("wheel"):
			continue
		node.set_meta("base_rot", node.rotation)
		wheels.append(node)
	holder.set_meta("wheels", wheels)
	return holder


func _place(tc: TrafficCar, z_offset: float, base_speed: float) -> void:
	tc.lane = _rng.randi_range(0, 2)
	tc.target_lane = tc.lane
	tc.speed = base_speed * _rng.randf_range(0.42, 0.78)
	tc.node.visible = true
	var z := (car.global_position.z if car != null else 0.0) + z_offset
	if _near_gate(z):
		z -= GATE_CLEARANCE
	tc.node.position = Vector3(_lane_x(tc.lane), 0.0, z)


func _near_gate(z: float) -> bool:
	var race := get_parent().get_node_or_null("RaceManager")
	if race == null:
		return false
	for r in race.get("rows"):
		var row: Node3D = r
		if absf(row.position.z - z) < GATE_CLEARANCE:
			return true
	return false


func _lane_x(lane: int) -> float:
	return (float(lane) - 1.0) * LANE_WIDTH


func _process(delta: float) -> void:
	if not active or car == null:
		return
	var car_z := car.global_position.z
	for tc in _cars:
		var node := tc.node
		node.position.z -= tc.speed * delta
		var gap := car_z - node.position.z  # >0 means the traffic car is ahead
		if gap > DESPAWN_BEHIND:
			_place(tc, -SPAWN_AHEAD - _rng.randf_range(0.0, 40.0), car.target_speed)
			continue
		# Pull aside so the player can overtake cleanly instead of driving through.
		if absf(gap) < DODGE_DISTANCE and tc.lane == car.lane:
			tc.target_lane = 0 if tc.lane == 1 else (2 if tc.lane == 0 else 1)
		elif absf(gap) > DODGE_DISTANCE * 2.2:
			tc.target_lane = _rng.randi_range(0, 2) if _rng.randf() < 0.004 else tc.target_lane
		var desired := _lane_x(tc.target_lane)
		node.position.x = lerpf(node.position.x, desired, 1.0 - exp(-delta * 2.2))
		if absf(node.position.x - desired) < 0.2:
			tc.lane = tc.target_lane
		for w in tc.wheels:
			var wheel: Node3D = w
			var base: Vector3 = wheel.get_meta("base_rot", Vector3.ZERO)
			wheel.rotation = Vector3(base.x - tc.speed * delta / 0.45, base.y, base.z)
