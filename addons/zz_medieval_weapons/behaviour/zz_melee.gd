extends GSWeaponMelee

## The stock sweep, plus the stamina a swing costs. The stamina is an [i]event[/i] on the
## outcome, not state here: a behaviour applies nothing, and the game that owns a stamina
## pool reads the event (type "stamina", "cost").

func _use(ctx: GSWeaponContext) -> GSWeaponOutcome:
	return GSSimWeaponUse.medieval_use(self, ctx, &"melee")


