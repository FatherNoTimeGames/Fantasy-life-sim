extends SceneTree

func _init():
	run.call_deferred()

func run():
	var ui = load("res://observer.tscn").instantiate()
	root.add_child(ui)
	await process_frame
	assert(ui.world.day == 1 and ui.world.favor == 1)
	var answer = InputEventAction.new()
	answer.action = "ui_accept"
	answer.pressed = true
	root.push_input(answer)
	answer.pressed = false
	root.push_input(answer)
	await process_frame
	assert(ui.tick == 1)
	ui.reset()
	ui.buttons.step.pressed.emit()
	ui.buttons.step.pressed.emit()
	assert(ui.world.hired == 1)
	var prior = ui.world.people.duplicate(true)
	ui.compare()
	assert(ui.world.hired == 0)
	for i in 3:
		for field in ["bread","grain","coins","hunger"]:
			assert(prior[i][field] == ui.world.people[i][field])
	ui.step()
	var alternate_stock = ui.world.people.duplicate(true)
	ui.compare()
	assert(ui.world.people != alternate_stock)
	ui.reset()
	ui.step()
	ui.step()
	assert(prior == ui.world.people)
	ui.older()
	ui.newer()
	var wide = {}
	for i in 35:
		for k in 3:
			ui.follow(k)
			await process_frame
			for id in ui.labels:
				var l = ui.labels[id]
				var width = l.get_theme_font("font").get_multiline_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
				if width > l.size.x and not id.begins_with("log"):
					wide[id] = l.text
				if l.get_line_count()>2 or l.size.y > 48 and id.begins_with("log"):
					wide[id] = l.text
		ui.step()
	print("Overflow: ",wide)
	var end = ui.world.journal.duplicate()
	ui.reset()
	ui.cycle_speed()
	ui.cycle_speed()
	ui.toggle()
	ui._process(70)
	assert(ui.world.journal == end and ui.world.done() and not ui.running)
	ui.new_seed()
	assert(ui.current_seed != ui.starting_seed and ui.tick == 0)
	ui.home()
	assert(ui.current_seed == 1783)
	var pointer = InputEventMouseButton.new()
	pointer.position = ui.cards[0].get_global_rect().get_center()
	pointer.button_index = MOUSE_BUTTON_LEFT
	pointer.pressed = true
	root.push_input(pointer,true)
	pointer.pressed = false
	root.push_input(pointer,true)
	await process_frame
	assert(ui.selected == 0)
	print("UI replay, inspection, input and speed pass")
	quit(int(not wide.is_empty()))
