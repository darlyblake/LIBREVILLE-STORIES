extends RefCounted
class_name HumanoidMotionProfile
## Profil de locomotion commun à tous les humanoïdes (joueur, PNJ, foule).
## L'âge détermine d'abord les capacités biomécaniques ; la présentation de genre
## n'apporte que des variations subtiles, jamais une caricature.

static func build(gender_value: String, age_value: int, variation_seed: int = 0) -> Dictionary:
	var gender_raw := gender_value.strip_edges().to_lower()
	var gender := "femme" if gender_raw in ["femme", "female", "woman", "girl", "f", "féminin", "feminin"] else ("homme" if gender_raw in ["homme", "male", "man", "boy", "m", "masculin"] else "neutre")
	var age := maxi(0, age_value)
	var profile := {
		"age_band": "adult",
		"walk_speed": 1.0,
		"run_speed": 1.0,
		"stride_length": 1.0,
		"cadence": 1.0,
		"arm_swing": 1.0,
		"hip_sway": 0.035,
		"torso_lean": 0.0,
		"step_lift": 1.0,
		"turn_speed": 1.0,
		"can_sprint": true,
		"can_jump": true,
		"walk_animation_rate": 1.0,
		"run_animation_rate": 1.0,
		"stop_braking": 1.0,
		"turn_acceleration": 1.0,
		"balance": 1.0
	}
	if age < 3:
		profile.merge({"age_band":"toddler", "walk_speed":0.42, "run_speed":0.0, "stride_length":0.42, "cadence":1.22, "arm_swing":0.55, "hip_sway":0.02, "torso_lean":0.08, "step_lift":0.72, "turn_speed":0.58, "can_sprint":false, "can_jump":false}, true)
	elif age < 6:
		profile.merge({"age_band":"preschool", "walk_speed":0.68, "run_speed":0.72, "stride_length":0.58, "cadence":1.18, "arm_swing":0.72, "hip_sway":0.025, "torso_lean":0.035, "step_lift":1.12, "turn_speed":0.78}, true)
	elif age < 13:
		profile.merge({"age_band":"child", "walk_speed":0.82, "run_speed":0.88, "stride_length":0.72, "cadence":1.12, "arm_swing":0.82, "hip_sway":0.025, "torso_lean":0.015, "step_lift":1.08, "turn_speed":0.92}, true)
	elif age < 18:
		profile.merge({"age_band":"teen", "walk_speed":0.94, "run_speed":0.96, "stride_length":0.91, "cadence":1.05, "arm_swing":0.92, "hip_sway":0.03, "turn_speed":0.98}, true)
	elif age < 60:
		profile["age_band"] = "adult"
	elif age < 70:
		profile.merge({"age_band":"senior", "walk_speed":0.78, "run_speed":0.0, "stride_length":0.78, "cadence":0.86, "arm_swing":0.72, "hip_sway":0.022, "torso_lean":0.035, "step_lift":0.78, "turn_speed":0.68, "can_sprint":false, "can_jump":false}, true)
	elif age < 80:
		profile.merge({"age_band":"elder", "walk_speed":0.58, "run_speed":0.0, "stride_length":0.66, "cadence":0.76, "arm_swing":0.58, "hip_sway":0.018, "torso_lean":0.065, "step_lift":0.64, "turn_speed":0.54, "can_sprint":false, "can_jump":false}, true)
	elif age < 90:
		profile.merge({"age_band":"very_elder", "walk_speed":0.44, "run_speed":0.0, "stride_length":0.54, "cadence":0.66, "arm_swing":0.46, "hip_sway":0.014, "torso_lean":0.09, "step_lift":0.52, "turn_speed":0.42, "can_sprint":false, "can_jump":false}, true)
	else:
		profile.merge({"age_band":"advanced_elder", "walk_speed":0.34, "run_speed":0.0, "stride_length":0.44, "cadence":0.58, "arm_swing":0.36, "hip_sway":0.01, "torso_lean":0.11, "step_lift":0.42, "turn_speed":0.34, "can_sprint":false, "can_jump":false}, true)

	# Différences de présentation légères et bornées : elles ne remplacent jamais
	# les caractéristiques individuelles, la morphologie ou les animations du rig.
	if gender == "femme" and age >= 18:
		profile["hip_sway"] = 0.065
		profile["arm_swing"] = float(profile["arm_swing"]) * 0.94
		profile["stride_length"] = float(profile["stride_length"]) * 0.96
		profile["balance"] = 1.02
	elif gender == "homme" and age >= 18:
		profile["hip_sway"] = 0.025
		profile["arm_swing"] = float(profile["arm_swing"]) * 1.04

	var rng := RandomNumberGenerator.new()
	rng.seed = abs(variation_seed) + age * 7919
	var personal_variation := rng.randf_range(0.94, 1.06)
	profile["stride_length"] = float(profile["stride_length"]) * personal_variation
	profile["cadence"] = float(profile["cadence"]) / personal_variation
	profile["hip_sway"] = float(profile["hip_sway"]) * rng.randf_range(0.75, 1.25)
	profile["walk_animation_rate"] = float(profile["cadence"])
	profile["run_animation_rate"] = clampf(float(profile["cadence"]) * 1.08, 0.55, 1.45)
	profile["stop_braking"] = 1.0 / maxf(float(profile["walk_speed"]), 0.35)
	profile["turn_acceleration"] = float(profile["turn_speed"])
	profile["balance"] = float(profile["balance"]) * float(profile["turn_speed"])
	return profile
