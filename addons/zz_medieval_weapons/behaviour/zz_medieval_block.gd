class_name ZzMedievalBlock
extends RefCounted

## What a raised shield does to a hit. Pure: the game's damage path asks, applies the answer,
## and charges the stamina itself.

## Damage left after the shield. [param def] is the shield's [GSWeaponDef]; [param facing] the
## way the carrier looks and [param hit_from] the direction the blow arrives FROM (attacker
## minus carrier), both horizontal enough that only yaw matters.
static func reduced(def: GSWeaponDef, damage: float, facing: Vector3, hit_from: Vector3, blocking: bool) -> float:
	return GSSimWeaponUse.shield_reduced(def, damage, facing, hit_from, blocking)


## Whether [param hit_from] is inside the shield's arc in front of [param facing].
static func covers(def: GSWeaponDef, facing: Vector3, hit_from: Vector3) -> bool:
	return GSSimWeaponUse.shield_covers(def, facing, hit_from)


## Stamina the block costs for [param stopped] points of damage.
static func stamina_cost(def: GSWeaponDef, stopped: float) -> float:
	return GSSimWeaponUse.shield_cost(def, stopped)


