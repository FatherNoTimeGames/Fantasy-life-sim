extends SceneTree
## Compare the active world with captured O2b.1.3 results. No observer is involved.
const World = preload("res://simulation/hamlet.gd")
const REFERENCE = "res://tests/o2b13_reference.tsv"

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
	var args := OS.get_cmdline_user_args()
	var capture := args.has("--capture")
	var rows: PackedStringArray = []
	for seed_value in range(1,501):
		var w := World.new(seed_value,false,90,0)
		var values: PackedStringArray = [str(seed_value),fingerprint(snapshot(w))]
		w = World.new(seed_value,false,90,2)
		values.append(fingerprint(snapshot(w)))
		for horizon in [7,30,90]:
			while w.day <= horizon:
				w.advance()
			var state := snapshot(w)
			# Include formatted event text for the observer as well as structured facts.
			var journal: Array[String] = []
			for event in w.events:
				journal.append(w.format_event(event))
			state["journal_text"] = journal
			values.append(fingerprint(state))
		rows.append("\t".join(values))
	var result := "\n".join(rows)+"\n"
	if capture:
		print(result.trim_suffix("\n"))
	else:
		var expected := FileAccess.get_file_as_string(REFERENCE)
		if result != expected:
			var old_rows := expected.split("\n")
			for i in rows.size():
				if i>=old_rows.size() or rows[i]!=old_rows[i]:
					printerr("First differing seed: ",i+1)
					printerr("Expected: ",old_rows[i] if i<old_rows.size() else "missing")
					printerr("Actual:   ",rows[i])
					break
			quit(1)
			return
		print("500 seeds match O2b.1.3 at generation, after prehistory, and days 7, 30, 90.")
	quit()
