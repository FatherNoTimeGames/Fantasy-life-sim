extends Control
## Read-only observer of the active simulation.
const INK = Color("101e20")
const PANEL = Color("192f30")
const PALE = Color("f7eed7")
const SAGE = Color("b4cec0")
const GOLD = Color("efbf79")
const MINT = Color("93d9b9")
const SPEEDS = [1, 2, 5]
@export_range(1, 999999) var starting_seed := 1783
@export_range(0.2, 5.0, 0.1) var seconds_per_step := 1.8
var world
var current_seed: int
var selected := 2
var running := false
var speed := 0
var elapsed := 0.0
var page := 0
var tick := 0
var labels = {}
var buttons = {}
var cards = []
const Motivation = preload("res://simulation/characters/motivations.gd")
const IDS = [11,12,21,22]
const JOBS = [101,102]
@export var neutral_hiring := false
@export var individual_motivations := true
@export_range(0, 60) var history_days := 2
@export_range(1, 90) var observation_days := 7
var tab := 0
var detail_page := 0
var detail_lines: Array[String] = []
var page_count := 1
@export_range(10, 14) var text_pixels := 14
const SHEET_ROWS := 16
const SHEET_X := [52, 423, 794]
const SHEET_WIDTH := 350
const SHEET_Y := 281
const SHEET_ROW_HEIGHT := 23
const INTEREST_NAMES := ["Strong aversion","Aversion","Dislikes","Neutral","Likes","Enjoys","Passionate"]
var sheet_labels: Array[Label] = []
var sheet_rows: Array = []
const Settings = preload("res://simulation/economy/settings.gd")
@export var economy: Settings = Settings.new()
const Policy = preload("res://simulation/employment/terms.gd")
@export var employment: Policy = Policy.new()
const World = preload("res://simulation/hamlet.gd")
const Relationships = preload("res://simulation/characters/relationships.gd")
@export var relationship_settings: Relationships = Relationships.new()
var relation_target := -1
var relation_targets := []

## Initialization and scene construction

func _ready():
	individual_motivations = true
	current_seed = starting_seed
	build()
	reset()
	buttons.step.grab_focus()

func create_world():
	return World.new(current_seed,neutral_hiring,observation_days,history_days,economy,employment,relationship_settings)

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
	build_dashboard()
	build_character_sheet()
	build_market_controls()
	button("jobs","Jobs",Rect2(467,222,100,50),open_tab.bind(4))
	button("relationships","Relationships",Rect2(563,222,136,50),open_tab.bind(5))
	for i in 5:
		var b: Button = buttons[["decision","person","journal","market","jobs"][i]]
		b.position.x = 43+i*100
		b.size.x = 94
	buttons.relationships.position.x = 543
	buttons.jobs.add_theme_font_size_override("font_size",text_pixels)
	buttons.relationships.add_theme_font_size_override("font_size",text_pixels)
	labels.heading.position.x = 693
	labels.heading.size.x = 457
	for i in 3:
		var b: Button = button("relation"+str(i),"",Rect2(52+i*245,281,235,37),select_relation.bind(i))
		b.add_theme_font_size_override("font_size",text_pixels)
	button("follow_relation","Follow person",Rect2(802,281,348,37),follow_relation).add_theme_font_size_override("font_size",text_pixels)

func build_dashboard():
	label("title",Rect2(30,12,310,46),32)
	label("date",Rect2(32,56,310,30),16,GOLD)
	button("seed","Seed…",Rect2(346,23,100,55),show_seed_entry)
	button("reset","Restart",Rect2(454,23,116,55),reset)
	button("new","New seed",Rect2(578,23,125,55),new_seed)
	button("speed","1×",Rect2(711,23,88,55),cycle_speed)
	button("step","Step",Rect2(807,23,116,55),single_step)
	button("play","Play",Rect2(931,23,239,55),toggle)
	for i in 4:
		var x := 30 + i*287
		cards.append(button("card"+str(i),"",Rect2(x,96,276,101),follow.bind(i)))
		label("role"+str(i),Rect2(x+12,101,254,25),16,GOLD)
		label("name"+str(i),Rect2(x+12,126,254,31),23)
		label("stock"+str(i),Rect2(x+12,160,254,27),16,SAGE)
	panel(Rect2(30,210,1140,489))
	button("decision","Decision",Rect2(43,222,170,50),open_tab.bind(0))
	button("person","Person",Rect2(221,222,170,50),open_tab.bind(1))
	button("journal","Journal",Rect2(399,222,170,50),open_tab.bind(2))
	label("heading",Rect2(585,225,565,42),18,GOLD)
	for i in 8:
		label("line"+str(i),Rect2(52,283+45*i,1098,43),19,PALE if i%2 == 0 else SAGE)
		labels["line"+str(i)].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button("prev","Previous",Rect2(815,651,162,37),prev_detail)
	button("next","Next",Rect2(985,651,166,37),next_detail)
	label("page",Rect2(52,650,505 if individual_motivations else 740,38),17,MINT)
	if individual_motivations:
		button("event","Next event",Rect2(560,651,245,37),next_event)

