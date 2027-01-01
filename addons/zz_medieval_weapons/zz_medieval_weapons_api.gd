class_name ZzMedievalWeaponsApi
extends RefCounted

## The API level of this pack; raise it when a game would have to change.
## 2: gs-sim steps the held weapons and projectiles each frame (API 387); ZzMedievalHeld.by_hand.
## 3: Gone with the move into GameSpice Sim (needs 1129): ZzMedievalImpacts.colour, ZzWeaponAnim.aim_weight,
## ZzMedievalWorldModel.hip_offset and aim_offset. New: ZzMedievalHeld.carry_shift and carry_shift_aimed.
const LEVEL := 3
const OLDEST := 3
