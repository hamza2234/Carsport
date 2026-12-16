class_name Traffic
extends Node3D
## Ambient traffic: cars that drive in the same lanes and get overtaken.
## They never collide with the player - they simply move aside when the player
## is close, so the road feels alive without adding unfair crashes.

const COUNT := 12
const SPAWN_AHEAD := 170.0
const DESPAWN_BEHIND := 30.0
const LANE_WIDTH := 3.0
const COLORS := [Color(0.85, 0.2, 0.2), Color(0.2, 0.4, 0.8), Color(0.9, 0.75, 0.2),
Color(0.25, 0.6, 0.35), Color(0.85, 0.85, 0.88), Color(0.35, 0.3, 0.35)]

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
		_place(_cars[i], -SPAWN_AHEAD - float(i) * 34.0, base_speed)


func stop() -> void:
	active = false
	for c in _cars:
		c.node.visible = false


func _build_pool() -> void:
	for i in COUNT:
		var color: Color = COLORS[i % COLORS.size()]
		var built := CarBuilder.build(color, Color(0.9, 0.9, 0.9))
		var root: Node3D = built["root"]
		root.name = "Traffic%d" % i
		add_child(root)
		var tc := TrafficCar.new()
		tc.node = root
		tc.wheels = built["wheels"]
		tc.node.visible = false
		_cars.append(tc)


func _place(tc: TrafficCar, z_offset: float, base_speed: float) -> void:
	tc.lane = _rng.randi_range(0, 2)
	tc.target_lane = tc.lane
	tc.speed = base_speed * _rng.randf_range(0.45, 0.78)
	tc.node.visible = true
	tc.node.position = Vector3(_lane_x(tc.lane), 0.0, (car.global_position.z if car != null else 0.0) + z_offset)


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
		# move aside only when the player is right behind, so the lanes feel busy
		if absf(gap) < 13.0 and tc.lane == car.lane:
			tc.target_lane = 0 if tc.lane == 1 else (2 if tc.lane == 0 else 1)
		var desired := _lane_x(tc.target_lane)
		node.position.x = lerpf(node.position.x, desired, 1.0 - exp(-delta * 2.2))
		if absf(node.position.x - desired) < 0.2:
			tc.lane = tc.target_lane
		for w in tc.wheels:
			var wheel: Node3D = w
			wheel.rotation.x -= tc.speed * delta / 0.34
