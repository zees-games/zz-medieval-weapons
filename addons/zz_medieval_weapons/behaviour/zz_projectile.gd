extends GSWeaponProjectile

## The stock projectile, named from the row ("arrow", "bolt") so a game picks the model, plus the stamina
## a draw costs. Speed, damage and drop scale with [member GSWeaponContext.charge].

func _use(ctx: GSWeaponContext) -> GSWeaponOutcome:  # hot-script: rules not on a traced tick path (events, setup or a script override). Per-tick work here: WRITE IT IN RUST.
	return GSSimWeaponUse.medieval_use(self, ctx, &"projectile")


