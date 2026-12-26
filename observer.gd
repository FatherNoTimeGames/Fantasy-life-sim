extends Control

const Model = preload("hamlet.gd")
const INK = Color("101e20")
const PANEL = Color("192f30")
const PALE = Color("f7eed7")
const SAGE = Color("b4cec0")
const GOLD = Color("efbf79")
const MINT = Color("93d9b9")
const SPEEDS = [1, 2, 5]
@export_range(1, 999999) var starting_seed := 1783
@export_range(0, 10) var favor_weight := 4
@export_range(0.2, 5.0, 0.1) var seconds_per_step := 1.8
var world
var current_seed: int
var selected := 2
var running := false
var speed := 0
var elapsed := 0.0
var page := 0
var tick := 0
var alternate := -99
var labels = {}
var buttons = {}
var cards = []
var generation := 0

func _ready():
	current_seed = starting_seed
	build()
	reset()
	buttons.step.grab_focus()

func style(color: Color, edge := Color.TRANSPARENT) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = edge
	s.set_border_width_all(2)
	s.set_corner_radius_all(12)
	return s

func panel(rect: Rect2):
	var box = Panel.new()
	box.position = rect.position
	box.size = rect.size
	box.add_theme_stylebox_override("panel",style(PANEL))
	box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(box)

func label(id: String, rect: Rect2, pts := 19, color := PALE):
	var l = Label.new()
	l.position = rect.position
	l.size = rect.size
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",pts)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	l.clip_text = true
	add_child(l)
	labels[id] = l

func button(id: String, caption: String, rect: Rect2, action: Callable):
	var b = Button.new()
	b.text = caption
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size",19)
	for state in ["normal","hover","pressed","disabled"]:
		b.add_theme_stylebox_override(state,style({"normal":Color("254344"),"hover":Color("345957"),"pressed":Color("466c60"),"disabled":PANEL}[state]))
		b.add_theme_color_override("font_"+state+"_color",PALE)
	b.add_theme_color_override("font_color",PALE)
	b.add_theme_color_override("font_disabled_color",Color("75948b"))
	b.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,GOLD))
	b.pressed.connect(action)
	add_child(b)
	buttons[id] = b
	return b

func build():
	label("title",Rect2(30,12,310,46),33)
	label("date",Rect2(32,56,310,30),16,GOLD)
	button("reset","Restart",Rect2(462,23,117,55),reset)
	button("home","Home",Rect2(345,23,106,55),home)
	button("new","New seed",Rect2(589,23,129,55),new_seed)
	button("speed","1×",Rect2(745,23,92,55),cycle_speed)
	button("step","Step",Rect2(847,23,126,55),single_step)
	button("play","Play",Rect2(983,23,187,55),toggle)
	buttons.play.add_theme_stylebox_override("normal",style(MINT))
	buttons.play.add_theme_color_override("font_color",INK)
	for i in 3:
		var x = 30 + i*384
		cards.append(button("card"+str(i),"",Rect2(x,101,372,107),follow.bind(i)))
		label("role"+str(i),Rect2(x+19,109,331,28),16,GOLD)
		label("name"+str(i),Rect2(x+19,137,331,32),23)
		label("stock"+str(i),Rect2(x+19,172,338,26),17,SAGE)
	panel(Rect2(30,224,466,252))
	label("follow",Rect2(50,238,430,30),17,MINT)
	label("intent",Rect2(50,272,430,36),23)
	for j in 5:
		label("detail"+str(j),Rect2(50,315+j*29,432,28),17,PALE if j < 2 else SAGE)
	panel(Rect2(510,224,660,252))
	label("choice",Rect2(530,238,617,30),17,GOLD)
	label("outcome",Rect2(530,272,619,36),23)
	for j in 3:
		label("score"+str(j),Rect2(530,311+j*29,623,29),17,PALE if j < 2 else SAGE)
	button("compare","Replay without gift",Rect2(530,407,253,53),compare)
	label("effect",Rect2(797,404,355,60),16,MINT)
	panel(Rect2(30,492,1140,207))
	label("history",Rect2(50,505,750,34),18,GOLD)
	button("older","Older",Rect2(916,501,108,48),older)
	button("newer","Newer",Rect2(1034,501,116,48),newer)
	for j in 3:
		label("log"+str(j),Rect2(50,549+47*j,1100,46),16,PALE if j == 0 else SAGE)
		labels["log"+str(j)].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func reset():
	running = false
	elapsed = 0
	page = 0
	alternate = -99
	tick = 0
	world = Model.new(current_seed,favor_weight)
	refresh()

func home():
	generation = 0
	current_seed = starting_seed
	reset()

func new_seed():
	generation += 1
	current_seed = 1 + posmod(starting_seed - 1 + generation * 7919,999999)
	reset()

func follow(i: int):
	selected = i
	refresh()

func cycle_speed():
	speed = (speed + 1) % SPEEDS.size()
	refresh()

func toggle():
	if world.done():
		reset()
	running = !running
	elapsed = 0
	refresh()

func single_step():
	running = false
	elapsed = 0
	step()

func step():
	if not world.done():
		world.advance()
		tick += 1
		page = 0
	if world.done():
		running = false
		if buttons.step.has_focus():
			buttons.play.grab_focus()
	refresh()

func older():
	running = false
	page = mini(page+1, floori((world.journal.size()-1)/3.0))
	refresh()

