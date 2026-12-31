class_name ZzGloveMesh
extends RefCounted

## The gloved fist the held arms wear, built once per hand from low-poly capsules and cached.

## A gloved fist closed round a grip along local +Y through the origin; the wrist is at +Z ([const ZzMedievalHeld.WRIST]),
## the back of a right hand faces +X (a left hand is its mirror, built rather than scaled so faces stay outward).
static func fist(left: bool) -> Mesh:
	return ClassDB.class_call_static(&"GSSimMedievalHeld", &"glove_fist", left) as Mesh
