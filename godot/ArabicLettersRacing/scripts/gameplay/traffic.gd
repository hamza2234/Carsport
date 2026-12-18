class_name Traffic
extends Node3D
## Ambient traffic: CC0 Kenney cars spread over every lane, ahead of and behind
## the player. They cruise slower than the player so they get overtaken, and they
## pull aside when the player closes in, so the road feels alive without crashes.

const COUNT := 34
const SPAWN_AHEAD := 340.0
const SPAWN_BEHIND := 30.0
const SPAWN_NEAR := 130.0
const MIN_SPACING := 9.0
const DODGE_DISTANCE := 22.0
const GATE_CLEARANCE := 26.0
const DESPAWN_BEHIND := 30.0
const LANE_WIDTH := 3.0
## Open source vehicles: CarConcept (Khronos, CC BY 4.0), Cesium ground vehicle
## and milk truck (Apache 2.0). Painted per instance so the road stays varied.
const MODELS := ["carconcept", "carconcept", "carconcept", "ground-vehicle", "milk-truck"]

signal player_hit(node: Node3D)

var car: CarController
var active := false
var _cars: Array[TrafficCar] = []
var _rng := RandomNumberGenerator.new()
## Letters of the unit being learned, floated above the cars that drive close to
## the player. Only a handful of tags exist, so the road stays cheap to draw.
var _letters: Array = []
var _tags: Array = []
const TAG_COUNT := 4
const TAG_RANGE := 75.0
const TAG_FONT := "res://assets/fonts/Almarai-ExtraBold.ttf"


class TrafficCar:
	var node: Node3D
	var wheels: Array = []
	var lane := 1
	var speed := 14.0
	var target_lane := 1
	var letter := ""


func _ready() -> void:
	_rng.randomize()


func setup(car_ref: CarController) -> void:
	car = car_ref


## Called when a level starts: the letters the child is learning ride on the cars.
func set_letters(letters: Array) -> void:
	_letters = letters
	_ensure_tags()
	for tc in _cars:
		tc.letter = _pick_letter()


func _ensure_tags() -> void:
	if not _tags.is_empty():
		return
	for i in TAG_COUNT:
		var tag := Label3D.new()
		tag.name = "LetterTag%d" % i
		tag.font = load(TAG_FONT)
		tag.text_direction = TextServer.DIRECTION_RTL
		tag.language = "ar"
		tag.font_size = 128
		tag.pixel_size = 0.0042
		tag.outline_size = 34
		tag.outline_modulate = Color(0.05, 0.07, 0.18, 0.95)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = false
		tag.shaded = false
		tag.render_priority = 3
		tag.visible = false
		add_child(tag)
		_tags.append(tag)


func _pick_letter() -> String:
	if _letters.is_empty():
		return ""
	return String(_letters[_rng.randi_range(0, _letters.size() - 1)])


func _update_tags(car_z: float) -> void:
	if _tags.is_empty():
		return
	var near: Array = []
	for tc in _cars:
		if not tc.node.visible or tc.letter == "":
			continue
		var d := absf(tc.node.position.z - car_z)
		if d < TAG_RANGE:
			near.append({"d": d, "car": tc})
	near.sort_custom(func(a, b): return float(a["d"]) < float(b["d"]))
	for i in _tags.size():
		var tag: Label3D = _tags[i]
		if i >= near.size():
			tag.visible = false
			continue
		var tc: TrafficCar = near[i]["car"]
		tag.visible = true
		tag.global_position = tc.node.global_position + Vector3(0.0, 2.45, 0.0)
		if tag.text != tc.letter:
			tag.text = tc.letter


func start(base_speed: float) -> void:
	active = true
	if _cars.is_empty():
		_build_pool()
	# Fill the whole run, not just the first metres: the field is respawned ahead
	# of the player for as long as the level lasts.
	for i in _cars.size():
		var t := float(i) / float(maxi(_cars.size() - 1, 1))
		var z_off := lerpf(SPAWN_BEHIND, -SPAWN_AHEAD, t) + _rng.randf_range(-5.0, 5.0)
		_place(_cars[i], z_off, base_speed)


