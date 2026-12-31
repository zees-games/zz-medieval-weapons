class_name ZzMedievalWorldModel
extends ZzMedievalHeld

## Third person: what a watcher sees a carrier holding. Parent it to a node at the carrier's shoulders that
## turns with their aim; feed it with [method ZzMedievalNet.apply]. The resting hand is the table's
## [code]rest[/code] shifted down and in, so the weapon hangs by the hip.


func _init() -> void:
	name = "WorldModel"
	shoulder = Vector3(0.20, 0.0, 0.0)
	bone = 0.36
	# A hand at the hip, not in front of the eye.
	carry_shift = Vector3(-0.02, -0.26, 0.12)
	# The view model's eye anchor moved from the eye to these shoulders, so a raised bow's nock sits at the cheek beside the
	# head, not inside the chest.
	carry_shift_aimed = Vector3(0.05, 0.33, -0.03)