func build_character_sheet():
	theme = Theme.new()
	theme.default_font_size = text_pixels
	for l in labels.values():
		l.add_theme_font_size_override("font_size",text_pixels)
	for b in buttons.values():
		b.add_theme_font_size_override("font_size",text_pixels)
	for col in 3:
		for row in SHEET_ROWS:
			var id := "sheet_%d_%d" % [col,row]
			label(id,Rect2(SHEET_X[col],SHEET_Y+row*SHEET_ROW_HEIGHT,SHEET_WIDTH,SHEET_ROW_HEIGHT),text_pixels)
			sheet_labels.append(labels[id])
			labels[id].hide()

func build_market_controls():
	for i in 3:
		var b: Button = buttons[["decision","person","journal"][i]]
		b.position.x = 43+i*133
		b.size.x = 125
	button("market","Market",Rect2(442,222,125,50),open_tab.bind(3))
	button("visit","Next visit",Rect2(399,651,151,37),next_visit)
	labels.page.size.x = 340
	for id in ["market","visit"]:
		buttons[id].add_theme_font_size_override("font_size",text_pixels)

## Navigation and clock controls

func reset():
	running = false
	elapsed = 0
	page = 0
	detail_page = 0
	tick = 0
	world = create_world()
	relation_target = -1
	refresh()

func new_seed():
	current_seed = 1 + posmod(current_seed - 1 + 7919,999999)
	reset()

