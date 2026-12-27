extends SceneTree
## Compare two independent active runs. Old-build parity is preserved at the O2b.1.4 commit.
const World = preload("res://simulation/hamlet.gd")


# Sort property names so the snapshot is independent of where a field is declared.
# Preserve all array and dictionary ordering inside the world, including event records.
func snapshot(object: Object) -> Dictionary:
	var names: Array[String] = []
	for property in object.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			names.append(property.name)
	names.sort()
	var state := {}
	for key in names:
		var value = object.get(key)
		if value is RandomNumberGenerator:
			value = {"seed":value.seed,"state":value.state}
		elif value is Object:
			value = snapshot(value)
		state[key] = value
	return state

func fingerprint(state: Dictionary) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(var_to_bytes(state))
	return hash.finish().hex_encode()

func _init():
	for seed_value in range(1,51):
		var a := World.new(seed_value,false,90,0)
		var b := World.new(seed_value,false,90,0)
		assert(fingerprint(snapshot(a))==fingerprint(snapshot(b)))
		a = World.new(seed_value,false,90,2)
		b = World.new(seed_value,false,90,2)
		assert(fingerprint(snapshot(a))==fingerprint(snapshot(b)))
		for horizon in [7,30,90]:
			while a.day<=horizon:
				a.advance()
				b.advance()
			assert(fingerprint(snapshot(a))==fingerprint(snapshot(b)))
			assert(a.events==b.events)
	print("50 seeds match independent O2b.2a replay at generation, after prehistory and days 7, 30, 90.")
	quit()
