extends SceneTree
const JobsWorld = preload("res://simulation/hamlet.gd")
var overflow := []

func _init():
	run.call_deferred()

func check_labels(ui):
	for id in ui.labels:
		var l: Label = ui.labels[id]
		if not l.visible or l.text.is_empty():
			continue
		assert(l.get_theme_font_size("font_size") == ui.text_pixels)
		var font := l.get_theme_font("font")
		var pts := l.get_theme_font_size("font_size")
		var height := font.get_height(pts)
		var width := font.get_multiline_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
		var bad := l.get_line_count()*height > l.size.y+1 if id.begins_with("line") else width>l.size.x or height>l.size.y+1
		if bad and overflow.size()<6:
			overflow.append([id,l.text,width,l.size])

func run():
	var ui = load("res://observer/observer.tscn").instantiate()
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
	# Exercise the character sheet, seed entry and long observation on the active scene.
	ui.current_seed = 2
	ui.history_days = 2
	ui.observation_days = 7
	ui.reset()
	ui.open_tab(1)
	ui.follow(3)
	assert(ui.labels.sheet_1_1.text == "Trust toward strangers: Neutral")
	assert(ui.labels.sheet_0_3.text == "Family: Sibling of Tobin")
	assert(ui.labels.sheet_2_1.text == "Farm: Passionate (+3)")
	assert("Physical +2" in ui.labels.sheet_2_2.text and "Specific +1" in ui.labels.sheet_2_2.text)
	assert(ui.labels.sheet_2_3.text == "Bakery: Neutral")
	assert(not ui.buttons.prev.visible and not ui.buttons.next.visible)
	assert(ui.interest_basis({"features":"Outdoors -2, Physical +2","specific":0,"general":0,"score":0}) == "Outdoors -2 · Physical +2")
	for seed_value in range(1,201):
		ui.current_seed = seed_value
		ui.reset()
		ui.open_tab(1)
		for person in 4:
			ui.follow(person)
			check_labels(ui)
			for cells in ui.sheet_rows:
				assert(cells.size() <= ui.SHEET_ROWS)
	ui.history_days = 14
	ui.observation_days = 30
	ui.reset()
	var long_run := JobsWorld.new(ui.current_seed,false,30,14)
	while not ui.world.done():
		ui.next_event()
		long_run.advance_to_significant()
		assert(ui.world.events == long_run.events)
	assert(ui.tick == 180)
	ui.reset()
	var card_click := InputEventMouseButton.new()
	card_click.position = ui.cards[3].get_global_rect().get_center()
	card_click.button_index = MOUSE_BUTTON_LEFT
	card_click.pressed = true
	root.push_input(card_click,true)
	card_click.pressed = false
	root.push_input(card_click,true)
	await process_frame
	assert(ui.selected == 3)
	ui.show_seed_entry()
	var dialog: ConfirmationDialog
	for child in ui.get_children():
		if child is ConfirmationDialog:
			dialog = child
	assert(dialog != null)
	for child in dialog.get_children():
		if child is LineEdit:
			child.text = "1234"
	dialog.confirmed.emit()
	await process_frame
	assert(ui.current_seed == 1234 and ui.tick == 0)
	print("Jobs, focus, pointer, previous tabs, playback and observation checks. Overflow: ",overflow)
	quit(int(not overflow.is_empty()))
