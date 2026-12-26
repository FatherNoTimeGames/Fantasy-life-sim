extends SceneTree
const Model = preload("res://o2/hamlet.gd")
var overflow := []
var zero_factor := RegEx.new()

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
		var bad := l.get_line_count()*height > l.size.y+1 if id.begins_with("line") else width > l.size.x or height > l.size.y+1
		if bad and overflow.size() < 10:
			overflow.append([id,l.text,width,l.size])

func run():
	zero_factor.compile(r"(?:Family|Interest|Ambition|Rest|Outdoors|Physical|Indoors|Precision|Specific) \+0(?:\.0)?(?:$|[^0-9.])")
	var ui = load("res://o2b1/refined_observer.tscn").instantiate()
	root.add_child(ui)
	await process_frame
	assert(ui.world.day == 1 and ui.world.phase == 0)
	for button in ui.buttons.values():
		assert(button.get_theme_font_size("font_size") == ui.text_pixels)
	# Real input starts the observer, preserved hit areas and focus.
	var action := InputEventAction.new()
	action.action = "ui_accept"
	action.pressed = true
	root.push_input(action)
	action.pressed = false
	root.push_input(action)
	await process_frame
	assert(ui.tick == 1)
	ui.reset()
	ui.open_tab(1)
	ui.follow(3)
	assert(ui.labels.sheet_1_1.text == "Trust toward strangers: Neutral")
	assert(ui.labels.sheet_0_3.text == "Family: Sibling of Tobin")
	assert(ui.labels.sheet_2_1.text == "Farm: Passionate (+3)")
	assert("Physical +2" in ui.labels.sheet_2_2.text and "Specific +1" in ui.labels.sheet_2_2.text)
	assert("Outdoors" not in ui.labels.sheet_2_2.text)
	assert(ui.labels.sheet_2_3.text == "Bakery: Neutral")
	assert(not ui.buttons.prev.visible and not ui.buttons.next.visible)
	assert(ui.page_count == 1)
	assert(ui.labels.line0.visible == false)
	# An offsetting preference remains visible, as does the cap on summed interest.
	assert(ui.interest_basis({"features":"Outdoors -2, Physical +2","specific":0,"general":0,"score":0}) == "Outdoors -2 · Physical +2")
	assert("limited to" in ui.interest_basis({"features":"Outdoors +2, Physical +2","specific":3,"general":4,"score":3}))
	# Test all residents, all phases, all decision and journal pages. Compare
	# the resulting world to the same seed stepped without any UI.
	for seed_value in [2,1783,9702,25540]:
		ui.current_seed = seed_value
		ui.reset()
		var baseline := Model.new(seed_value,false,7,true)
		for step in 42:
			for person in 4:
				ui.follow(person)
				ui.open_tab(1)
				await process_frame
				check_labels(ui)
				assert(ui.sheet_rows[0].size() <= ui.SHEET_ROWS)
				assert(ui.sheet_rows[1].size() <= ui.SHEET_ROWS)
				assert(ui.sheet_rows[2].size() <= ui.SHEET_ROWS)
				var text := ""
				for l in ui.sheet_labels:
					text += l.text + "\n"
				assert(" +0" not in text)
				for name_text in ["Trust toward strangers:","Generosity:","Honesty:","Ambition:","Coins:","Consecutive missed meals:","Persuasion:","Family:","Security:","Farm:","Bakery:"]:
					assert(name_text in text)
				ui.open_tab(0)
				assert(ui.buttons.prev.visible and ui.buttons.next.visible)
				for page in ui.page_count:
					ui.detail_page = page
					ui.refresh()
					await process_frame
					check_labels(ui)
					for line in ui.detail_lines:
						assert(zero_factor.search(line) == null)
				assert(ui.world.people == baseline.people)
			ui.step()
			baseline.advance()
		assert(ui.world.events == baseline.events and ui.world.people == baseline.people)
		ui.open_tab(2)
		for page in ui.page_count:
			ui.detail_page = page
			ui.refresh()
			await process_frame
			check_labels(ui)
	# Broad profile coverage without stepping every day.
	for seed_value in range(1,201):
		ui.current_seed = seed_value
		ui.reset()
		ui.open_tab(1)
		for person in 4:
			ui.follow(person)
			check_labels(ui)
	# 30-day event jumps and seed entry still work.
	ui.history_days = 14
	ui.observation_days = 30
	ui.reset()
	var long_run := Model.new(ui.current_seed,false,30,true,14)
	while not ui.world.done():
		ui.next_event()
		long_run.advance_to_significant()
		assert(ui.world.events == long_run.events)
	assert(ui.tick == 180)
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
	assert(ui.current_seed == 1234)
	print("O2b.1.1: character sheet, score formatting, 200 seeds, journal, focus, clock equivalence. Overflow: ",overflow)
	quit(int(not overflow.is_empty()))
