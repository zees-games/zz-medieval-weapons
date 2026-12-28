class_name ZzWeaponAnim
extends RefCounted

## One weapon's animation state (swing, guard, string draw, crossbow cocked): pure state and time, no nodes,
## so one object drives a view model, a world model and a test. [b]It animates; it does not decide[/b]: the
## simulation owns hits. Sound is a signal, not a player: [signal cue] names what to hear for [ZzMedievalHeld].

signal cue(name: StringName)
## A swing began. [param style] is a [enum ZzWeaponPose.Style].
signal used(style: int)
## The swing reached [constant ZzWeaponPose.STRIKE_AT]: the blade is where the hit is.
signal struck(style: int)
## An arrow or bolt left the weapon. [param charge] is the draw (1 for a crossbow).
signal loosed(charge: float)

var id: StringName = &""
var style: int = ZzWeaponPose.Style.NONE
var style_t: float = 0.0     ## seconds into the current swing
var style_dur: float = 0.0
var blocking: bool = false
var block: float = 0.0       ## guard blend, 0..1
var draw: float = 0.0        ## bow draw / crossbow cock, 0..1
var drawing: bool = false    ## the owner is holding the draw button
var nocked: bool = true      ## a bow has an arrow on the string
var loaded: bool = true      ## a crossbow has a bolt in the groove
var reloading: bool = false
var swings: int = 0          ## uses so far; picks the next style in the cycle

var inspecting: bool = false ## the owner is looking the weapon over (a look pose, no net state)
var holstered: float = 0.0   ## 0 = in hand, 1 = stowed (eased toward [member _holster_to])
var inspect_s: float = 2.4
var holster_s: float = 0.45

var swing_s: float = 0.6
var draw_s: float = 0.9
var load_s: float = 1.5
var min_charge: float = 0.3
var heft: float = 1.0

var _row: Dictionary = {}
var _kernel: Object = null    ## gs-sim's pose maths for this weapon (see [method _make_kernel])
var _x_anim: Object = GSNativeHooks.make(&"GSSimMedievalAnim", "held weapons are not animated")
var _struck_sent: bool = false
var _nock_wait: float = 0.0
var _load_t: float = 0.0
var _kick: float = 0.0
var _draw_full_sent: bool = false
var _net_draw: float = -1.0   ## a watcher's target; negative = this copy is the owner's
var _inspect_t: float = 0.0
var _holster_to: float = 0.0
var _bolt_laid: bool = false
var _breath_t: float = 0.0     ## seconds of idle breathing; the held weapon rises and settles a little with it


func configure(weapon_id: StringName, cfg: Dictionary = {}) -> void:
	id = weapon_id
	_row = ZzMedievalArtTable.row(id)
	if cfg.is_empty():
		cfg = ZzMedievalConfig.load_all().get(String(id), {})
	var rate := float(ZzMedievalConfig.TICK_RATE)
	swing_s = float(cfg.get("swing_ticks", 40)) / rate
	draw_s = float(cfg.get("draw_ticks", 58)) / rate
	load_s = float(cfg.get("reload_ticks", 96)) / rate
	min_charge = float(cfg.get("min_charge", 0.3))
	heft = float(_row.get("heft", 1.0))
	_kernel = _make_kernel()
	reset()


func reset() -> void:
	style = ZzWeaponPose.Style.NONE
	style_t = 0.0
	blocking = false
	block = 0.0
	draw = 0.0
	drawing = false
	nocked = true
	reloading = false
	loaded = true
	swings = 0
	_nock_wait = 0.0
	_kick = 0.0
	_net_draw = -1.0
	inspecting = false
	_inspect_t = 0.0
	holstered = 0.0
	_holster_to = 0.0
	if ZzMedievalArtTable.has_string(id) and _row.get("projectile", "") == "bolt":
		draw = 1.0   # a crossbow starts cocked and loaded


func styles() -> Array:
	return _row.get("styles", [])


func is_swinging() -> bool:
	return style != ZzWeaponPose.Style.NONE


