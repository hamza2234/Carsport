class_name CameraRig
extends Camera3D
## Chase camera with smoothing, speed FOV kick, lane roll and crash shake.

var target: Node3D
var chase_offset := Vector3(0, 5.4, 11.7)
var look_offset := Vector3(0, 1.45, -15.0)
var base_fov := 62.0
var shake := 0.0
var speed_ratio := 0.0
var attract := false
## Menu framing: a fixed studio angle around the showroom platform, no car chase.
var lobby := false
## 0 = chase, 1 = close, 2 = far; cycled by the HUD camera button.
var view_mode := 0
var _attract_angle := 0.0
var _lobby_angle := 0.0
var _current := Vector3.ZERO

const VIEWS := [
	{"offset": Vector3(0, 5.4, 11.7), "look": Vector3(0, 1.45, -15.0), "fov": 62.0},
	{"offset": Vector3(0, 3.5, 8.0), "look": Vector3(0, 1.25, -12.0), "fov": 68.0},
	{"offset": Vector3(0, 8.4, 16.5), "look": Vector3(0, 1.8, -18.0), "fov": 56.0},
]


func _ready() -> void:
	fov = base_fov
	near = 0.15
	far = 600.0
	current = true


func snap() -> void:
	if target == null:
		return
	_current = _desired_position()
	position = _current
	look_at(_look_target(), Vector3.UP)


func _desired_position() -> Vector3:
	var t := target.global_position
	return Vector3(t.x * 0.55, chase_offset.y, t.z + chase_offset.z)


func _look_target() -> Vector3:
	var t := target.global_position
	return Vector3(t.x * 0.75, look_offset.y, t.z + look_offset.z)


func snap_lobby() -> void:
	_lobby_angle = 0.55
	position = _lobby_position()
	look_at(Vector3(0, 1.0, 0), Vector3.UP)
	fov = 46.0


func cycle_view() -> void:
	view_mode = (view_mode + 1) % VIEWS.size()
	var view: Dictionary = VIEWS[view_mode]
	chase_offset = view["offset"]
	look_offset = view["look"]
	base_fov = view["fov"]


func _lobby_position() -> Vector3:
	var radius := 11.5
	return Vector3(sin(_lobby_angle) * radius, 3.6, cos(_lobby_angle) * radius)


func add_shake(amount: float) -> void:
	shake = maxf(shake, amount)


func _process(delta: float) -> void:
	if target == null:
		return
	if lobby:
		_lobby_angle += delta * 0.16
		position = position.lerp(_lobby_position(), 1.0 - exp(-delta * 3.0))
		look_at(Vector3(0, 1.0, 0), Vector3.UP)
		fov = lerpf(fov, 46.0, 1.0 - exp(-delta * 3.0))
		return
	if attract:
		_attract_angle += delta * 0.35
		var t := target.global_position
		var radius := 8.4
		var pos := Vector3(t.x + sin(_attract_angle) * radius, 2.1 + sin(_attract_angle * 0.7) * 0.35, t.z + cos(_attract_angle) * radius)
		position = position.lerp(pos, 1.0 - exp(-delta * 4.0))
		look_at(Vector3(t.x, 1.35, t.z), Vector3.UP)
		return

	var smooth := 1.0 - exp(-delta * 7.0)
	_current = position.lerp(_desired_position(), smooth)
	position = _current
	look_at(_look_target(), Vector3.UP)

	var car := target as CarController
	var boost_k := 0.0
	if car != null:
		speed_ratio = clampf(car.current_speed / 30.0, 0.0, 1.9)
		rotate_object_local(Vector3.FORWARD, -car._steer * 0.045)
		if car.boost and car.speed_scale > 0.0:
			boost_k = clampf(car.current_speed / 46.0, 0.0, 1.0)
	fov = lerpf(fov, base_fov + speed_ratio * 7.0 + boost_k * 13.0, 1.0 - exp(-delta * 5.0))

	if shake > 0.001:
		shake = maxf(0.0, shake - delta * 2.4)
		var jitter := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0.0) * shake * 0.35
		position += jitter
