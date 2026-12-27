extends SceneTree
const SCENE = "res://observer/observer.tscn"
var hash := HashingContext.new()

func _init():
	run.call_deferred()

func capture(ui):
	var state := {}
	for collection in [ui.labels,ui.buttons]:
		for key in collection:
			var control: Control = collection[key]
			var value: Array = [control.visible,control.position,control.size,control.get_theme_font_size("font_size")]
			var message: String = control.text
			if key=="title":
				message = message.replace("O2b.1.3","BUILD").replace("O2b.1.4","BUILD")
			value.append(message)
			if control is Button:
				value.append(control.disabled)
			state[key] = value
	hash.update(var_to_bytes(state))

func fingerprint(ui) -> String:
	hash = HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	for seed_value in [2,16,73]:
		ui.current_seed = seed_value
		ui.reset()
		while true:
			for tab in [0,1,2,3,4,5]:
				ui.open_tab(tab)
				for person in (1 if tab in [2,3] else 4):
					ui.follow(person)
					for page in [0,ui.page_count-1]:
						ui.detail_page = page
						ui.refresh()
						capture(ui)
			if ui.world.done():
				break
			ui.single_step()
	return hash.finish().hex_encode()

func run():
	var a = load(SCENE).instantiate()
	root.add_child(a)
	await process_frame
	var first := fingerprint(a)
	a.queue_free()
	await process_frame
	var b = load(SCENE).instantiate()
	root.add_child(b)
	await process_frame
	var second := fingerprint(b)
	assert(first==second)
	print("Independent observer fingerprints match across three seeds and all six tabs.")
	quit()
