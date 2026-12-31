class_name ZzMedievalImpacts
extends RefCounted

## What a hit leaves: a short burst of chips or sparks at the point, coloured by what was
## hit. Nodes only on a client; a server never calls it. No decals or recordings ship with the
## pack: the burst is built in code and the sound is a [signal ZzWeaponAnim.cue] name.

const COLOURS := {
	&"flesh": Color(0.62, 0.05, 0.05),
	&"wood": Color(0.55, 0.38, 0.2),
	&"stone": Color(0.7, 0.7, 0.68),
	&"steel": Color(1.0, 0.85, 0.5),
	&"iron": Color(1.0, 0.8, 0.45),
	&"dirt": Color(0.4, 0.3, 0.2),
}
## Sparks fly off hard surfaces and fall quickly off soft ones.
const HARD := [&"stone", &"steel", &"iron"]


static func colour(surface: StringName) -> Color:
	return COLOURS.get(surface, COLOURS[&"dirt"])


## Spawns a one-shot burst under [param parent] at [param point], thrown along [param normal].
## Frees itself. Returns the node.
static func burst(parent: Node, point: Vector3, normal: Vector3, surface: StringName = &"dirt") -> CPUParticles3D:
	return ClassDB.class_call_static(&"GSSimMedievalHeld", &"impact_burst", parent, point, normal, surface) as CPUParticles3D


