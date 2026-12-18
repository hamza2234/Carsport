class_name CarController
extends CharacterBody3D
## Physics driven car: constant forward motion, lane steering by swipe, real collisions.

signal hit_gate(gate: Node)
signal hit_traffic(body: Node)
signal lane_changed(lane: int)

const LANE_WIDTH := 3.0
const WHEEL_RADIUS := 0.45
const WHEELBASE := 2.7
const TRACK_WIDTH := 1.8
const MAX_STEER := 0.52
const BOOST_MULT := 2.15
const BOOST_ACCEL := 4.2
const BOOST_TOP_SPEED := 58.0
const MAX_LATERAL := 8.5
const ROAD_HALF := 4.2
const STEER_METERS_PER_PIXEL := 0.017
const LANE_MAGNET := 0.9
const STEER_DEADZONE := 0.6

var lane := 1
var target_speed := 0.0
var current_speed := 0.0
var speed_scale := 1.0
var acceleration := 9.0
var stopped := false
var boost := false
## Set while the question is being read: the pedal does nothing until the child
## has heard the letter and the car is released.
var boost_locked := false
## Set while a question is being read: the car stops dead and cannot creep.
var hold := false

var visual: Node3D
var wheels: Array = []
var _steer := 0.0
var _desired_x := 0.0
var _steering := false
var _wheel_angle := 0.0
var _dust: CPUParticles3D
var _body_pivot: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	floor_snap_length = 0.0
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.86, 1.05, 4.3)
	shape.shape = box
	shape.position = Vector3(0, 0.60, 0)
	add_child(shape)

	_body_pivot = Node3D.new()
	_body_pivot.name = "Pivot"
	add_child(_body_pivot)
	_build_visual(Content.car_by_id(SaveGame.selected_car))


func _build_visual(car_def: Dictionary) -> void:
	for child in _body_pivot.get_children():
		child.queue_free()
		_body_pivot.remove_child(child)
	var color := Color(String(car_def.get("color", "#E53935")))
	var accent := Color(String(car_def.get("accent", "#FFD54F")))
	var built := CarBuilder.build(color, accent, String(car_def.get("id", "")))
	visual = built["root"]
	wheels = built["wheels"]
	_body_pivot.add_child(visual)


func set_car(car_id: String) -> void:
	SaveGame.selected_car = car_id
	SaveGame.save_profile()
	_build_visual(Content.car_by_id(car_id))


func _add_dust() -> void:
	_dust = CPUParticles3D.new()
	_dust.emitting = false
	_dust.amount = 18
	_dust.lifetime = 0.7
	_dust.position = Vector3(0, 0.15, 2.1)
	_dust.direction = Vector3(0, 0.4, 1.0)
	_dust.spread = 25.0
	_dust.gravity = Vector3(0, -1.4, 0)
	_dust.initial_velocity_min = 1.5
	_dust.initial_velocity_max = 4.0
	_dust.scale_amount_min = 0.10
	_dust.scale_amount_max = 0.28
	_dust.color = Color(0.85, 0.83, 0.8, 0.18)
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.22, 0.22)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = Color(0.9, 0.88, 0.85, 0.5)
	mat.albedo_texture = Mats.tex("concrete")
	mesh.material = mat
	_dust.mesh = mesh
	add_child(_dust)


func lane_center_x(lane_index: int) -> float:
	return (float(lane_index) - 1.0) * LANE_WIDTH


func request_lane(dir: int) -> void:
	if stopped:
		return
	var next := clampi(lane + dir, 0, 2)
	if next == lane:
		return
	lane = next
	_desired_x = lane_center_x(lane)
	lane_changed.emit(lane)
	Sound.play_sfx("whoosh", -6.0, 0.9 + float(lane) * 0.06)


## Continuous steering: the finger drag moves the car freely inside the road.
## Near a lane centre the car is pulled in gently, so holding the middle lane is easy.
func steer_by_pixels(dx: float) -> void:
	if stopped:
		return
	_steering = true
	if absf(dx) > STEER_DEADZONE:
		_desired_x = clampf(_desired_x + dx * STEER_METERS_PER_PIXEL, -ROAD_HALF, ROAD_HALF)
	var nearest := lane_center_x(clampi(int(round(_desired_x / LANE_WIDTH)) + 1, 0, 2))
	if absf(_desired_x - nearest) < LANE_MAGNET:
		_desired_x = lerpf(_desired_x, nearest, 0.28)
	lane = clampi(int(round(_desired_x / LANE_WIDTH)) + 1, 0, 2)


## Released finger: settle on the nearest lane centre instead of snapping hard.
func release_steer() -> void:
	if not _steering:
		return
	_steering = false
	var snapped := clampi(int(round(_desired_x / LANE_WIDTH)) + 1, 0, 2)
	if snapped != lane:
		lane = snapped
		lane_changed.emit(lane)
	_desired_x = lane_center_x(lane)


