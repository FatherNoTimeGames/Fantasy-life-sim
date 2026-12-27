extends RefCounted
## Reusable activity descriptions and sparse personal deviations from baseline values.
const BASE_VALUE := 2
const VALUES := ["Family", "Security"]
const FEATURES := ["Outdoors", "Indoors", "Physical", "Precision"]
const ACTIVITIES := {"Farm":["Outdoors","Physical"],"Bakery":["Indoors","Precision"]}

static func generate(seed_value: int, id: int) -> Dictionary:
	# Independent stream: adding a profile must not reroll the person's other traits,
	# kinship, resources, or initial skill.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 1009 + id * 9176
	var values := {}
	var preferences := {}
	var interests := {}
	var value_key: String = VALUES[rng.randi_range(0,VALUES.size()-1)]
	values[value_key] = rng.randi_range(0,4)
	for feature in FEATURES:
		if rng.randi_range(0,3) == 0:
			preferences[feature] = rng.randi_range(-2,2)
	for role in ACTIVITIES:
		if rng.randi_range(0,3) == 0:
			interests[role] = rng.randi_range(-3,3)
	return {"values":values,"preferences":preferences,"interests":interests}

static func value(person: Dictionary, key: String) -> int:
	return person.motivation.values.get(key,BASE_VALUE)

static func interest(person: Dictionary, activity: String) -> Dictionary:
	var general := 0
	var reasons := []
	for feature in ACTIVITIES.get(activity,[]):
		var weight: int = person.motivation.preferences.get(feature,0)
		general += weight
		reasons.append("%s %+d" % [feature,weight])
	var specific: int = person.motivation.interests.get(activity,0)
	return {"general":general,"specific":specific,"score":clampi(general+specific,-3,3),
		"features":", ".join(reasons)}