## Begins a swing. [param which] -1 takes the next style in the weapon's cycle, so repeated
## swings alternate the way a person's do. Returns the style played. A crossbow's FIRE and a
## bow's LOOSE go through [method loose], not here.
func start_use(which: int = -1, duration_s: float = 0.0) -> int:
	var list := styles()
	if which < 0:
		if list.is_empty():
			return ZzWeaponPose.Style.NONE
		which = int(list[swings % list.size()])
	if _holster_to > 0.0:
		return ZzWeaponPose.Style.NONE   # a stowed weapon is not swung
	inspecting = false
	swings += 1
	if which == ZzWeaponPose.Style.LOOSE or which == ZzWeaponPose.Style.FIRE:
		loose()
		return which
	style = which
	style_t = 0.0
	style_dur = duration_s if duration_s > 0.0 else swing_s
	_struck_sent = false
	used.emit(style)
	cue.emit(ZzMedievalArtTable.cue(id, &"bash" if style == ZzWeaponPose.Style.BASH else &"swing"))
	return style


## Starts the look-over: the weapon is raised and turned in the hand. Refused while swinging, guarding, drawing, reloading or stowed;
## returns whether it started. Any use, guard or holster cancels it.
func inspect() -> bool:
	if inspecting or is_swinging() or blocking or drawing or reloading or _holster_to > 0.0:
		return false
	inspecting = true
	_inspect_t = 0.0
	cue.emit(ZzMedievalArtTable.cue(id, &"inspect"))
	return true


## Fraction through the look-over, 0..1 (0 when not inspecting).
func inspect_phase() -> float:
	return clampf(_inspect_t / maxf(inspect_s, 0.01), 0.0, 1.0) if inspecting else 0.0


## Puts the weapon away (true) or brings it out (false). Stowing cancels a look-over and a draw.
func holster(on: bool) -> void:
	if on == (_holster_to > 0.0):
		return
	_holster_to = 1.0 if on else 0.0
	if on:
		inspecting = false
		_inspect_t = 0.0
		drawing = false
		blocking = false
	cue.emit(ZzMedievalArtTable.cue(id, &"holster" if on else &"unholster"))


func set_blocking(on: bool) -> void:
	if on and not blocking:
		cue.emit(&"guard_up")
		inspecting = false
	blocking = on


## The bow's button. Holding draws; letting go looses if the draw reached [member min_charge]
## and relaxes it otherwise (the arsenal refuses a short draw the same way).
func hold_draw(held: bool) -> void:
	if held and not drawing and nocked:
		cue.emit(&"draw")
		_draw_full_sent = false
	if not held and drawing:
		if draw >= min_charge:
			loose()
		else:
			cue.emit(&"draw_relax")
	drawing = held and nocked


## A watcher's draw, from the replicated fraction: the copy eases to it instead of timing its
## own, since the owner's button is not on this machine.
func set_draw(fraction: float) -> void:
	_net_draw = clampf(fraction, 0.0, 1.0)


func set_reloading(on: bool, duration_s: float = 0.0) -> void:
	if on and not reloading:
		reloading = true
		loaded = false
		_load_t = 0.0
		_bolt_laid = false
		inspecting = false
		if duration_s > 0.0:
			load_s = duration_s
		cue.emit(&"reload_start")
	elif not on and reloading:
		# The simulation says the reload is over: snap to loaded rather than leave a
		# watcher's crossbow forever half-cocked after a missed snapshot.
		_finish_load()


## Looses the arrow or bolt: the string snaps forward, the hand kicks and the missile is
## announced to whoever draws it.
func loose() -> void:
	var charge := 1.0 if _row.get("projectile", "") == "bolt" else maxf(draw, _last_draw())
	_prev_draw = 0.0
	if _net_draw >= 0.0:
		_net_draw = 0.0
	loosed.emit(charge)
	cue.emit(&"bolt_fire" if _row.get("projectile", "") == "bolt" else &"bow_loose")
	_kick = 1.0
	drawing = false
	if _row.get("projectile", "") == "bolt":
		draw = 0.0
		loaded = false
	else:
		draw = 0.0
		nocked = false
		_nock_wait = 0.32
		_follow = 0.28
	style = ZzWeaponPose.Style.NONE
	style_t = 0.0


