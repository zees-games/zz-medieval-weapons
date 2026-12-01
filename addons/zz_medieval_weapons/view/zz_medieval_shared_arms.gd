class_name ZzMedievalSharedArms
extends RefCounted

## The first-person arms from gs-player-char ([code]GSPlayerViewArms[/code]: textured, real hands, solved onto a grip) when that addon is linked,
## found by global-class lookup so the pack names no class it cannot load. [member available] false means the caller keeps the pack's own
## procedural arms. The arms hang under [param host]; the weapon is [param held]'s grip node.

## Hand pose kind per weapon id ([code]GSViewHandPoses[/code]).
const KINDS := {
	&"longsword": &"haft", &"dagger": &"knife", &"mace": &"sword", &"spear": &"haft", &"round_shield": &"shield",
	&"battle_axe": &"haft", &"war_axe": &"sword", &"double_axe": &"haft", &"bow": &"bow", &"crossbow": &"crossbow",
}
## Weapons held in the main hand alone, whatever their row says.
const ONE_HAND: Array[StringName] = [&"dagger", &"mace", &"war_axe", &"round_shield"]

var arms: Node3D = null
var _grip_script: Script = null
var _grip: RefCounted = null


static func available() -> bool:
	return _global_script(&"GSPlayerViewArms") != null and _global_script(&"GSViewGrip") != null


static func _global_script(cls: StringName) -> Script:
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if StringName(entry.get("class", "")) == cls:
			return load(str(entry["path"])) as Script
	return null


## Builds the arms under [param host] (a node at the eye, in the aim frame).
func attach(host: Node3D) -> bool:
	var s := _global_script(&"GSPlayerViewArms")
	_grip_script = _global_script(&"GSViewGrip")
	var look_script := _global_script(&"GSHumanoidLook")
	if s == null or _grip_script == null or look_script == null:
		return false
	arms = s.new() as Node3D
	arms.name = "SharedArms"
	host.add_child(arms)
	arms.call("build", look_script.call("stock", 0), 1.8)
	arms.call("set_downed", false)
	return true


## Points the hands at [param grip] for weapon [param id]; [param offhand] is the second hand in the grip node's space (INF for none).
func hold(id: StringName, grip: Node3D, offhand: Variant) -> void:
	if arms == null:
		return
	var two := offhand is Vector3 and id not in ONE_HAND and (offhand as Vector3).is_finite()
	if two:
		_grip = _grip_script.call("two_hand", grip, Vector3.ZERO, offhand)
	else:
		_grip = _grip_script.call("one_hand", grip, Vector3.ZERO)
	_grip.set("kind", KINDS.get(id, &"sword"))
	_grip.set("forward", Vector3.UP)
	_grip.set("up", Vector3.BACK)
	arms.call("set_held", _grip)


func tick(delta: float) -> void:
	if arms != null:
		arms.call("tick", 0.0, delta)


func set_visible(on: bool) -> void:
	if arms != null:
		arms.visible = on
