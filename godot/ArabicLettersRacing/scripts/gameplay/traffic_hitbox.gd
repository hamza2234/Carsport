class_name TrafficHitbox
extends StaticBody3D
## Collision proxy for an ambient car. CarController calls `on_car_hit` when it
## touches this body, the same contract the gate walls use.

var traffic: Node = null
var crashed := false


func on_car_hit(_car: Node) -> bool:
	if crashed:
		return false
	crashed = true
	# Let the player drive on after the crash instead of pinning them to the
	# wreck; the car stays visible but stops blocking.
	set_deferred("collision_layer", 0)
	if traffic != null and traffic.has_method("on_player_hit"):
		traffic.call("on_player_hit", self)
	return true
