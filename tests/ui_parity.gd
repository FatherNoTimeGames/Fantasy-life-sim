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

func run():
	var ui = load(SCENE).instantiate()
	root.add_child(ui)
	await process_frame
	hash.start(HashingContext.HASH_SHA256)
	for seed_value in [2,37,119]:
		ui.current_seed = seed_value
		ui.reset()
		while true:
			for tab in [0,1,2,3,4]:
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
	var actual := hash.finish().hex_encode()
	if OS.get_cmdline_user_args().has("--capture"):
		print("UI fingerprint ",actual)
		quit()
		return
	var expected := "2e3b303a86710d96106521d5c8351a48e766c9cd42878a266892ddcc23ca33c5"
	if actual != expected:
		printerr("Observer fingerprint differs: ",actual)
		quit(1)
	else:
		print("Observer labels, controls and layout match O2b.1.3 across three seeds.")
		quit()
