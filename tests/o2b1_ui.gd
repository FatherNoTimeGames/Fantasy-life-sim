extends SceneTree
func _init():
	run.call_deferred()
func run():
	var ui = load("res://o2b1/observer.tscn").instantiate()
	root.add_child(ui)
	await process_frame
	assert(ui.world.day == 1 and ui.world.phase == 0)
	var action := InputEventAction.new()
	action.action = "ui_accept"
	action.pressed = true
	root.push_input(action)
	action.pressed = false
	root.push_input(action)
	await process_frame
	assert(ui.tick == 1)
	ui.reset()
	var overflow := []
	var seeds := [2,1783,9702,25540]
	for seed_value in seeds:
		ui.current_seed = seed_value
		ui.reset()
		for step in 42:
			for person in 4:
				ui.follow(person)
				for view in 2:
					ui.open_tab(view)
					for page in ceili(ui.detail_lines.size()/8.0):
						ui.detail_page = page
						ui.refresh()
						await process_frame
						for id in ui.labels:
							var l: Label = ui.labels[id]
							if l.text.is_empty():
								continue
							var line_height := l.get_theme_font("font").get_height(l.get_theme_font_size("font_size"))
							var width := l.get_theme_font("font").get_multiline_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
							if (id.begins_with("line") and l.get_line_count()*line_height > l.size.y+1) or (not id.begins_with("line") and width > l.size.x):
								if overflow.size() < 8:
									overflow.append([id,l.text,l.get_line_count(),l.size])
			ui.step()
		assert(ui.world.done())
		ui.open_tab(2)
		var end = ui.world.events.duplicate(true)
		ui.next_detail()
		assert(ui.detail_page == 1)
		assert(ui.detail_lines[0].begins_with("#"))
		ui.prev_detail()
		assert(ui.detail_page == 0)
		ui.reset()
		ui.toggle()
		ui._process(200)
		assert(ui.world.events == end and not ui.running and ui.world.done())
	ui.reset()
	ui.history_days = 14
	ui.observation_days = 30
	ui.reset()
	assert(ui.world.eaten + ui.world.missed == 56 and ui.world.last_day == 30)
	while not ui.world.done():
		ui.next_event()
	assert(ui.world.eaten + ui.world.missed == 176)
	assert(ui.tick == 180 and ui.buttons.event.disabled)
	ui.reset()
	var click := InputEventMouseButton.new()
	click.position = ui.cards[3].get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click,true)
	click.pressed = false
	root.push_input(click,true)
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
	ui.new_seed()
	assert(ui.current_seed == 9153)
	print("O2b.1 UI: focus, card click, paging, speed, 4-seed layout. Overflow: ",overflow)
	quit(int(not overflow.is_empty()))
