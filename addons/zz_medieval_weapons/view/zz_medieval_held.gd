class_name ZzMedievalHeld
extends Node3D

## A weapon in somebody's hands (model, arms, string, nocked arrow) driven by one [ZzWeaponAnim]; the first and
## third person views are this with different shoulders. The node's frame is the aim frame (-z forward).
## Art comes from [ZzMedievalModels] and [ZzMedievalArtTable]; nothing here names a weapon.

## The visual arrow left the string. [param xf] is its world transform, -Z the way it flies.
signal projectile_loosed(xf: Transform3D, charge: float)

const ARM_RADIUS := 0.045
const SLEEVE := Color(0.34, 0.22, 0.14)
const SKIN := Color(0.86, 0.66, 0.52)
const GLOVE := Color(0.22, 0.14, 0.09)
## Grip centre to wrist, along the forearm.
const WRIST := 0.075

## Shoulders in the aim frame, [code]x[/code] mirrored for a left hand. Arm bone length.
var shoulder: Vector3 = Vector3(0.22, -0.28, 0.14)
var bone: float = 0.40
var show_arms: bool = true
## The node hangs from a carrier's hand bone (a figure's hand mount): the weapon sits in that hand as held, the carrier's own
## clips move it, and no arms are drawn. The string, nocked arrow and limb flex still follow the anim.
var hand_mounted: bool = false
## Draw the first-person arms from gs-player-char (textured, real hands) instead of the pack's procedural ones, when that addon is linked.
## Only for a view model: the host's [method Node.add_child] puts them at this node.
var shared_arms: bool = false
var _shared: ZzMedievalSharedArms = null
var _shared_for: StringName = &""
var _dt: float = 0.0
## Draw a flying copy of a loosed arrow (see [ZzProjectileFlight]).
var spawn_flight: bool = true
var flight_parent: Node = null

## Play gs-audio's stock sound for each cue (silent when it is not linked); false when the game plays cues itself.
var play_builtin_sounds: bool = true

## gs-sim's frame of the held weapon: animation, grip, string, limbs, missile and arms.
var _x_held: Object = GSNativeHooks.make(&"GSSimMedievalHeld", "held weapons are not placed")
## gs-sim's node that steps this one every drawn frame (`GSSimMedievalFrame`, API 387).
var _frames: Node = null
## Whether the host calls [method step] itself; the drawn frames then leave this alone.
var by_hand: bool = false:
	set(value):
		by_hand = value
		if _frames != null:
			_frames.set_process(not value)
var anim := ZzWeaponAnim.new()
var weapon_id: StringName = &""

var _grip: Node3D
var _voice: AudioStreamPlayer3D
var _model: Node3D
var _row: Dictionary = {}
var _cfg: Dictionary = {}
var _string_a: MeshInstance3D
var _string_b: MeshInstance3D
var _missile: Node3D
var _skel: Skeleton3D
var _arms: Array = []     # [{upper, fore, hand}] main then off
var _arm_mat: StandardMaterial3D
var _skin_mat: StandardMaterial3D


func _ready() -> void:
	if _grip == null:
		_make_parts()
	if _frames == null and ClassDB.class_exists(&"GSSimMedievalFrame"):
		_frames = ClassDB.class_call_static(&"GSSimMedievalFrame", &"of_held")
		add_child(_frames)
		_frames.set_process(not by_hand)


func _make_parts() -> void:
	_grip = Node3D.new()
	_grip.name = "Grip"
	add_child(_grip)
	_arm_mat = StandardMaterial3D.new()
	_arm_mat.albedo_color = SLEEVE
	_arm_mat.roughness = 0.9
	_skin_mat = StandardMaterial3D.new()
	_skin_mat.albedo_color = GLOVE
	_skin_mat.roughness = 0.62
	for i in 2:
		# Arm 0 is the main hand; its handedness is set per weapon in [method _place_arms].
		var a := {"upper": _limb(0.036, 0.031, _arm_mat), "fore": _limb(0.031, 0.026, _arm_mat), "elbow": _ball(0.031, _arm_mat),
			"cuff": _limb(0.030, 0.034, _skin_mat), "hand": _hand(), "left": false}
		_arms.append(a)


