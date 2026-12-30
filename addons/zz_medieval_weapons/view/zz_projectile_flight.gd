class_name ZzProjectileFlight
extends Node3D

## The picture of an arrow or bolt in flight, on the same arc as the simulation's projectile. [b]It is not
## the projectile[/b]: damage and the true flight are [GSWeaponProjectile]'s; this is what a client draws for
## one it did not spawn. A game drawing the real projectile turns [code]spawn_flight[/code] off.

signal landed(point: Vector3, normal: Vector3, collider: Object)


var velocity: Vector3 = Vector3.ZERO
var gravity_scale: float = 1.0
var life: float = 4.0
var stuck_for: float = 3.0
var stuck: bool = false
## Collision mask for the flight's ray; 0 flies through everything.
var mask: int = 1
var surface: StringName = &"wood"

var _age: float = 0.0


## Builds a flight of [param projectile_id] ("arrow" or "bolt") at [param xf], flying at
## [param speed] along its -Z.
static func launch(parent: Node, projectile_id: StringName, xf: Transform3D, speed: float, gravity: float) -> ZzProjectileFlight:
	var f := ZzProjectileFlight.new()
	f.name = "Flight"
	f.add_child(ZzMedievalModels.projectile(projectile_id))
	parent.add_child(f)
	f.global_transform = xf
	f.velocity = -xf.basis.z.normalized() * speed
	f.gravity_scale = gravity
	return f


## gs-sim's flight: gravity, the ray ahead and the turn into the path; [method _land] is its hit.
var _x_flight: Object = GSNativeHooks.make(&"GSSimMedievalFlight", "a loosed arrow hangs in the air")


func _ready() -> void:
	if ClassDB.class_exists(&"GSSimMedievalFrame"):
		add_child(ClassDB.class_call_static(&"GSSimMedievalFrame", &"of_flight"))


## Flies on by [param dt] seconds. gs-sim does it every drawn frame (`GSSimMedievalFrame`, API 387).
func step(dt: float) -> void:
	if _x_flight != null:
		_x_flight.step(self, dt)  # perf-lint: allow dynamic_call optional native class, one call per frame


func _land(point: Vector3, normal: Vector3, collider: Object) -> void:
	stuck = true
	_age = 0.0
	global_position = point
	ZzMedievalImpacts.burst(get_parent(), point, normal, surface)
	landed.emit(point, normal, collider)
