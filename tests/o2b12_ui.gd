extends SceneTree
const World = preload("res://o2b12/hamlet.gd")
var overflow := []

func _init():
	run.call_deferred()

func check_labels(ui):
	for id in ui.labels:
		var l: Label = ui.labels[id]
		if not l.visible or l.text.is_empty():
			continue
		var font := l.get_theme_font("font")
		var pts := l.get_theme_font_size("font_size")
		var height := font.get_height(pts)
		var width := font.get_multiline_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
		var bad := l.get_line_count()*height > l.size.y+1 if id.begins_with("line") else width>l.size.x or height>l.size.y+1
		if bad and overflow.size()<6:
			overflow.append([id,l.text,width,l.size])

func run():
	var ui = load("res://o2b12/observer.tscn").instantiate()
	root.add_child(ui)
	await process_frame
	assert(ui.world.day==1 and ui.world.phase==0)
	ui.buttons.market.grab_focus()
	var action := InputEventAction.new()
	action.action = "ui_accept"
	action.pressed = true
	root.push_input(action)
	action.pressed = false
	root.push_input(action)
	await process_frame
	assert(ui.tab==3)
	var click := InputEventMouseButton.new()
	click.position = ui.buttons.visit.get_global_rect().get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click,true)
	click.pressed = false
	root.push_input(click,true)
	await process_frame
	assert(ui.tab==3 and ui.tick==5 and ui.world.phase==5 and ui.page_count==2)
	assert("Last visit" in ui.detail_lines[5])
	assert(ui.world.last_visit.bread.out==5 and ui.world.last_visit.bread.home==1)
	ui.next_visit()
	assert(ui.world.last_visit.bread.said==7 and ui.world.last_visit.bread.estimate==9)
	assert(ui.world.last_visit.bread.imported==3 and ui.world.last_visit.bread.out==0)
	ui.open_tab(1)
	ui.follow(3)
	assert("Paid " in ui.labels.sheet_2_12.text)
	ui.follow(0)
	assert("Paid " not in ui.labels.sheet_2_12.text)
	for seed_value in [2,1783,9702,25540]:
		ui.current_seed = seed_value
		ui.reset()
		var baseline := World.new(seed_value)
		while not baseline.done():
			for tab in [0,1,3]:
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
	ui.open_tab(3)
	assert(ui.buttons.visit.disabled and ui.world.last_visit.is_empty())
	print("Market, jumping, focus, pointer, speed and observation checks. Overflow: ",overflow)
	quit(int(not overflow.is_empty()))
