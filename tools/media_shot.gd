extends SceneTree
## Captures the pack's first-person media in a daylight copy of the Zombie Zone "Chapel Yard" map.
##   sudo -u gamedev heavy -- tools/media_shot.sh [--ids=a,b]
## Writes screenshots/media/<id>/<clip>/NNNN.png at 15 fps for tools/gen_media.py. The scenery is read from
## media_scenery/ (tools/media_shot.sh copies it from the game and map checkouts).

const QA: Script = preload("res://tools/visual_qa.gd")

const SCENERY := "res://media_scenery"
const FPS := 15
## Per weapon: [camera fov, view model offset in camera space]. Framing only; the pack's own poses are unchanged.
const FRAMING := {
	"battle_axe": [82.0, Vector3(-0.14, -0.14, -0.3)],
	"double_axe": [82.0, Vector3(-0.14, -0.14, -0.3)],
	"war_axe": [78.0, Vector3(-0.11, -0.09, -0.2)],
	"longsword": [76.0, Vector3(-0.08, 0.0, -0.14)],
	"spear": [64.0, Vector3(-0.1, -0.05, -0.16)],
	"mace": [68.0, Vector3(-0.08, 0.01, -0.12)],
	"dagger": [58.0, Vector3(-0.07, 0.03, -0.1)],
	"bow": [80.0, Vector3(-0.08, -0.09, -0.18)],
	"crossbow": [70.0, Vector3(-0.08, 0.02, -0.12)],
	"round_shield": [78.0, Vector3(-0.04, 0.01, -0.14)],
}
const DEFAULT_FRAMING := [80.0, Vector3(-0.08, -0.05, -0.14)]
## Extra kit props in view, so the frames are not a bare lawn: [prop id, position, yaw].
const DRESSING := [
	["graveyard_crypt-small", [-2.0, 0.0, -25.0], 0.0],
	["graveyard_pine", [-10.0, 0.0, -24.0], 20.0],
	["graveyard_pine-crooked", [-13.0, 0.0, -19.0], 0.0],
	["graveyard_pine", [9.0, 0.0, -26.0], 70.0],
	["graveyard_pine-fall", [13.0, 0.0, -21.0], 0.0],
	["graveyard_lightpost-single", [-5.5, 0.0, -18.0], 0.0],
	["graveyard_lightpost-single", [6.0, 0.0, -19.5], 180.0],
	["graveyard_iron-fence", [-8.0, 0.0, -20.0], 0.0],
	["graveyard_iron-fence", [-5.8, 0.0, -20.0], 0.0],
	["graveyard_iron-fence-damaged", [4.6, 0.0, -20.0], 0.0],
	["graveyard_pumpkin-carved", [3.4, 0.0, -15.6], 200.0],
	["graveyard_rocks", [-4.6, 0.0, -15.2], 0.0],
]
const EYE := Vector3(1.6, 1.62, -11.5)

var _camera: Camera3D
var _materials := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var ids: PackedStringArray = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = a.trim_prefix("--ids=").split(",")
	if ids.is_empty():
		ids = DirAccess.get_directories_at("res://docs/media")
	_build_scene()
	for i in 20:
		await process_frame
	var failed := 0
	for id: String in ids:
		failed += 0 if await _shoot(StringName(id), "res://screenshots/media") else 1
	print("media_shot: %d weapons, %d failed" % [ids.size(), failed])
	quit(1 if failed else 0)


func _clips(id: StringName) -> Array:
	match String(id):
		"bow":
			return ["idle", "draw_loose", "inspect", "holster"]
		"crossbow":
			return ["idle", "fire_reload", "inspect", "holster"]
	return ["idle", "swing", "block", "inspect", "holster"]


