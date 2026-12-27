extends "res://o2b12/observer.gd"
const EmploymentWorld = preload("hamlet.gd")
const Policy = preload("terms.gd")
@export var employment: Policy = Policy.new()

func create_world():
	return EmploymentWorld.new(current_seed,neutral_hiring,observation_days,history_days,economy,employment)

func build():
	super.build()
	button("jobs","Jobs",Rect2(467,222,100,50),open_tab.bind(4))
	buttons.jobs.add_theme_font_size_override("font_size",text_pixels)
	for i in 4:
		var b: Button = buttons[["decision","person","journal","market"][i]]
		b.position.x = 43+i*106
		b.size.x = 100

func refresh():
	super.refresh()
	labels.title.text = world.village+" · O2b.1.3"

func terms_text(t: Dictionary) -> String:
	return "%s · %dc %s" % [t.mode,t.wage,"per day" if t.mode=="Guaranteed" else "per shift"]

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
			for k in ["family","interest","ambition","rest"]:
				signed_part(parts,k,-a[k] if k=="rest" else a[k])
			detail_lines.append("On workdays · "+" · ".join(parts))
			if not a.current.is_empty():
				var old: Dictionary = a.current
				detail_lines.append("Current · %s · %s · expected %.1fc/day · family %d · interest %d · outstanding %dc" %
					[old.role,terms_text(old),old.income,old.family,old.interest,old.debt])
			if rank:
				describe_employer(world.people[t.owner],world.people[worker],world.vacancies[job],rank,world.assessments[job][worker],a)
	if not shown:
		detail_lines.append("No new offer to compare for "+name_text+". Open Jobs for standing terms and history.")
	if world.phase==2:
		detail_lines.append("Next step resolves competing offers. A new employer may have to wait for notice to finish.")
	for proposal in world.matching.get("proposals",[]):
		detail_lines.append("%s → %s · %s" % [world.workplaces[proposal.job].role,world.people[proposal.worker].name,
			"provisionally accepted" if proposal.accepted else "declined for preferred work"])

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
		var estimate: Dictionary = employment.value(world.people[c.worker],c,freq)
		detail_lines.append("When active · expected %.1fc/day · recent need %.0f%% · %d shifts worked · %d consecutive idle days" %
			[estimate.income,freq*100,c.shifts,c.idle])
		var timing: String = "next review "+world.stamp(c.review)
		if c.end!=null:
			timing = "ends before "+world.stamp(c.end)+" · "+c.leaving
		elif c.resume!=null:
			timing = "unpaid pause until "+world.stamp(c.resume)
		detail_lines.append("%d days’ notice · %s · %s" % [c.notice,timing,c.last_review])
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