func stop() -> void:
	active = false
	for tag in _tags:
		(tag as Label3D).visible = false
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
	var wheels := ModelKit.rig_wheels(holder, model)
	ModelKit.ground_on_wheels(holder, wheels)
	holder.set_meta("wheels", wheels)

	var hitbox := TrafficHitbox.new()
	hitbox.name = "Hitbox"
	hitbox.traffic = self
	hitbox.collision_layer = 2
	hitbox.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	var body_box := ModelKit.aabb_in(holder)
	shape.size = Vector3(maxf(body_box.size.x, 1.4), maxf(body_box.size.y, 1.0), maxf(body_box.size.z, 2.4))
	cs.shape = shape
	cs.position = body_box.get_center()
	hitbox.add_child(cs)
	holder.add_child(hitbox)
	return holder


func on_player_hit(hitbox: Node) -> void:
	player_hit.emit(hitbox.get_parent() as Node3D)


func _place(tc: TrafficCar, z_offset: float, base_speed: float) -> void:
	tc.lane = _rng.randi_range(0, 2)
	tc.target_lane = tc.lane
	tc.speed = base_speed * _rng.randf_range(0.45, 0.8)
	tc.node.visible = true
	var z := (car.global_position.z if car != null else 0.0) + z_offset
	tc.node.position = Vector3(_lane_x(tc.lane), 0.0, _free_z(z, tc))
	tc.letter = _pick_letter()
	var hitbox := tc.node.get_node_or_null("Hitbox")
	if hitbox != null:
		hitbox.set("crashed", false)
		hitbox.set_deferred("collision_layer", 2)


## Pushes a spawn point away from question gates and from the cars already on the
## road, so a recycled car never lands inside an arch or on top of another one.
func _free_z(z: float, ignore: TrafficCar) -> float:
	var origin := z
	for _i in 16:
		if _is_free(z, ignore):
			return z
		z = origin + _rng.randf_range(-40.0, 40.0)
	return origin


func _is_free(z: float, ignore: TrafficCar) -> bool:
	if _near_gate(z):
		return false
	for other in _cars:
		if other == ignore or not other.node.visible:
			continue
		if absf(other.node.position.z - z) < MIN_SPACING:
			return false
	return true


func _recycle(tc: TrafficCar) -> void:
	var base := maxf(car.target_speed, 20.0) if car != null else 20.0
	_place(tc, -_rng.randf_range(SPAWN_NEAR, SPAWN_AHEAD), base)


## A bumped car swerves out of the player's lane and speeds up, so the child is
## never stuck behind it after a crash.
func shove(node: Node3D) -> void:
	for tc in _cars:
		if tc.node != node:
			continue
		tc.target_lane = 0 if tc.lane != 0 else 2
		tc.speed = maxf(tc.speed, (car.current_speed if car != null else 20.0) * 0.9)
		return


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
	_update_tags(car_z)
	for tc in _cars:
		var node := tc.node
		node.position.z -= tc.speed * delta
		var gap := car_z - node.position.z  # >0 means the traffic car is ahead
		# Recycle once the car has dropped behind the player or drifted past the
		# far edge of the window, so the road stays busy for the whole level.
		if gap < -DESPAWN_BEHIND or gap > SPAWN_AHEAD:
			_recycle(tc)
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
			var rig: Dictionary = w
			var spin := rig.get("spin") as Node3D
			if spin == null:
				continue
			var radius := maxf(float(rig.get("radius", 0.45)), 0.16)
			var angle := float(rig.get("angle", 0.0)) - tc.speed * delta / radius
			rig["angle"] = angle
			spin.quaternion = Quaternion(rig.get("axle", Vector3.RIGHT) as Vector3, angle)
