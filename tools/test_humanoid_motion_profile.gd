extends SceneTree
## Vérifie les profils de locomotion par âge, présentation et variations individuelles.

const PROFILE = preload("res://game/scripts/humanoid_motion_profile.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures: Array[String] = []
	var infant := PROFILE.build("femme", 2, 11)
	var child := PROFILE.build("homme", 9, 12)
	var adult_man := PROFILE.build("homme", 28, 13)
	var adult_woman := PROFILE.build("female", 28, 13)
	var senior := PROFILE.build("homme", 66, 14)
	var elder := PROFILE.build("homme", 84, 15)
	var very_elder := PROFILE.build("homme", 92, 16)

	if bool(infant.get("can_sprint", true)) or bool(infant.get("can_jump", true)):
		failures.append("Le profil tout-petit doit désactiver sprint et saut.")
	if float(child.get("walk_speed", 0.0)) >= float(adult_man.get("walk_speed", 0.0)):
		failures.append("La vitesse de marche enfant doit rester inférieure à celle de l'adulte.")
	if float(senior.get("walk_speed", 1.0)) >= float(adult_man.get("walk_speed", 0.0)):
		failures.append("La vitesse senior doit être inférieure à celle de l'adulte.")
	if float(elder.get("turn_speed", 1.0)) >= float(senior.get("turn_speed", 0.0)):
		failures.append("La vitesse de rotation doit diminuer avec le grand âge.")
	if float(very_elder.get("walk_speed", 1.0)) >= float(elder.get("walk_speed", 0.0)):
		failures.append("La marche doit encore ralentir après 90 ans.")
	if bool(elder.get("can_sprint", true)) or bool(elder.get("can_jump", true)):
		failures.append("Un profil âgé ne doit pas pouvoir sprinter ou sauter.")
	if absf(float(adult_woman.get("hip_sway", 0.0)) - float(adult_man.get("hip_sway", 0.0))) < 0.01:
		failures.append("Les profils adultes doivent conserver des signatures de démarche distinctes.")
	var child_woman := PROFILE.build("femme", 9, 12)
	var child_man := PROFILE.build("homme", 9, 12)
	if absf(float(child_woman.get("hip_sway", 0.0)) - float(child_man.get("hip_sway", 0.0))) > 0.001:
		failures.append("Aucune variation de démarche genrée ne doit être appliquée aux mineurs.")
	if not is_equal_approx(float(adult_woman.get("walk_animation_rate", 0.0)), float(adult_woman.get("cadence", 0.0))):
		failures.append("La cadence d'animation doit correspondre au profil biomécanique.")
	if float(adult_man.get("walk_speed", 0.0)) <= 0.0 or float(adult_man.get("stride_length", 0.0)) <= 0.0:
		failures.append("Le profil adulte doit avoir une foulée et une vitesse positives.")

	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return

	print("HumanoidMotionProfile OK : âges, alias de genre, variations adultes et cadence validés.")
	quit(0)