func reset_to_start() -> void:
	lane = 1
	_desired_x = 0.0
	_steering = false
	global_position = Vector3(0, 0, 0)
	velocity = Vector3.ZERO
	current_speed = 0.0
	target_speed = 0.0
	stopped = false
	_steer = 0.0
	speed_scale = 1.0
	boost = false
	boost_locked = false
	_wheel_angle = 0.0
	for w in wheels:
		var rig: Dictionary = w
		rig["angle"] = 0.0
		var spin := rig.get("spin") as Node3D
		if spin != null:
			spin.quaternion = Quaternion.IDENTITY
		var steer_pivot := rig.get("steer") as Node3D
		if steer_pivot != null:
			steer_pivot.rotation = Vector3.ZERO
	if _body_pivot != null:
		_body_pivot.rotation = Vector3.ZERO


func stop_car() -> void:
	stopped = true
	target_speed = 0.0
	current_speed = 0.0
	velocity = Vector3.ZERO
	if _dust != null:
		_dust.emitting = false


func resume_car(speed: float) -> void:
	stopped = false
	target_speed = speed


## Real steering geometry: the inner wheel of a turn is cranked further than the
## outer one (Ackermann), so the tyres never fight the turn and the front axle
## looks like a real car instead of two parallel wheels.
func _ackermann(rig: Dictionary) -> float:
	if absf(_steer) < 0.02:
		return 0.0
	var side := float(rig.get("side", 1.0))
	var turn := -_steer * MAX_STEER
	var inner := (turn < 0.0 and side > 0.0) or (turn > 0.0 and side < 0.0)
	var radius := WHEELBASE / tan(absf(turn))
	var offset := TRACK_WIDTH * 0.5
	var path := maxf(radius - offset if inner else radius + offset, 1.4)
	var angle := atan(WHEELBASE / path)
	return -angle if turn < 0.0 else angle


func _physics_process(delta: float) -> void:
	if stopped:
		velocity = Vector3.ZERO
		return
	if hold:
		# A question is being read: stop dead and stay stopped, whatever the pedal does.
		current_speed = move_toward(current_speed, 0.0, 160.0 * delta)
		velocity = Vector3(0.0, 0.0, -current_speed)
		move_and_slide()
		global_position.y = 0.0
		return

	var wanted := target_speed * speed_scale
	var accel := acceleration
	if boost and not boost_locked and speed_scale > 0.0:
		wanted = minf(target_speed * BOOST_MULT, BOOST_TOP_SPEED)
		accel = acceleration * BOOST_ACCEL
	current_speed = move_toward(current_speed, wanted, accel * delta)
	if not _steering:
		_desired_x = lane_center_x(lane)
	var dx := _desired_x - global_position.x
	var lateral := clampf(dx * 7.0, -MAX_LATERAL, MAX_LATERAL)
	_steer = lerpf(_steer, lateral / MAX_LATERAL, 1.0 - exp(-delta * 10.0))

	velocity.x = lateral
	velocity.y = 0.0
	velocity.z = -current_speed
	move_and_slide()

	global_position.x = clampf(global_position.x, -ROAD_HALF - 0.1, ROAD_HALF + 0.1)
	global_position.y = 0.0

	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider == null or not collider.has_method("on_car_hit"):
			continue
		var handled = collider.call("on_car_hit", self)
		if collider.get("gate") != null:
			hit_gate.emit(collider.get("gate"))
		elif handled == true:
			hit_traffic.emit(collider)

	# Wheels roll at the speed the car really travels, never at the wanted speed,
	# so a held or braked car cannot spin its tyres in place.
	var travel := current_speed * delta
	_wheel_angle = fmod(_wheel_angle + travel / maxf(WHEEL_RADIUS, 0.16), TAU)
	for w in wheels:
		var rig: Dictionary = w
		var spin := rig.get("spin") as Node3D
		if spin == null:
			continue
		var radius := maxf(float(rig.get("radius", WHEEL_RADIUS)), 0.16)
		var angle := float(rig.get("angle", 0.0)) - travel / radius
		rig["angle"] = angle
		spin.quaternion = Quaternion(rig.get("axle", Vector3.RIGHT) as Vector3, angle)
		var steer_pivot := rig.get("steer") as Node3D
		if steer_pivot != null and bool(rig.get("front", false)):
			var wanted_yaw := _ackermann(rig)
			steer_pivot.rotation.y = lerpf(steer_pivot.rotation.y, wanted_yaw, 1.0 - exp(-delta * 11.0))

	if _body_pivot != null:
		var tilt := -_steer * 0.10
		_body_pivot.rotation.z = lerpf(_body_pivot.rotation.z, tilt, 1.0 - exp(-delta * 8.0))
		var bob := sin(_wheel_angle * 0.5) * 0.006 * clampf(current_speed / 10.0, 0.0, 1.6)
		_body_pivot.position.y = bob
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, clampf((target_speed - current_speed) * 0.006, -0.05, 0.05), 1.0 - exp(-delta * 5.0))

	if _dust != null:
		_dust.emitting = current_speed > 4.0
		_dust.initial_velocity_max = 2.0 + current_speed * (0.45 if boost else 0.25)
		_dust.amount = 30 if boost else 18
