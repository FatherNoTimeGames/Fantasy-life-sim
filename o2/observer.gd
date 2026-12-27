extends "res://observer.gd"
## Reuse O1's controls, typography, focus and stepping; never call its simulation logic.
const HiringModel = preload("hamlet.gd")
const Motivation = preload("motivations.gd")
const IDS = [11,12,21,22]
const JOBS = [101,102]
@export var neutral_hiring := false
@export var individual_motivations := false
@export_range(0, 60) var history_days := 2
@export_range(1, 90) var observation_days := 7
var tab := 0
var detail_page := 0
var detail_lines: Array[String] = []
var page_count := 1

func build():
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

func reset():
	running = false
	elapsed = 0
	page = 0
	detail_page = 0
	tick = 0
	world = create_world()
	refresh()

func create_world():
	return HiringModel.new(current_seed,neutral_hiring,observation_days,individual_motivations,history_days)

func next_event():
	running = false
	elapsed = 0
	tick += world.advance_to_significant()
	tab = 2
	detail_page = 0
	refresh()

func new_seed():
	current_seed = 1 + posmod(current_seed - 1 + 7919,999999)
	reset()

func follow(i: int):
	selected = i
	detail_page = 0
	refresh()

func open_tab(i: int):
	tab = i
	detail_page = 0
	running = false
	refresh()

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

func prev_detail():
	running = false
	detail_page = maxi(0,detail_page-1)
	refresh()

func next_detail():
	running = false
	detail_page = mini(detail_page+1,page_count-1)
	refresh()

func step():
	detail_page = 0
	super.step()

func descriptor(value: int, negative: String, positive: String) -> String:
	if value == 0:
		return "Neutral"
	return ["Slightly ","","Very "][absi(value)-1] + (negative if value < 0 else positive)

func refresh():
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
	for i in tabs.size():
		buttons[tabs[i]].add_theme_stylebox_override("normal",style(Color("345957"),MINT) if tab == i else style(PANEL))
	detail_lines.clear()
	match tab:
		0: decision_view()
		1: person_view()
		2: pass
		3: market_view()
		4: jobs_view()
	page_count = maxi(1,ceili((w.events.size() if tab == 2 else detail_lines.size())/8.0))
	if tab == 2:
		detail_page = clampi(detail_page,0,page_count-1)
		journal_view()
	var pages := page_count
	detail_page = clampi(detail_page,0,pages-1)
	for i in 8:
		var index := i if tab == 2 else detail_page*8+i
		labels["line"+str(i)].text = detail_lines[index] if index < detail_lines.size() else ""
	labels.page.text = "Page %d / %d   ·   %s" % [detail_page+1,pages,"Neutral employer rankings" if neutral_hiring else "Normal hiring"]
	if detail_page == 0 and buttons.prev.has_focus():
		buttons.decision.grab_focus()
	if detail_page == pages-1 and buttons.next.has_focus():
		buttons.decision.grab_focus()
	buttons.prev.disabled = detail_page == 0
	buttons.next.disabled = detail_page == pages-1

func jobs_view():
	pass

func market_view():
	pass

func decision_view():
	var w = world
	var id: int = IDS[selected]
	labels.heading.text = "Hiring · " + w.people[id].name + (" · "+w.stamp(w.decision_day) if w.decision_day >= 0 else "")
	if w.day == 1 and w.phase == 0:
		detail_lines.append("Four residents. Two owners can each post one shift; both laborers can apply.")
		detail_lines.append("Step to see vacancies, then step for applications and employer rankings.")
		detail_lines.append("Predict the outcome before stepping into hiring. Select any resident to see their viewpoint.")
		detail_lines.append("Each loaf costs 6c, grain 3c. Work is paid only once, when complete.")
		detail_lines.append("Journal contains %d simulated prior days." % w.prior_days)
		return
	for job in JOBS:
		var v: Dictionary = w.vacancies.get(job,{})
		var place: Dictionary = w.workplaces[job]
		detail_lines.append("%s · %s — %s" % [place.role,"%dc" % v.wage if not v.is_empty() else "No shift",w.opening_reason.get(job,"not posted")])
	if w.phase == 1:
		detail_lines.append("Next: workers apply independently, then employers assess willing applicants.")
		return
	if not w.matching.is_empty():
		var summary := []
		for job in JOBS:
			var hired: int = w.matching.by_job.get(job,-1)
			summary.append("%s: %s" % [w.workplaces[job].role,w.people[hired].name if hired != -1 else "owner alone"])
		detail_lines.append("Result · "+"  /  ".join(summary))
	if id in w.WORKERS:
		var p: Dictionary = w.people[id]
		for job in JOBS:
			var a: Dictionary = w.application.get(id,{}).get(job,{})
			if a.is_empty():
				continue
			var role: String = w.workplaces[job].role
			describe_worker(p,role,a)
		var pref: Array = w.preferences.get(id,[])
		var names := []
		for job in pref:
			names.append(w.workplaces[job].role)
		detail_lines.append("Preference: "+(" > ".join(names) if not names.is_empty() else "Stay unemployed today"))
	else:
		var job: int = JOBS[selected]
		var v: Dictionary = w.vacancies.get(job,{})
		if not v.is_empty():
			var order: Array = w.rankings.get(job,[])
			if order.is_empty():
				detail_lines.append("No willing applicants.")
			for worker in order:
				var a: Dictionary = w.assessments[job][worker]
				var option: Dictionary = w.application[worker][job]
				describe_employer(w.people[id],w.people[worker],v,order.find(worker)+1,a,option)
	if w.phase == 2:
		detail_lines.append("Next: employers propose in rank order; a worker may keep their preferred shift. Rejected owners try again.")
		return
	if w.matching.is_empty():
		return
	for p in w.matching.proposals:
		detail_lines.append("%s → %s · %s" % [w.workplaces[p.job].role,w.people[p.worker].name,
			("replaced "+w.workplaces[p.prior].role if p.prior != -1 else "accepted") if p.accepted else "rejected for "+w.workplaces[p.prior].role])

