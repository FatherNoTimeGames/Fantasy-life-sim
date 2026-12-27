extends "res://tests/o2b12_ui.gd"
const JobsWorld = preload("res://o2b13/hamlet.gd")

func run():
	var ui = load("res://o2b13/observer.tscn").instantiate()
	root.add_child(ui)
	await process_frame
	ui.buttons.jobs.grab_focus()
	var action := InputEventAction.new()
	action.action = "ui_accept"
	action.pressed = true
	root.push_input(action)
	action.pressed = false
	root.push_input(action)
	await process_frame
	assert(ui.tab==4)
	ui.follow(2)
	assert("Tobin and Mara" in ui.detail_lines[0])
	var click := InputEventMouseButton.new()
	click.position = ui.buttons.visit.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click,true)
	click.pressed = false
	root.push_input(click,true)
	await process_frame
	assert(ui.tab==3 and ui.tick==5 and ui.world.phase==5)
	ui.next_visit()
	ui.open_tab(4)
	assert("Guaranteed" in ui.detail_lines[0])
	ui.open_tab(1)
	assert("Paid " in ui.labels.sheet_2_12.text)
	for seed_value in [2,12,119,9702,25540]:
		ui.current_seed = seed_value
		ui.reset()
		var baseline := JobsWorld.new(seed_value)
		while not baseline.done():
			for tab in [0,1,3,4]:
				ui.open_tab(tab)
				for person in (1 if tab==3 else 4):
					ui.follow(person)
					for i in ui.page_count:
						ui.detail_page = i
						ui.refresh()
						check_labels(ui)
			baseline.advance()
			ui.single_step()
		ui.open_tab(2)
		for i in ui.page_count:
			ui.detail_page = i
			ui.refresh()
			check_labels(ui)
		assert(ui.world.events==baseline.events and ui.world.people==baseline.people)
		ui.reset()
		while not ui.buttons.visit.disabled:
			ui.next_visit()
		while not ui.world.done():
			ui.next_event()
		assert(ui.world.events==baseline.events and ui.tick==42)
		ui.reset()
		ui.cycle_speed()
		ui.toggle()
		ui._process(200)
		assert(ui.world.events==baseline.events)
	ui.history_days = 0
	ui.observation_days = 1
	ui.reset()
	ui.open_tab(4)
	assert("No continuing" in ui.detail_lines[0])
	print("Jobs, focus, pointer, previous tabs, playback and observation checks. Overflow: ",overflow)
	quit(int(not overflow.is_empty()))
