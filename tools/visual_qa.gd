extends GSGameVisualQaCapture

## The pack's visual QA capture for gs-game's judge pipeline (gs-game docs/visual-qa.md, visual-judge-brief.md).
## One item per weapon, each with the clips that weapon has: a person holds it (world model, seen from the
## behind-right and opponent cameras) while the first-person camera shows the same weapon in the hands (view model).
## Both models are driven by the same scripted anim ops at the capture rate, so reruns draw the same frames.
##
##   bash tools/visual_qa_shot.sh --only bow,longsword --clips draw_loose,swing
## Renders (xvfb on a GPU box), never in the headless suites. Judge it with tools/visual_judge.sh.

const STEP_OPS := {
	## clip -> [[time, op, arg], ...]; seconds per clip below.
	"idle": [],
	"swing": [[0.2, "use"], [1.1, "use"], [2.0, "use"]],
	"block": [[0.2, "block", true], [1.0, "hit"], [1.8, "block", false]],
	"inspect": [[0.2, "inspect"]],
	"holster": [[0.3, "holster", true], [1.3, "holster", false]],
	"draw_loose": [[0.2, "draw", true], [1.7, "draw", false], [2.0, "wait"]],
	"fire_reload": [[0.2, "use"], [0.9, "reload", true], [3.4, "reload", false]],
}
const SECONDS := {"idle": 2.0, "swing": 3.0, "block": 2.4, "inspect": 3.0, "holster": 2.2, "draw_loose": 3.0, "fire_reload": 4.2}
const EYE := 1.6

var _view: ZzMedievalViewModel = null
var _world: ZzMedievalWorldModel = null
var _body: Node3D = null
var _item := ""
var _ops: Array = []
var _next := 0
var _step := 1.0 / 60.0


func _items() -> PackedStringArray:
	var out := PackedStringArray()
	for id in ZzMedievalConfig.IDS:
		out.append(String(id))
	return out


func _clips(item: String) -> PackedStringArray:
	match item:
		"bow":
			return PackedStringArray(["idle", "draw_loose", "inspect", "holster"])
		"crossbow":
			return PackedStringArray(["idle", "fire_reload", "inspect", "holster"])
		"round_shield":
			return PackedStringArray(["idle", "swing", "block", "inspect", "holster"])
	return PackedStringArray(["idle", "swing", "block", "inspect", "holster"])


func _seconds(_item_id: String, clip: String) -> float:
	return SECONDS[clip]


func _build() -> void:
	super._build()
	# A straw target 6 m ahead of the person, for arrows and bolts to land in.
	var target := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.2, 1.6, 0.3)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.6, 0.3)
	box.material = mat
	target.mesh = box
	target.position = Vector3(0.0, 0.8, -7.0)
	root.add_child(target)
	first_person.fov = 72.0


func _stage(item: String, clip: String) -> GSResult:
	if not STEP_OPS.has(clip):
		return GSResult.fail(GSError.CODE_INVALID, "no %s clip" % clip)
	if _body == null:
		_make_person()
	for held: ZzMedievalHeld in [_view, _world]:
		for n in root.get_children():
			if n is ZzProjectileFlight:
				n.free()
		held.bind(StringName(item))
		held.step(0.0)
	_item = item
	_ops = STEP_OPS[clip]
	_next = 0
	return GSResult.success(clip)


## A person: legs and torso as one capsule, a head, and the chest node a world model's shoulders hang from.
func _make_person() -> void:
	_body = Node3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.2
	cap.height = 1.5
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.25, 0.3, 0.45)
	cap.material = bmat
	var torso := MeshInstance3D.new()
	torso.mesh = cap
	torso.position = Vector3(0.0, 0.85, 0.0)
	_body.add_child(torso)
	var sphere := SphereMesh.new()
	sphere.radius = 0.12
	sphere.height = 0.24
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = ZzMedievalHeld.SKIN
	sphere.material = hmat
	var head := MeshInstance3D.new()
	head.mesh = sphere
	head.position = Vector3(0.0, 1.72, 0.0)
	_body.add_child(head)
	var chest := Node3D.new()
	chest.position = Vector3(0.0, 1.45, 0.0)
	_body.add_child(chest)
	_world = ZzMedievalWorldModel.new()
	_world.play_builtin_sounds = false
	_world.flight_parent = root
	chest.add_child(_world)
	root.add_child(_body)
	_view = ZzMedievalViewModel.new()
	_view.play_builtin_sounds = false
	_view.flight_parent = root
	first_person.add_child(_view)
	for held: ZzMedievalHeld in [_view, _world]:
		held.set_process(false)


func _subject(_item_id: String) -> Node3D:
	return _body


func _drive(_item_id: String, _clip: String, t: float, _frame: int) -> void:
	while _next < _ops.size() and float(_ops[_next][0]) <= t:
		var op: Array = _ops[_next]
		for held: ZzMedievalHeld in [_view, _world]:
			_apply(held.anim, op)
		_next += 1
	for held: ZzMedievalHeld in [_view, _world]:
		held.step(_step)
	for n in root.get_children():
		if n is ZzProjectileFlight:
			(n as ZzProjectileFlight).step(_step)


func _apply(a: ZzWeaponAnim, op: Array) -> void:
	match String(op[1]):
		"use": a.start_use()
		"block": a.set_blocking(bool(op[2]))
		"hit": a.hit(&"wood")
		"inspect": a.inspect()
		"holster": a.holster(bool(op[2]))
		"draw": a.hold_draw(bool(op[2]))
		"reload": a.set_reloading(bool(op[2]))


func _before_draw(_item_id: String, _clip: String, _frame: int) -> void:
	# The person's body (and the world model) are not in the first-person camera; the arms of the view model are
	# not in the outside cameras.
	GSGameVisualQaViews.tag_layers(_body, 1 << 18)
	GSGameVisualQaViews.tag_layers(_view, 1 << 17)
	first_person.cull_mask &= ~(1 << 18)


func _place_first_person(item: String) -> void:
	var subject := _subject(item)
	first_person.global_position = subject.global_position + Vector3(0.0, EYE, 0.0)
	first_person.global_rotation = Vector3(0.0, subject.global_rotation.y, 0.0)
