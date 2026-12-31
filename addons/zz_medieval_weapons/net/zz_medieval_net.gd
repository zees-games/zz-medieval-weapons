class_name ZzMedievalNet
extends RefCounted

## What travels so a watcher sees a swing, guard and string draw; a game concatenates this with
## [GSWeaponNetSync]'s specs ([method all_specs]). A swing is a wrap-aware 4-bit counter ([method uses_between]);
## guard, draw and reload are levels eased toward. The draw is public; ammunition stays owner-only.

const SEQ_BITS := 4
const SEQ_WRAP := 1 << SEQ_BITS
const DRAW_BITS := 4
const DRAW_MAX := (1 << DRAW_BITS) - 1

## GameSpice Sim's sending and playing of these fields.
static var _net: Object = GSNativeHooks.make(&"GSSimWeaponPull", "a swing, guard or draw is not sent")


static func specs() -> Array[Dictionary]:
	return [
		{"property": &"net_use_seq", "type": "UINT", "bits": SEQ_BITS, "owner_only": false, "interpolated": false},
		{"property": &"net_use_style", "type": "UINT", "bits": ZzWeaponPose.STYLE_BITS, "owner_only": false, "interpolated": false},
		{"property": &"net_blocking", "type": "BOOL", "bits": 1, "owner_only": false, "interpolated": false},
		{"property": &"net_draw", "type": "UINT", "bits": DRAW_BITS, "owner_only": false, "interpolated": false},
		{"property": &"net_reloading", "type": "BOOL", "bits": 1, "owner_only": false, "interpolated": false},
	]


## gs-weapon's specs, then these. A game makes this one call.
static func all_specs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.append_array(GSWeaponNetSync.specs())
	out.append_array(specs())
	return out


static func estimated_bits() -> int:
	return GSWeaponNetSync.estimated_bits() + SEQ_BITS + ZzWeaponPose.STYLE_BITS + 1 + DRAW_BITS + 1


static func quantise_draw(fraction: float) -> int:
	return clampi(roundi(clampf(fraction, 0.0, 1.0) * DRAW_MAX), 0, DRAW_MAX)


static func dequantise_draw(bits: int) -> float:
	return float(clampi(bits, 0, DRAW_MAX)) / float(DRAW_MAX)


static func uses_between(previous: int, now: int) -> int:
	return _net.call(&"uses_between", previous, now) if _net != null else 0  # perf-lint: allow dynamic_call one native sum


## The sending side's bookkeeping: counts uses off an animation so the host does not need a
## counter of its own. Hook [member ZzWeaponAnim.used] and [member ZzWeaponAnim.loosed] to
## [method note_use] and every swing and loose is counted, with the style that played.
class Sender extends RefCounted:
	var _native: Object = GSNativeHooks.make(&"GSSimMedievalAnim", "medieval uses are not counted")
	var seq: int = 0
	var style: int = 0

	func attach(anim: ZzWeaponAnim) -> void:
		if _native == null:
			return
		anim.used.connect(Callable(_native, &"use_count").bind(self))
		# Capture the style, not the animation: a lambda holding [param anim] would make the
		# animation own a callable that owns the animation, and neither would ever be freed.
		var loose_style: int = ZzWeaponPose.Style.FIRE if anim.id == &"crossbow" else ZzWeaponPose.Style.LOOSE
		anim.loosed.connect(Callable(_native, &"loose_count").bind(loose_style, self))

	func note_use(s: int) -> void:
		seq = (seq + 1) % ZzMedievalNet.SEQ_WRAP
		style = s

	## Writes the fields onto the replicating object, once a tick on the authority.
	func pull(anim: ZzWeaponAnim, target: Object) -> void:
		if ZzMedievalNet._net != null:
			ZzMedievalNet._net.call(&"medieval", anim, target, seq, style, DRAW_MAX)  # perf-lint: allow dynamic_call one native call does the whole step


## Plays what a snapshot says on a watcher's [param anim]. [param previous_seq] is the last
## counter this watcher saw; returns the new one, so this keeps no state and one function
## serves every player. A burst of uses between snapshots plays once, with the last style.
static func apply(source: Object, anim: ZzWeaponAnim, previous_seq: int) -> int:
	if _net == null:
		return previous_seq
	return _net.call(&"medieval_watch", source, anim, previous_seq, DRAW_MAX, ZzWeaponPose.Style.LOOSE, ZzWeaponPose.Style.FIRE)  # perf-lint: allow dynamic_call one native call plays the whole snapshot


static func describe(source: Object) -> Dictionary:
	if source == null:
		return {}
	return {
		"use_seq": int(source.get(&"net_use_seq")),
		"style": String(ZzWeaponPose.style_name(int(source.get(&"net_use_style")))),
		"blocking": bool(source.get(&"net_blocking")),
		"draw": dequantise_draw(int(source.get(&"net_draw"))),
		"reloading": bool(source.get(&"net_reloading")),
	}