func newer():
	page = maxi(0,page-1)
	refresh()

func compare():
	running = false
	elapsed = 0
	if alternate != -99:
		alternate = -99
	elif not world.choice.is_empty() and world.choice.favor >= 0:
		alternate = world.choice.when
	else:
		return
	world = Model.new(current_seed,favor_weight,alternate)
	for i in tick:
		world.advance()
	page = 0
	refresh()

func _process(delta):
	if running:
		elapsed += delta * SPEEDS[speed]
		while running and elapsed >= seconds_per_step:
			elapsed -= seconds_per_step
			step()

func _unhandled_key_input(event):
	if event.pressed and not event.echo:
		match event.keycode:
			KEY_RIGHT:
				if event.shift_pressed:
					single_step()
			KEY_P: toggle()
			KEY_R: reset()
			KEY_N: new_seed()

func refresh():
	var w = world
	var test = alternate != -99
	labels.title.text = w.village + (" · Test" if test else "")
	var date = "Week complete" if w.done() else "Day %d / 7   ·   %s" % [w.day,w.PHASES[w.phase]]
	labels.date.text = "%s   ·   Seed %d" % [date,current_seed]
	buttons.speed.text = str(SPEEDS[speed])+"×"
	buttons.play.text = "Restart & play" if w.done() else ("Pause" if running else "Play")
	buttons.step.disabled = w.done()
	for i in 3:
		var p = w.people[i]
		cards[i].add_theme_stylebox_override("normal",style(Color("23493f"),MINT) if i == selected else style(PANEL))
		labels["role"+str(i)].text = w.ROLES[i].to_upper() + ("    /    FOLLOWING" if i == selected else "")
		labels["name"+str(i)].text = p.name
		labels["stock"+str(i)].text = "%d coins    ·    %d grain    ·    %d bread" % [p.coins,p.grain,p.bread]
	var person = w.people[selected]
	labels.follow.text = "FOLLOWING   /   " + person.name.to_upper()
	labels.intent.text = person.intent
	var prefix = ["Slightly ","","Very "][person.trait_level-1]
	var labor = selected == 2
	var goal = "Save %d coins" % person.goal if labor else "Keep %d %s in reserve" % [person.goal,["grain","loaves"][selected]]
	var family = "Sibling of " + w.people[w.kin if labor else 2].name if labor or selected == w.kin else "No relatives here"
	var skill = w.job(w.craft) if labor else w.job(selected)
	var details = [
		"Goal   ·   "+goal,
		"Values   ·   " + ("Security and family" if labor else "Provisions and generosity"),
		"%s%s   ·   %s" % [prefix,"loyal" if labor else "generous",family],
		"%s skill %d   ·   %d missed meals in a row" % [skill,person.skill,person.hunger],
		"Remembers a loaf from "+w.people[w.favor].name if labor and w.favor >= 0 else ("Shift promised to "+w.people[w.hired].name if labor and w.hired >= 0 else "Paid shifts since prior days   ·   %d" % w.settled)]
	for i in 5:
		labels["detail"+str(i)].text = details[i]
	show_choice()
	var count = w.journal.size()
	labels.history.text = "HAMLET JOURNAL    /    %d–%d of %d    ·    Newest first" % [1+3*page,mini(3*page+3,count),count]
	if (page+1)*3 >= count and buttons.older.has_focus():
		buttons.newer.grab_focus()
	if page == 0 and buttons.newer.has_focus():
		buttons.older.grab_focus()
	buttons.older.disabled = (page+1)*3 >= count
	buttons.newer.disabled = page == 0
	for i in 3:
		var index = page*3+i
		labels["log"+str(i)].text = w.journal[index] if index < count else ""

func show_choice():
	var w = world
	var c = w.choice
	var test = alternate != -99
	var gift = not c.is_empty() and c.favor >= 0 and c.when > 0
	if not test and not gift and buttons.compare.has_focus():
		buttons.play.grab_focus()
	buttons.compare.disabled = not test and not gift
	buttons.compare.text = "Restore original" if test else "Replay without gift"
	labels.effect.text = "Test · ignored day %d favor" % alternate if test else "No favor in this decision"
	if w.day == 1 and w.phase == 0:
		labels.choice.text = "MORNING   /   " + w.people[2].name.to_upper()
		labels.outcome.text = "Who gets the extra pair of hands?"
		labels.score0.text = "Both owners can offer one paid shift."
		labels.score1.text = "Use Step to see the offers, then Step again for the choice."
		labels.score2.text = "Each loaf costs 6 coins. Each grain costs 3."
		labels.effect.text = "Available after a remembered gift"
		return
	if c.is_empty():
		labels.choice.text = "TODAY’S OFFERS"
		labels.outcome.text = w.people[2].name + " is looking for work"
		for i in 2:
			labels["score"+str(i)].text = w.explanations[i]
		labels.score2.text = "Next step   ·   Choose a shift"
		return
	labels.choice.text = "SHIFT DECISION    /    " + w.stamp(c.when).to_upper()
	labels.outcome.text = w.people[2].name + " chose " + w.job(c.best)
	for i in 2:
		labels["score"+str(i)].text = c.lines[i]
	labels.score2.text = c.reason + "   ·   Pay × urgency"
	if gift and not test:
		labels.effect.text = "%s gave bread · %s\nWithout favor → %s" % [w.people[c.favor].name,w.stamp(c.given),w.job(c.without.best)]