## The swing found something: the weapon recoils off it and a hit is heard. [param surface]
## names what was hit (default the weapon's own cue).
func hit(surface: StringName = &"flesh") -> void:
	_kick = 0.7
	cue.emit(StringName("hit_" + String(surface)))


## Pins the animation to a swing at phase [param t], for a still image or a test; the next
## [method advance] carries on from there.
func force(which: int, t: float) -> void:
	style = which
	style_dur = swing_s
	style_t = t * style_dur
	_struck_sent = true


var _prev_draw: float = 0.0
var _aim: float = 0.0        ## how far the bow is raised to the eye, eased so a loose follows through
var _off: float = 0.0        ## the draw hand's pull toward the string, eased so it leaves the string, not teleports
var _follow: float = 0.0     ## seconds the bow stays up after a loose

## How far a bow is raised to the eye, 0..1 (0 for anything else).
func aim_weight() -> float:
	return _aim


func _last_draw() -> float:
	return _prev_draw


## Steps every clock (swing, guard, draw, reload, look-over, holster) by [param dt] seconds. gs-sim's
## [code]GSSimMedievalAnim[/code] does it; the signals go out once the whole step is written.
func advance(dt: float) -> void:
	if _x_anim != null:
		_x_anim.advance(self, dt)  # perf-lint: allow dynamic_call optional native class, one call per frame


func _finish_load() -> void:
	reloading = false
	loaded = true
	draw = 1.0
	cue.emit(&"reload_done")


## The hand's pose now: {pos, rot, string_pull, nock, off_string, block, inspect, holstered}. Offsets from
## the rest pose in the aim frame; the host adds them to [code]rest[/code] and [code]hold[/code].
## gs-sim's [code]GSSimMedievalAnim[/code] computes it; empty-handed rest without the library.
func pose() -> Dictionary:
	if _x_anim == null:
		return {"pos": Vector3.ZERO, "rot": Vector3.ZERO, "string_pull": draw, "nock": loaded, "off_string": 0.0, "block": 0.0, "inspect": 0.0, "holstered": holstered}
	return _x_anim.pose(self)  # perf-lint: allow dynamic_call optional native class, one call per frame


## gs-sim's kernel holding the swings and this weapon's holds, or null without the library.
func _make_kernel() -> Object:
	var kernel := GSNativeHooks.make(&"GSSimPackPose", "held weapons do not move")
	if kernel == null:
		return null
	for which: int in range(ZzWeaponPose.Style.SLASH_R, ZzWeaponPose.Style.FIRE + 1):
		var rows := PackedFloat64Array()
		for key: Array in ZzWeaponPose.keys(which):
			var pos: Vector3 = key[1]
			var rot: Vector3 = key[2]
			rows.append_array(PackedFloat64Array([float(key[0]), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z]))
		kernel.call(&"set_swing", which, rows, which == ZzWeaponPose.Style.SLASH_L)
	var a: Dictionary = _row.get("aim", {})
	var g: Dictionary = _row.get("block", {"pos": ZzWeaponPose.GUARD_POS, "rot": ZzWeaponPose.GUARD_ROT})
	kernel.call(&"set_holds", a.get("pos", ZzWeaponPose.AIM_POS), a.get("rot", ZzWeaponPose.AIM_ROT), g["pos"], g["rot"])
	return kernel


func describe() -> Dictionary:
	return {
		"id": String(id), "style": String(ZzWeaponPose.style_name(style)),
		"t": snappedf(style_t / maxf(style_dur, 0.001), 0.01), "blocking": blocking,
		"draw": snappedf(draw, 0.01), "nocked": nocked, "loaded": loaded,
		"reloading": reloading, "inspecting": inspecting, "holstered": snappedf(holstered, 0.01),
	}