func describe_worker(p: Dictionary, role: String, a: Dictionary):
	if individual_motivations:
		detail_lines.append("%s: %s · score %+.1f = pay %.1f + family %d + interest %+d + ambition %d − rest %d" %
			[role,"willing" if a.willing else "declined",a.score,a.pay,a.family,a.interest,a.pursuit,a.rest])
		detail_lines.append("Pay ×%.1f = 1 + savings %.1f (security %d/4) + hunger %d. Family value %d/4." %
			[a.urgency,a.savings,a.security,a.hunger,a.family_value])
		detail_lines.append("Interest %+d · %s · specific interest %+d" % [a.interest,a.interest_detail.features,a.interest_detail.specific])
	else:
		detail_lines.append("%s: %s · score %+d = pay %d (×%d) + family %d + skill interest %+d + ambition %d − rest %d" %
		[role,"willing" if a.willing else "declined",a.score,a.pay,a.urgency,a.family,a.interest,a.pursuit,a.rest])
	detail_lines.append("Claimed %s skill %d (actual %d; observer only)." % [role,a.claim,p.skills[role]])

func describe_employer(owner: Dictionary, applicant: Dictionary, v: Dictionary, rank: int, a: Dictionary, option: Dictionary):
	detail_lines.append("%s · rank %d · score %.2f = expected %.2f × 3 − uncertainty %.2f + kin %.2f" %
		[applicant.name,rank,a.score,a.expected,a.risk,a.family] if not a.neutral else
		"%s · rank %d · neutral score (rotating tie)" % [applicant.name,rank])
	if individual_motivations:
		detail_lines.append("Family value %d/4 · kin preference %.2f" % [Motivation.value(owner,"Family"),a.family])
	detail_lines.append("Claim %d · credibility %.0f%% · lifting bonus %d · uncapped estimate %.2f · capacity %d" %
		[option.claim,a.credibility*100,a.strength,a.estimate,v.capacity])
	detail_lines.append("%d comparable past shifts%s" % [a.count,
		" · observed average %.2f · latest event #%d" % [float(a.evidence.total)/a.count,a.evidence.last_event+1] if a.count else " · no firsthand output evidence"])

func person_view():
	var w = world
	var p: Dictionary = w.people[IDS[selected]]
	labels.heading.text = "Following " + p.name
	detail_lines.append("%s · %s" % [p.role,p.intent])
	detail_lines.append("Goal: "+("Save %dc" % p.goal if selected >= 2 else "Keep %d %s in reserve" % [p.goal,"grain" if selected == 0 else "bread"]))
	detail_lines.append("Family: "+("Sibling of "+w.people[p.kin].name if p.kin != -1 else "No relatives here"))
	if individual_motivations:
		detail_lines.append("Values · Family %d/4 · Security %d/4 (2 = ordinary)" % [Motivation.value(p,"Family"),Motivation.value(p,"Security")])
		for role in ["Farm","Bakery"]:
			var interest := Motivation.interest(p,role)
			detail_lines.append("%s interest %s (%+d) · %s · specific %+d" % [role,["Strong aversion","Aversion","Dislikes","Neutral","Likes","Enjoys","Passionate"][interest.score+3],interest.score,interest.features,interest.specific])
	detail_lines.append("Traits: %s · %s" % [descriptor(p.disposition,"Suspicious","Trusting"),descriptor(p.generosity,"Selfish","Generous")])
	detail_lines.append("Traits: %s · %s" % [descriptor(p.honesty,"Dishonest","Honest"),descriptor(p.ambition,"Content","Ambitious")])
	detail_lines.append("Strength %d · Charisma %d · Persuasion %d" % [p.strength,p.charisma,p.persuasion])
	detail_lines.append("Farm skill %d · Bakery skill %d · %d consecutive missed meals" % [p.skills.Farm,p.skills.Bakery,p.hunger])
	detail_lines.append("Private traits and actual skills are visible to the observer, not other NPCs.")
	if selected < 2:
		for worker in w.WORKERS:
			var e: Dictionary = w.evidence.get(p.id,{}).get(worker,{})
			detail_lines.append("%s: %s" % [w.people[worker].name,"No firsthand comparable work yet" if e.is_empty() else
				"%d comparable shifts, average %.2f output, latest event #%d" % [e.count,float(e.total)/e.count,e.last_event+1]])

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