## A tapered unit-height cylinder: [param r0] at the start of a span, [param r1] at its end.
func _limb(r0: float, r1: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = r1
	m.bottom_radius = r0
	m.height = 1.0
	m.radial_segments = 16
	m.rings = 1
	m.cap_top = false
	m.cap_bottom = false
	mi.mesh = m
	mi.material_override = mat
	add_child(mi)
	return mi


func _ball(r: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	mi.mesh = m
	mi.material_override = mat
	add_child(mi)
	return mi


func _hand() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = glove_mesh(false)
	mi.material_override = _skin_mat
	add_child(mi)
	return mi


## A gloved fist closed round a grip along local +Y (see [ZzGloveMesh]).
static func glove_mesh(left: bool) -> Mesh:
	return ZzGloveMesh.fist(left)


## Puts [param id] in the hands, from the art table and [param cfg] (default the shipped
## tuning). Safe to call again to switch weapon.
func bind(id: StringName, cfg: Dictionary = {}) -> void:
	if _grip == null:
		_make_parts()
	if _model != null:
		_model.queue_free()
		_model = null
	_string_a = _drop(_string_a)
	_string_b = _drop(_string_b)
	_missile = _drop(_missile) as Node3D
	weapon_id = id
	_row = ZzMedievalArtTable.row(id)
	_cfg = cfg if not cfg.is_empty() else ZzMedievalConfig.load_all().get(String(id), {})
	anim.configure(id, cfg)
	_model = ZzMedievalModels.build(id)
	_grip.add_child(_model)
	_skel = null
	var sk := _model.find_children("*", "Skeleton3D", true, false)
	if not sk.is_empty():
		_skel = sk[0] as Skeleton3D
	if _row.has("string"):
		# The model's own string cannot move, so it is hidden and redrawn each frame.
		for n in ["string", "string2"]:
			var s := _model.find_child(n, true, false)
			if s != null:
				(s as Node3D).visible = false
		_string_a = _line()
		_string_b = _line()
	if _row.has("projectile"):
		_missile = ZzMedievalModels.projectile(StringName(_row["projectile"]))
		_grip.add_child(_missile)
	if not anim.loosed.is_connected(_on_loosed):
		anim.loosed.connect(_on_loosed)
	if not anim.cue.is_connected(_on_cue):
		anim.cue.connect(_on_cue)
	apply()


func _drop(n: Node) -> Node:
	if n != null:
		n.queue_free()
	return null


func _line() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = Vector3(0.0045, 0.0045, 1.0)
	mi.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = ZzMedievalModels.STRING
	mat.roughness = 0.75
	mi.material_override = mat
	_grip.add_child(mi)
	return mi


## Advances the animation and re-poses everything. gs-sim does it every drawn frame; with [member by_hand] on, the host
## calls this itself (the sheet tool steps at a fixed rate).
func step(dt: float) -> void:
	if _x_held != null:
		_x_held.step(self, dt)  # perf-lint: allow dynamic_call optional native class, one call per frame


## The grip in the aim frame, or in the hand of the figure carrying it. A subclass may add to it.
func grip_transform() -> Transform3D:
	return _x_held.grip_transform(self) if _x_held != null else Transform3D.IDENTITY  # perf-lint: allow dynamic_call optional native class, one call per frame


## The weapon's transform in the aim frame, what the Nightly viewer plays as the `weapon` track ([ZzMedievalAnimBake]).
func weapon_transform() -> Transform3D:
	return _grip.transform if _grip != null else Transform3D.IDENTITY


## The nocked arrow or bolt in the grip's frame (identity for a weapon that looses nothing).
func missile_transform() -> Transform3D:
	return _missile.transform if _missile != null else Transform3D.IDENTITY


func has_missile() -> bool:
	return _missile != null


func missile_visible() -> bool:
	return _missile != null and _missile.visible


## Lays every part out for the current animation state.
func apply() -> void:
	if _x_held != null:
		_x_held.apply(self)  # perf-lint: allow dynamic_call optional native class, one call per frame


## Has the shared arms hold this weapon by its grip node, so the weapon's pose is what moves them. Asked once per weapon;
## false when there are none to wear.
func _take_shared() -> bool:
	if _shared == null:
		_shared = ZzMedievalSharedArms.new()
		if not _shared.attach(self):
			shared_arms = false
			_shared = null
			return false
	_shared_for = weapon_id
	_shared.hold(weapon_id, _grip, _row.get("offhand", Vector3.INF))
	return true


func _on_cue(cue: StringName) -> void:
	if not play_builtin_sounds or not is_inside_tree():
		return
	var stream := ZzMedievalSound.stream_for(cue, weapon_id)
	if stream == null:
		return
	if _voice == null:
		_voice = AudioStreamPlayer3D.new()
		_voice.unit_size = 6.0
		_voice.max_distance = 60.0
		add_child(_voice)
	_voice.stream = stream
	_voice.pitch_scale = randf_range(0.95, 1.05)
	_voice.play()


func _on_loosed(charge: float) -> void:
	var xf := global_transform
	if _missile != null and is_inside_tree():
		xf = _missile.global_transform
		xf.basis = global_transform.basis   # flies where the carrier looks, from the string
	projectile_loosed.emit(xf, charge)
	if spawn_flight and is_inside_tree() and _row.has("projectile"):
		var speed_hi := float(_cfg.get("speed", 60.0))
		var speed_lo := float(_cfg.get("min_speed", 20.0))
		var parent := flight_parent if flight_parent != null else get_tree().current_scene
		if parent != null:
			var f := ZzProjectileFlight.launch(parent, StringName(_row["projectile"]), xf, lerpf(speed_lo, speed_hi, charge), float(_cfg.get("gravity_scale", 1.0)))
			f.mask = flight_mask


var flight_mask: int = 1


## The weapon met something: it recoils, the sound is asked for and a burst is thrown at
## [param point] (world space).
func impact(point: Vector3, normal: Vector3, surface: StringName = &"flesh") -> void:
	anim.hit(surface)
	ZzMedievalImpacts.burst(flight_parent if flight_parent != null else get_tree().current_scene, point, normal, surface)
