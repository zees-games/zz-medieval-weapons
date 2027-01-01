extends "res://addons/zz_medieval_weapons/behaviour/zz_melee.gd"

## A shield's bash: a short, wide, weak sweep with a knockback event. The block is not a use
## (a use is an edge; blocking is a held stance) so it is [ZzMedievalBlock], a pure function
## the game's damage path calls with its own "is blocking" input.

func _use(ctx: GSWeaponContext) -> GSWeaponOutcome:  # hot-script: rules not on a traced tick path (events, setup or a script override). Per-tick work here: WRITE IT IN RUST.
	return GSSimWeaponUse.medieval_use(self, ctx, &"shield")