func show_seed_entry():
	running = false
	var dialog := ConfirmationDialog.new()
	dialog.title = "Enter a world seed"
	dialog.ok_button_text = "Load"
	var input := LineEdit.new()
	input.text = str(current_seed)
	input.placeholder_text = "1–999999"
	input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	input.custom_minimum_size = Vector2(300,48)
	dialog.add_child(input)
	add_child(dialog)
	dialog.confirmed.connect(func():
		if input.text.is_valid_int() and input.text.to_int() >= 1 and input.text.to_int() <= 999999:
			current_seed = input.text.to_int()
			reset()
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	input.text_submitted.connect(func(_t): dialog.get_ok_button().pressed.emit(); dialog.hide())
	dialog.popup_centered()
	input.grab_focus()
	input.select_all()
	refresh()
	for child in get_children():
		if child is ConfirmationDialog:
			child.theme = theme

func follow(i: int):
	if selected!=i:
		relation_target = -1
	selected = i
	detail_page = 0
	refresh()

func open_tab(i: int):
	tab = i
	detail_page = 0
	running = false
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
	detail_page = 0
	if not world.done():
		world.advance()
		tick += 1
		page = 0
	if world.done():
		running = false
		if buttons.step.has_focus():
			buttons.play.grab_focus()
	refresh()

func next_event():
	running = false
	elapsed = 0
	tick += world.advance_to_significant()
	tab = 2
	detail_page = 0
	refresh()

func next_visit():
	running = false
	elapsed = 0
	var target: int = world.route.next_day
	while not world.done() and world.route.next_day==target:
		world.advance()
		tick += 1
	open_tab(3)

func prev_detail():
	running = false
	detail_page = maxi(0,detail_page-1)
	refresh()

func next_detail():
	running = false
	detail_page = mini(detail_page+1,page_count-1)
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

## Read-only refresh

func refresh():
	refresh_dashboard()
	refresh_character_sheet()
	refresh_market_controls()
	refresh_relationship_controls()
	labels.title.text = world.village+" · O2b.2a"

func refresh_dashboard():
	var w = world
	labels.title.text = w.village + (" · O2b.1" if individual_motivations else " · O2a")
	var date := ("Run complete" if individual_motivations else "Week complete") if w.done() else "Day %d / %d · %s" % [w.day,w.last_day,w.PHASES[w.phase]]
	labels.date.text = "%s · Seed %d" % [date,current_seed]
	buttons.speed.text = str(SPEEDS[speed])+"×"
	buttons.play.text = "Restart & play" if w.done() else ("Pause" if running else "Play")
	buttons.step.disabled = w.done()
	if individual_motivations:
		buttons.event.disabled = w.done()
	for i in 4:
		var p: Dictionary = w.people[IDS[i]]
		cards[i].add_theme_stylebox_override("normal",style(Color("23493f"),MINT) if i == selected else style(PANEL))
		labels["role"+str(i)].text = p.role.to_upper() + (" · FOLLOWING" if i == selected else "")
		labels["name"+str(i)].text = p.name
		labels["stock"+str(i)].text = "%dc · %d grain · %d bread" % [p.coins,p.grain,p.bread]
	var tabs := ["decision","person","journal"]
	if buttons.has("market"):
		tabs.append("market")
	if buttons.has("jobs"):
		tabs.append("jobs")
	tabs.append("relationships")
	for i in tabs.size():
		buttons[tabs[i]].add_theme_stylebox_override("normal",style(Color("345957"),MINT) if tab == i else style(PANEL))
	detail_lines.clear()
	match tab:
		0: decision_view()
		1: person_view()
		2: pass
		3: market_view()
		4: jobs_view()
		5: relationships_view()
	page_count = maxi(1,ceili((w.events.size() if tab == 2 else detail_lines.size())/float(7 if tab==5 else 8)))
	if tab == 2:
		detail_page = clampi(detail_page,0,page_count-1)
		journal_view()
	var pages := page_count
	detail_page = clampi(detail_page,0,pages-1)
	for i in 8:
		var index := i if tab == 2 else detail_page*(7 if tab==5 else 8)+i
		labels["line"+str(i)].text = detail_lines[index] if index < detail_lines.size() else ""
		labels["line"+str(i)].position.y = 322+45*i if tab==5 else 283+45*i
	labels.page.text = "Page %d / %d   ·   %s" % [detail_page+1,pages,"Neutral employer rankings" if neutral_hiring else "Normal hiring"]
	if detail_page == 0 and buttons.prev.has_focus():
		buttons.decision.grab_focus()
	if detail_page == pages-1 and buttons.next.has_focus():
		buttons.decision.grab_focus()
	buttons.prev.disabled = detail_page == 0
	buttons.next.disabled = detail_page == pages-1

func refresh_character_sheet():
	var viewing_sheet := tab == 1
	for l in sheet_labels:
		l.visible = viewing_sheet
	for i in 8:
		labels["line"+str(i)].visible = not viewing_sheet and (tab!=5 or i<7)
	for id in ["prev","next"]:
		if viewing_sheet and buttons[id].has_focus():
			buttons.person.grab_focus()
		buttons[id].visible = not viewing_sheet
	if viewing_sheet:
		labels.page.text = "Observer knowledge · "+("Neutral employer rankings" if neutral_hiring else "Normal hiring")
		buttons.prev.disabled = true
		buttons.next.disabled = true
	else:
		clear_sheet()

func refresh_market_controls():
	if world.route.next_day>world.last_day and buttons.visit.has_focus():
		buttons.market.grab_focus()
	buttons.visit.disabled = world.route.next_day>world.last_day
	if tab==1:
		labels.page.text = "Observer · "+("Neutral rankings" if neutral_hiring else "Normal hiring")

## Character sheet

func descriptor(value: int, negative: String, positive: String) -> String:
	if value == 0:
		return "Neutral"
	return ["Slightly ","","Very "][absi(value)-1] + (negative if value < 0 else positive)

func clear_sheet():
	for l in sheet_labels:
		l.text = ""

# The row arrays are used only for presentation; no fields are written to world data.

func section(rows: Array, name_text: String):
	rows.append({"text":name_text.to_upper(),"section":true})

func entry(rows: Array, line: String):
	rows.append({"text":line,"section":false})

func person_view():
	show_character_sheet()
	if selected<2:
		return
	var id: int = IDS[selected]
	var h: Dictionary = world.work_history[id]
	var lines := ["WORK · VISIBLE DAYS", "Paid %d · No openings %d" % [h.paid,h.no_offer],
		"Declined all %d · Lost out %d" % [h.declined,h.lost],
		"Longest unpaid stretch: %d days" % world.longest_jobless.get(id,0)]
	for i in lines.size():
		var l: Label = sheet_labels[2*SHEET_ROWS+11+i]
		l.text = lines[i]
		l.add_theme_color_override("font_color",GOLD if i==0 else PALE)

func show_character_sheet():
	var w = world
	var p: Dictionary = w.people[IDS[selected]]
	labels.heading.text = "Character sheet · "+p.name
	var left := []
	section(left,"Identity")
	entry(left,"%s · %s · ID %d" % [p.name,p.role,p.id])
	entry(left,"Intent: "+p.intent)
	entry(left,"Family: "+("Sibling of "+w.people[p.kin].name if p.kin != -1 else "No relatives here"))
	entry(left,"Goal: "+("Save %dc" % p.goal if selected >= 2 else "Keep %d %s in reserve" % [p.goal,"grain" if selected == 0 else "bread"]))
	section(left,"Needs and possessions")
	entry(left,"Coins: %d · Grain: %d · Bread: %d" % [p.coins,p.grain,p.bread])
	entry(left,"Consecutive missed meals: %d" % p.hunger)
	section(left,"Attributes")
	entry(left,"Strength: %d · Charisma: %d" % [p.strength,p.charisma])
	section(left,"Skills")
	entry(left,"Farming: %d · Baking: %d" % [p.skills.Farm,p.skills.Bakery])
	entry(left,"Persuasion: %d" % p.persuasion)

	var middle := []
	section(middle,"Traits")
	entry(middle,"Trust disposition: "+descriptor(p.disposition,"Suspicious","Trusting"))
	entry(middle,"Generosity: "+descriptor(p.generosity,"Selfish","Generous"))
	entry(middle,"Honesty: "+descriptor(p.honesty,"Dishonest","Honest"))
	entry(middle,"Ambition: "+descriptor(p.ambition,"Content","Ambitious"))
	section(middle,"Values · 2/4 is ordinary")
	for name_text in Motivation.VALUES:
		entry(middle,"%s: %d/4" % [name_text,Motivation.value(p,name_text)])
	section(middle,"General activity preferences")
	var nonzero := 0
	for feature in Motivation.FEATURES:
		var amount: int = p.motivation.preferences.get(feature,0)
		if amount != 0:
			entry(middle,"%s: %+d" % [feature,amount])
			nonzero += 1
	if nonzero < Motivation.FEATURES.size():
		entry(middle,"All other preferences neutral." if nonzero else "All preferences neutral.")

	var right := []
	section(right,"Overall activity interests")
	for role in ["Farm","Bakery"]:
		var interest := Motivation.interest(p,role)
		var score: int = interest.score
		entry(right,"%s: %s%s" % [role,INTEREST_NAMES[score+3]," (%+d)" % score if score != 0 else ""])
		entry(right,"  "+interest_basis(interest).replace("limited to","cap"))
	section(right,"Firsthand employment evidence")
	if selected < 2:
		for worker in w.WORKERS:
			var e: Dictionary = w.evidence.get(p.id,{}).get(worker,{})
			entry(right,w.people[worker].name+":")
			entry(right,"  No firsthand comparable work yet" if e.is_empty() else
				"  %d shifts · avg output %.2f · event #%d" % [e.count,float(e.total)/e.count,e.last_event+1])
	else:
		entry(right,"No employer role in this experiment.")
	section(right,"Observer access")
	entry(right,"Private traits and actual skills are")
	entry(right,"visible here; NPCs have limited knowledge.")
	sheet_rows = [left,middle,right]
	for col in 3:
		var rows: Array = sheet_rows[col]
		assert(rows.size() <= SHEET_ROWS)
		for row in SHEET_ROWS:
			var l: Label = sheet_labels[col*SHEET_ROWS+row]
			l.text = rows[row].text if row < rows.size() else ""
			l.add_theme_color_override("font_color",GOLD if row < rows.size() and rows[row].section else PALE)

# Filter only zero-valued contributions. A neutral sum can still have nonzero causes.

func interest_basis(interest: Dictionary) -> String:
	var parts := []
	for component in interest.features.split(", "):
		if not component.ends_with(" +0"):
			parts.append(component)
	if interest.specific != 0:
		parts.append("Specific %+d" % interest.specific)
	var summary := " · ".join(parts) if not parts.is_empty() else "No preference modifiers"
	if interest.general + interest.specific != interest.score:
		summary += " (limited to ±3)"
	return summary

## Decision and agreement views

func decision_view():
	var id: int = IDS[selected]
	var name_text: String = world.people[id].name
	labels.heading.text = "Decisions · "+name_text
	if world.day==1 and world.phase==0:
		detail_lines.append("Follow a resident above. Jobs shows agreements already made during the %d prior days." % world.prior_days)
		detail_lines.append("Step to see staffing needs. Step again to compare offers, then once more to resolve hiring.")
		detail_lines.append("A guaranteed job pays every day. A variable job pays for assigned shifts. A casual job lasts one shift.")
		detail_lines.append("Look for work and pay separately in Jobs after the work phase. Next event pauses on changes to an agreement.")
		detail_lines.append("Market shows stock targets and Linn’s plans. Next visit runs through the next trading day’s sales.")
		return
	labels.heading.text += " · "+world.stamp(world.decision_day)
	for job in JOBS:
		var v: Dictionary = world.vacancies.get(job,{})
		var rate := " · base %dc" % v.wage if not v.is_empty() else ""
		detail_lines.append("%s%s · %s" % [world.workplaces[job].role,rate,world.opening_reason[job]])
	if world.phase==1:
		for good in ["grain","bread"]:
			detail_lines.append(plan_text(good))
		detail_lines.append("Next step compares terms. Held positions are closed to other applicants.")
		return
	if not world.matching.is_empty():
		for worker in world.WORKERS:
			var shift: Dictionary = world.today.get(worker,{})
			var outcome: Dictionary = world.outcomes.get(worker,{})
			var text := "No shift" if shift.is_empty() else "%s · %s" % [shift.role,terms_text(shift)]
			if not outcome.is_empty():
				text += " · %s · received %dc of %dc due" % [outcome.result.replace("_"," "),outcome.paid,outcome.due]
			detail_lines.append(world.people[worker].name+" · "+text)
	var shown := false
	for worker in world.WORKERS:
		for job in world.application.get(worker,{}):
			var a: Dictionary = world.application[worker][job]
			var t: Dictionary = a.terms
			if worker!=id and t.owner!=id:
				continue
			shown = true
			var order: Array = world.rankings[job]
			var rank := order.find(worker)+1
			var result := "declined" if not a.willing else "willing"
			if a.willing and not world.matching.is_empty():
				result = "matched" if world.matching.by_job.get(job,-1)==worker else "unmatched"
			detail_lines.append("%s → %s · %s · %s · %s · %s" % [world.people[t.owner].name,world.people[worker].name,
				t.role,"Direct" if t.targeted else "Public",terms_text(t),result])
			detail_lines.append("%s · %d days’ notice · can wait %d days" % [t.why,t.notice,t.wait])
			var comparison := " · current %.2f · must beat %.2f to switch" % [a.incumbent,a.hurdle] if not a.current.is_empty() and a.path!="side shift" else ""
			detail_lines.append("Worker score %.2f · %s%s" % [a.score,a.reason,comparison])
			detail_lines.append("Expected %.1fc/day × urgency %.1f · work %.0f%% of days · security %.2f · flexibility %.2f" %
				[a.income,a.urgency,a.load*100,a.security,a.flexibility] if t.mode!="Casual" else "Today only · %dc × urgency %.1f" % [t.wage,a.urgency])
			var parts := []
			for k in ["family","social","interest","ambition","rest"]:
				signed_part(parts,k,-a[k] if k=="rest" else a[k])
			detail_lines.append("On workdays · "+" · ".join(parts))
			detail_lines.append("Pay reliability %.0f%% · trust disposition prior %.0f%% · personal trust %+.1f · affection %+.1f" % [a.reliability*100,a.relationship.baseline*100,a.relationship.trust,a.relationship.affection])
			if not a.current.is_empty():
				var old: Dictionary = a.current
				detail_lines.append("Current · %s · %s · expected %.1fc/day · kin %d · affection contribution %+.1f · pay reliability %.0f%% · owed %dc" %
					[old.role,terms_text(old),old.income,old.family,old.social,old.reliability*100,old.debt])
			if rank:
				describe_employer(world.people[t.owner],world.people[worker],world.vacancies[job],rank,world.assessments[job][worker],a)
	if not shown:
		detail_lines.append("No new offer to compare for "+name_text+". Open Jobs for standing terms and history.")
	if not world.matching.is_empty():
		for job in world.matching.affection_changed:
			var alternative: int = world.matching.without_affection.get(job,-1)
			detail_lines.append("%s without affection on the same offers: %s." % [world.workplaces[job].role,world.people[alternative].name if alternative!=-1 else "no match"])
	if world.phase==2:
		detail_lines.append("Next step resolves competing offers. A new employer may have to wait for notice to finish.")
	for proposal in world.matching.get("proposals",[]):
		detail_lines.append("%s → %s · %s" % [world.workplaces[proposal.job].role,world.people[proposal.worker].name,
			"provisionally accepted" if proposal.accepted else "declined for preferred work"])

func signed_part(parts: Array, key: String, number: float):
	if not is_zero_approx(number):
		parts.append("%s %s%.1f" % [key,"+" if number > 0 else "−",absf(number)])

func describe_worker(p: Dictionary, role: String, a: Dictionary):
	var factors := []
	signed_part(factors,"Family",a.family)
	signed_part(factors,"Interest",a.interest)
	signed_part(factors,"Ambition",a.pursuit)
	signed_part(factors,"Rest",-a.rest)
	detail_lines.append("%s: %s · score %.1f = pay %.1f%s" % [role,"willing" if a.willing else "declined",a.score,a.pay," · "+" · ".join(factors) if not factors.is_empty() else ""])
	var urgency := ["1"]
	if not is_zero_approx(a.savings):
		urgency.append("savings %.1f" % a.savings)
	if a.hunger:
		urgency.append("hunger %d" % a.hunger)
	detail_lines.append("Pay ×%.1f = %s · Security %d/4 · Family value %d/4" % [a.urgency," + ".join(urgency),a.security,a.family_value])
	detail_lines.append("Interest: %s%s · %s" % [INTEREST_NAMES[a.interest+3]," (%+d)" % a.interest if a.interest else "",interest_basis(a.interest_detail)])
	detail_lines.append("Claimed %s skill %d (actual %d; observer only)." % [role,a.claim,p.skills[role]])

func describe_employer(owner: Dictionary, applicant: Dictionary, v: Dictionary, rank: int, a: Dictionary, option: Dictionary):
	if a.neutral:
		detail_lines.append("%s · rank %d · neutral score (rotating tie)" % [applicant.name,rank])
	else:
		var e: Dictionary = a.economics
		detail_lines.append("%s · rank %d · score %.2f = practical %.2f + relationship %+.2f" %
			[applicant.name,rank,a.score,e.practical,e.personal])
		detail_lines.append("Expected contribution %.2f/day · value %.2fc · wage cost %.2fc · loss pressure %.2f" % [e.output,e.benefit,e.cost,e.pressure])
		detail_lines.append("Attendance %.0f%% · personal trust %+.1f · affection %+.1f · uncertainty %.2f" %
			[a.reliability*100,a.relationship.trust,a.relationship.affection,e.risk])
	if not is_zero_approx(a.family):
		detail_lines.append("Family value %d/4 · kin preference %.2f" % [Motivation.value(owner,"Family"),a.family])
	var lifting := " · lifting bonus %d" % a.strength if a.strength else ""
	detail_lines.append("Claim %d · credibility %.0f%%%s · uncapped estimate %.2f · capacity %d" %
		[option.claim,a.credibility*100,lifting,a.estimate,v.capacity])
	detail_lines.append("%d comparable past shifts%s" % [a.count,
		" · observed average %.2f · latest event #%d" % [float(a.evidence.total)/a.count,a.evidence.last_event+1] if a.count else " · no firsthand output evidence"])

func terms_text(t: Dictionary) -> String:
	return "%s · %dc %s" % [t.mode,t.wage,"per day" if t.mode=="Guaranteed" else "per shift"]

func jobs_view():
	var id: int = IDS[selected]
	var c: Dictionary = world.contract(id)
	labels.heading.text = "Jobs · "+world.people[id].name
	if c.is_empty():
		detail_lines.append("No continuing agreement.")
	else:
		detail_lines.append("#%d · %s and %s · %s · %s · since %s" % [c.serial,world.people[c.owner].name,
			world.people[c.worker].name,c.role,terms_text(c),world.stamp(c.start)])
		var freq: float = world.frequency[c.job]
		var estimate: Dictionary = world.worker_value(world.people[c.worker],c,freq)
		detail_lines.append("When active · expected %.1fc/day · recent need %.0f%% · %d shifts worked · %d consecutive idle days" %
			[estimate.income,freq*100,c.shifts,c.idle])
		var timing: String = "next review "+world.stamp(c.review)
		if c.end!=null:
			timing = "ends before "+world.stamp(c.end)+" · "+c.leaving
		elif c.resume!=null:
			timing = "unpaid pause until "+world.stamp(c.resume)
		detail_lines.append("%d days’ notice · %s · %s" % [c.notice,timing,c.last_review])
		if world.review_today.has(c.job):
			append_review(world.review_today[c.job])
	for t in world.pending.values():
		if id in [t.owner,t.worker]:
			detail_lines.append("Reserved · %s and %s · %s · %s from %s" % [world.people[t.owner].name,world.people[t.worker].name,t.role,terms_text(t),world.stamp(t.start)])
	var debt := []
	for owner in [11,12]:
		for worker in world.WORKERS:
			var balance: int = world.ledger.balance(owner,worker)
			if balance and id in [owner,worker]:
				debt.append("%s owes %s %dc" % [world.people[owner].name,world.people[worker].name,balance])
	detail_lines.append("Outstanding wages · "+("none" if debt.is_empty() else " · ".join(debt)))
	for worker in world.outcomes:
		var pay: Dictionary = world.outcomes[worker]
		if id in [worker,pay.owner]:
			detail_lines.append("%s · %s · %s · received %dc of %dc due" % [world.stamp(world.decision_day),world.people[worker].name,pay.result.replace("_"," "),pay.paid,pay.due])
	if id in world.WORKERS:
		var h: Dictionary = world.work_history[id]
		detail_lines.append("Visible days · worked %d · received wages %d · guaranteed idle %d · variable idle %d · suspended %d" %
			[h.get("worked",0),h.paid,h.get("guaranteed idle",0),h.get("variable idle",0),h.get("suspended",0)])
		detail_lines.append("No openings %d · refused all %d · lost competition %d · longest stretch without current pay %d days" %
			[h.no_offer,h.declined,h.lost,world.longest_jobless.get(id,0)])
	detail_lines.append("Agreement and payment changes · newest first")
	for i in range(world.changes.size()-1,-1,-1):
		var e: Dictionary = world.events[world.changes[i]]
		if id in e.actors:
			detail_lines.append(world.format_event(e))
			if e.kind=="review":
				append_review(e.facts)

## Market and journal views

func plan_text(good: String) -> String:
	var p: Dictionary = world.plan[good]
	if p.said<0:
		return "%s · target %d = reserve %d + local %d. No previous visit, so no extra stock planned yet." % [good.capitalize(),p.target,p.goal,p.local]
	var basis := "past orders %.1f, Linn said %d (%.0f%% weight)" % [p.orders,p.said,p.weight*100]
	return "%s · target %d = reserve %d + local %d + trade %d · expect %d · markets until visit %d · %s" % [
		good.capitalize(),p.target,p.goal,p.local,p.target-p.goal-p.local,p.estimate,p.days,basis]

func market_view():
	var r = world.route
	var c: Dictionary = r.cart
	labels.heading.text = "Linn’s route · "+("visits complete" if r.next_day>world.last_day else "next stop "+world.stamp(r.next_day))
	detail_lines.append("Cart · %d / %d units · %d grain · %d bread · %dc   |   Hamlet prices · grain %dc · bread %dc" %
		[economy.capacity-r.room(),economy.capacity,c.grain,c.bread,c.coins,economy.grain_price,economy.loaf_price])
	detail_lines.append("Linn hopes to buy about %d grain and %d bread next time. These quantities can change." %
		[r.intention.grain,r.intention.bread] if not r.intention.is_empty() else "First visit pending. Neither shopkeeper has heard a purchase estimate yet.")
	if world.plan.is_empty():
		detail_lines.append("Step through dawn to see each shopkeeper’s plan.")
	else:
		detail_lines.append("Plans at dawn · "+world.stamp(world.decision_day))
		for good in ["grain","bread"]:
			detail_lines.append(plan_text(good))
	if world.last_visit.is_empty():
		detail_lines.append("Next visit advances through all intervening phases, then pauses after the market.")
		return
	detail_lines.append("Last visit · "+world.stamp(world.last_visit.grain.day)+"   |   Previous intention → local forecast → affordable order → actual purchase")
	for good in ["grain","bread"]:
		var s: Dictionary = world.last_visit[good]
		detail_lines.append("%s · %s → %s → %d → %d   |   Sold locally %d · imported %d · owner kept %d · %s" %
			[good.capitalize(),str(s.said) if s.said>=0 else "—",str(s.estimate) if s.said>=0 else "—",s.wanted,s.out,s.home,s.imported,s.left,s.why])
	for good in ["grain","bread"]:
		var s: Dictionary = world.last_visit[good]
		var o: Dictionary = r.offers[good]
		var owner = world.people[11 if good=="grain" else 12]
		detail_lines.append("%s · %s   |   Away demand %d · Linn sold %d away · brought %d for local sale" %
			[good.capitalize(),owner.name,o.market,o.sold,s.incoming])
		var order := "Linn sought %d at %dc, could take %d after cart and cash limits." % [s.requested,s.bid,s.wanted] if s.requested else "No bid from Linn."
		detail_lines.append("Owner had %d · local requests %d · %s" % [s.available,s.local,order])
		detail_lines.append("Export incentive %.2f (premium, ambition, cash pressure) vs local priority %.2f (generosity, security). Protect %d from export." %
			[s.incentive,s.priority,s.keep] if s.wanted>0 else "No export competition. "+s.why.capitalize()+".")
	detail_lines.append("Hamlet trade since generation · net %dc · %d grain · %d bread. Includes prior days." %
		[world.net_cash,world.net_units.grain,world.net_units.bread])
	detail_lines.append("Journal records sales, external transfers and the announcements made at each departure.")

func journal_view():
	var w = world
	labels.heading.text = "Events · newest first"
	for i in range(w.events.size()-1-detail_page*8,maxi(-1,w.events.size()-1-(detail_page+1)*8),-1):
		var e: Dictionary = w.events[i]
		var line := "#%d   %s" % [e.id+1,w.format_event(e)]
		# A historical hire keeps the ranking at that moment, not today's estimate.
		if e.kind == "hire" and e.facts.ranked.size() > 0:
			var reasons := []
			for worker in e.facts.ranked:
				reasons.append("%s %.2f" % [w.people[worker].name,e.facts.assessments[worker].score])
			line += " Ranked: "+", ".join(reasons)
		detail_lines.append(line)

func append_review(f: Dictionary):
	detail_lines.append("Employer · expected %.2fc output − %.2fc wages · practical %.2f · personal %+.2f · score %.2f vs %.2f" %
		[f.owner.benefit,f.owner.cost,f.owner.practical,f.owner.personal,f.owner.score,f.owner_floor])
	detail_lines.append("Worker · expected %.2fc/day of %.2fc promised · affection %+.2f · score %.2f vs %.2f · owed %dc" %
		[f.worker.income,f.worker.promised,f.worker.social,f.worker.score,f.worker_floor,f.debt])
	if not f.proposal.is_empty():
		detail_lines.append("Alternative %s %dc · employer %.2f · worker %.2f · concession %.2f" %
			[f.proposal.terms,f.proposal.wage,f.proposal.owner,f.proposal.worker,f.proposal.concession])

## Relationship comparison. The observer may follow an unnamed impression without revealing a name.
func refresh_relationship_controls():
	for i in 3:
		var b: Button = buttons["relation"+str(i)]
		b.visible = tab==5 and i<relation_targets.size()
		if not b.visible and b.has_focus():
			buttons.relationships.grab_focus()
	buttons.follow_relation.visible = tab==5 and relation_target!=-1
	if not buttons.follow_relation.visible and buttons.follow_relation.has_focus():
		buttons.relationships.grab_focus()

func select_relation(index: int):
	if index<relation_targets.size():
		relation_target = relation_targets[index].id
		detail_page = 0
		running = false
		refresh()

func follow_relation():
	if relation_target!=-1:
		follow(IDS.find(relation_target))

func relation_label(n: float, low: String, high: String) -> String:
	if absf(n)<10.0: return "Neutral"
	if absf(n)>=65.0: return "Very "+(high if n>0 else low)
	if absf(n)>=30.0: return high if n>0 else low
	return "Slightly "+(high if n>0 else low)

func relationships_view():
	var id: int = IDS[selected]
	var p: Dictionary = world.people[id]
	labels.heading.text = "Relationships · "+p.name
	relation_targets.clear()
	for target in IDS:
		if target==id:
			continue
		var r: Dictionary = world.social.relation(id,target)
		var i: Dictionary = world.social.impression(id,target,world.day)
		if not r.is_empty():
			relation_targets.append({"id":target,"label":world.social.descriptor(r,world.people[target]),"kind":"Known"})
		elif not i.is_empty():
			relation_targets.append({"id":target,"label":i.description,"kind":"Noticed"})
	relation_targets.sort_custom(func(a,b): return a.kind<b.kind or (a.kind==b.kind and a.id<b.id))
	var valid := false
	for item in relation_targets:
		if item.id==relation_target:
			valid = true
	if not valid:
		relation_target = relation_targets[0].id if not relation_targets.is_empty() else -1
	for i in relation_targets.size():
		var b: Button = buttons["relation"+str(i)]
		var item: Dictionary = relation_targets[i]
		b.text = item.kind+" · "+item.label
		b.add_theme_stylebox_override("normal",style(Color("345957"),MINT) if item.id==relation_target else style(PANEL))
	if relation_target==-1:
		detail_lines.append("No established relationships or recent impressions.")
		detail_lines.append("Considering a vacancy does not create contact. Actual encounters can establish acquaintance.")
		return
	var t: Dictionary = world.people[relation_target]
	var r: Dictionary = world.social.relation(id,t.id)
	var imp: Dictionary = world.social.impression(id,t.id,world.day)
	var label_text: String = world.social.descriptor(r,t) if not r.is_empty() else imp.description
	var reverse: Dictionary = world.social.relation(t.id,id)
	var other: Dictionary = world.social.impression(t.id,id,world.day)
	detail_lines.append("%s's perspective → %s    |    %s's perspective → %s" % [p.name,label_text,label_text,world.social.descriptor(reverse,p) if not reverse.is_empty() else other.get("description","Stranger")])
	append_pair(r,reverse,imp,other)
	detail_lines.append("Recent causes · %s's view" % p.name)
	append_causes(r,imp,r.get("name_known",false))
	detail_lines.append("Recent causes · other person's view")
	append_causes(reverse,other,r.get("name_known",false))

func append_pair(a: Dictionary,b: Dictionary,ai: Dictionary,bi: Dictionary):
	var values := []
	for r in [a,b]:
		if r.is_empty():
			values.append(["No relationship","No relationship","Not acquainted"])
		else:
			var like: float = world.social.affection(r)
			var trust_value: float = world.social.trust(r)
			var familiar: float = r.familiarity
			values.append([relation_label(like,"Cold","Warm")+" (%+.1f)" % like,
				("No reliability evidence" if r.evidence.is_empty() else relation_label(trust_value,"Distrustful","Trusting")+" (%+.1f)" % trust_value),
				("Very familiar" if familiar>=75 else ("Familiar" if familiar>=35 else "Acquainted"))+" (%.1f)" % familiar])
	for i in 3:
		detail_lines.append("%s   |   %s    ↔    %s" % [["Affection","Trust","Familiarity"][i],values[0][i],values[1][i]])
	if not ai.is_empty() or not bi.is_empty():
		detail_lines.append("Temporary impressions expire · %s | %s" % [world.stamp(ai.expires) if not ai.is_empty() else "—",world.stamp(bi.expires) if not bi.is_empty() else "—"])
	detail_lines.append("Trust reflects observed commitments. Personal disposition and job-specific evidence contribute separately to predictions.")

func append_causes(r: Dictionary,i: Dictionary, named: bool):
	if r.is_empty():
		if not i.is_empty():
			# No names from omniscient event text in the anonymous impression list.
			detail_lines.append("Noticed · "+world.stamp(world.events[i.last_event].day)+" · "+i.description)
		else:
			detail_lines.append("No retained personal evidence.")
		return
	for index in range(r.recent.size()-1,-1,-1):
		var c: Dictionary = r.recent[index]
		var e: Dictionary = world.events[c.event]
		var cause: String = e.kind+" · "+c.kind if not named or not r.name_known else String(world.format_event(e)).get_slice("   ",1)
		if not named and e.kind=="sale":
			cause = "Sale · %d %s at %dc/unit" % [e.facts.quantity,e.facts.good,e.facts.price]
		detail_lines.append("#%d · %s · %s · affection %+.1f, trust %+.1f, familiarity %+.1f" %
			[c.event+1,world.stamp(e.day),cause,c.delta.x,c.delta.y,c.delta.z])