func _shoot(id: StringName, out: String) -> bool:
	var view_model: Script = load("res://addons/zz_medieval_weapons/view/zz_medieval_view_model.gd")
	var framing: Array = FRAMING.get(id, DEFAULT_FRAMING)
	_camera.fov = framing[0]
	for clip: String in _clips(id):
		var before := root.get_children()
		var rig := Node3D.new()
		rig.position = framing[1]
		_camera.add_child(rig)
		var held: Node3D = view_model.new()
		held.set("play_builtin_sounds", false)
		held.set("provide_reflections", false)
		held.set("by_hand", true)
		held.set("flight_parent", root)
		rig.add_child(held)
		held.call("bind", id)
		# Let the draw-in finish before the clip starts.
		for i in 60:
			held.call("step", 1.0 / 60.0)
		var ops: Array = QA.STEP_OPS[clip]
		var next := 0
		var dir := "%s/%s/%s" % [out, id, clip]
		DirAccess.make_dir_recursive_absolute(dir)
		for frame in int(round(float(QA.SECONDS[clip]) * FPS)):
			for sub in 60 / FPS:
				var t := float(frame * (60 / FPS) + sub) / 60.0
				while next < ops.size() and float(ops[next][0]) <= t:
					_apply(held, ops[next][1], ops[next][2] if ops[next].size() > 2 else null)
					next += 1
				held.call("step", 1.0 / 60.0)
				for child: Node in root.get_children():
					if not before.has(child) and child.has_method("step"):
						child.call("step", 1.0 / 60.0)
			await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			if shot == null or shot.save_png("%s/%04d.png" % [dir, frame]) != OK:
				push_error("media_shot: no frame for %s %s" % [id, clip])
				return false
		for child: Node in root.get_children():
			if not before.has(child):
				child.queue_free()
		rig.queue_free()
		await process_frame
	print("media_shot: %s ok" % id)
	return true


func _apply(held: Node3D, op: String, arg: Variant) -> void:
	var anim: Object = held.get("anim")
	match op:
		"use":
			anim.call("start_use")
		"block":
			anim.call("set_blocking", bool(arg))
		"hit":
			anim.call("hit", &"wood")
		"inspect":
			anim.call("inspect")
		"holster":
			anim.call("holster", bool(arg))
		"draw":
			anim.call("hold_draw", bool(arg))
		"reload":
			anim.call("set_reloading", bool(arg))


func _build_scene() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var environment := Environment.new()
	var sky := Sky.new()
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = _texture(SCENERY + "/sky/cloudy.jpg")
	sky.sky_material = panorama
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.9
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.ssao_enabled = true
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.62, 0.68, 0.74)
	environment.fog_density = 0.006
	environment.fog_sky_affect = 0.0
	var holder := WorldEnvironment.new()
	holder.environment = environment
	world.add_child(holder)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -32.0, 0.0)
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	world.add_child(sun)
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SCENERY + "/zz_chapel.json"))
	for box: Dictionary in map["boxes"]:
		# The chapel's roof and furnishings around the origin would hang in front of the camera without its walls.
		if absf(box["at"][0]) <= 7.0 and absf(box["at"][2]) <= 9.0 and box["size"][0] < 20.0:
			continue
		var mesh := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(box["size"][0], box["size"][1], box["size"][2])
		mesh.mesh = shape
		mesh.position = Vector3(box["at"][0], box["at"][1], box["at"][2])
		var tint: Array = box.get("tint", [1.0, 1.0, 1.0])
		mesh.material_override = _material(String(box["mat"]), Color(tint[0], tint[1], tint[2]))
		world.add_child(mesh)
	var props: Array = map["props"].duplicate()
	for extra: Array in DRESSING:
		props.append({"id": extra[0], "at": extra[1], "yaw": extra[2]})
	for prop: Dictionary in props:
		var parts := String(prop["id"]).split("_", true, 1)
		var path := "%s/props/%s/%s.glb" % [SCENERY, parts[0], parts[1]]
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		if not FileAccess.file_exists(path) or document.append_from_file(ProjectSettings.globalize_path(path), state) != OK:
			continue
		var node := document.generate_scene(state) as Node3D
		node.position = Vector3(prop["at"][0], prop["at"][1], prop["at"][2])
		node.rotation_degrees.y = float(prop.get("yaw", 0.0))
		# The kit is modelled at toy size; this gives gravestones and trees their height beside a person.
		node.scale = Vector3.ONE * 2.2
		world.add_child(node)
	_camera = Camera3D.new()
	_camera.position = EYE
	_camera.rotation_degrees = Vector3(-3.0, 8.0, 0.0)
	world.add_child(_camera)
	_camera.make_current()


func _material(mat: String, tint: Color) -> StandardMaterial3D:
	var key := "%s %s" % [mat, tint]
	if _materials.has(key):
		return _materials[key]
	var folder := {"stone": "stone_block", "wood": "wood_planks"}.get(mat, mat) as String
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.albedo_texture = _texture("%s/surfaces/%s/albedo.jpg" % [SCENERY, folder])
	var normal := _texture("%s/surfaces/%s/normal.jpg" % [SCENERY, folder])
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
	material.roughness = 0.95
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.4
	_materials[key] = material
	return material


func _texture(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
