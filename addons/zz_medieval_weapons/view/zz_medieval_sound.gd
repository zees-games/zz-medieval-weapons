class_name ZzMedievalSound
extends RefCounted

## Which gs-audio stock weapon sound a [signal ZzWeaponAnim.cue] name plays ([GSWeaponSound]).
## Null when the cue is silent by design or gs-audio is not linked; a game that wants its own
## audio connects the cue itself and sets [member ZzMedievalHeld.play_builtin_sounds] false.

const CUES := {
	&"swing_light": &"swing", &"swing_heavy": &"swing_heavy", &"bash": &"bash",
	&"hit_steel": &"melee_metal", &"hit_iron": &"melee_metal", &"hit_wood": &"impact_wood",
	&"hit_flesh": &"melee_flesh", &"draw": &"draw_blade", &"draw_full": &"bow_draw",
	&"bow_loose": &"bow_fire", &"bolt_fire": &"crossbow_fire",
	&"reload_start": &"crossbow_load", &"reload_done": &"crossbow_load",
	&"holster": &"draw_blade", &"unholster": &"draw_blade", &"bolt_laid": &"crossbow_load",
}


## Cues that are deliberately silent (a stance change, a string settling); every other cue ZzWeaponAnim emits has a CUES entry.
const SILENT: Array[StringName] = [&"guard_up", &"draw_relax", &"nock", &"inspect"]


static func stream_for(cue: StringName, weapon_id: StringName = &"") -> AudioStream:
	return ClassDB.class_call_static(&"GSSimMedievalHeld", &"stream_for", cue, weapon_id) as AudioStream


