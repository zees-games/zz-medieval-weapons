class_name ZzWeaponPose
extends RefCounted

## The hand's motion for each use, as pure functions of time: offsets from the rest pose in the aim frame
## (x right, y up, -z forward; metres, degrees). A pose never names a weapon; [member ZzMedievalArtTable]
## scales it. Phases are fractions of the swing because duration is the weapon's; the strike lands at [constant STRIKE_AT].

enum Style { NONE, SLASH_R, SLASH_L, OVERHEAD, THRUST, BASH, LOOSE, FIRE }

## Four bits would do; three carry every style and are what [ZzMedievalNet] sends.
const STYLE_BITS := 3

const STRIKE_AT := 0.45

## Keyframes: [t, pos, rot_degrees]. Linear in t, eased between keys.
const _SLASH_R := [
	[0.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
	[0.32, Vector3(0.20, 0.12, -0.04), Vector3(42, 0, -58)],
	[0.45, Vector3(-0.02, 0.02, -0.12), Vector3(5, 0, 0)],
	[0.55, Vector3(-0.32, -0.14, -0.30), Vector3(-45, 0, 62)],
	[0.70, Vector3(-0.36, -0.16, -0.30), Vector3(-50, 0, 68)],
	[1.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
]
const _OVERHEAD := [
	[0.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
	[0.34, Vector3(0.02, 0.30, -0.02), Vector3(92, 0, -4)],
	[0.45, Vector3(0.0, 0.20, -0.05), Vector3(30, 0, 0)],
	[0.55, Vector3(0, -0.24, -0.38), Vector3(-72, 0, 0)],
	[0.70, Vector3(0, -0.26, -0.38), Vector3(-76, 0, 0)],
	[1.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
]
const _THRUST := [
	[0.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
	[0.34, Vector3(0.04, -0.02, 0.10), Vector3(12, 0, -4)],
	[0.45, Vector3(0.02, 0.0, -0.20), Vector3(-6, 0, 0)],
	[0.55, Vector3(0, 0.03, -0.62), Vector3(-14, 0, 2)],
	[0.70, Vector3(0, 0.03, -0.64), Vector3(-14, 0, 2)],
	[1.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
]
## A shield bash: the whole shield shoved at the target.
const _BASH := [
	[0.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
	[0.32, Vector3(0.10, -0.04, 0.08), Vector3(8, 18, 0)],
	[0.45, Vector3(0.0, 0.0, -0.18), Vector3(-4, 4, 0)],
	[0.55, Vector3(-0.10, 0.08, -0.52), Vector3(-10, -16, 0)],
	[0.70, Vector3(-0.10, 0.08, -0.54), Vector3(-10, -16, 0)],
	[1.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
]
## Loosing a bow and firing a crossbow are a kick, not a swing: the carrier already holds the
## aim, so the hand only jumps back and settles.
const _KICK := [
	[0.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
	[0.12, Vector3(0.0, 0.006, 0.03), Vector3(2.5, 0, 0)],
	[0.35, Vector3(0.0, 0.0, 0.02), Vector3(1.5, 0, 0)],
	[1.00, Vector3(0, 0, 0), Vector3(0, 0, 0)],
]

## The guard: the weapon is brought across the body and held there. Per weapon it is
## overridden by the art table's [code]block[/code] entry (a shield covers the face; a sword
## parries).
const GUARD_POS := Vector3(-0.20, 0.22, -0.05)
const GUARD_ROT := Vector3(35, 0, 30)

## The hand's pose while drawing a bow: the weapon rises to the eye line and the arm extends.
const AIM_POS := Vector3(0.18, 0.22, -0.16)
const AIM_ROT := Vector3(0, 0, 0)


static func keys(style: int) -> Array:
	match style:
		Style.SLASH_R: return _SLASH_R
		Style.SLASH_L: return _SLASH_R
		Style.OVERHEAD: return _OVERHEAD
		Style.THRUST: return _THRUST
		Style.BASH: return _BASH
		Style.LOOSE, Style.FIRE: return _KICK
	return []


## Where the blade is, as a signed number: 0 before the wind-up, 1 at the strike. For
## deciding when a swing "connects" without caring which style it was.
static func strike_progress(t: float) -> float:
	return clampf(t / STRIKE_AT, 0.0, 1.0)


static func style_name(style: int) -> StringName:
	match style:
		Style.SLASH_R: return &"slash_r"
		Style.SLASH_L: return &"slash_l"
		Style.OVERHEAD: return &"overhead"
		Style.THRUST: return &"thrust"
		Style.BASH: return &"bash"
		Style.LOOSE: return &"loose"
		Style.FIRE: return &"fire"
	return &"none"
