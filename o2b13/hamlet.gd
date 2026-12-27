extends "res://o2b12/hamlet.gd"
const Terms = preload("terms.gd")
const Payroll = preload("payroll.gd")
const JOBS = [101,102]
var rules: Terms
var ledger := Payroll.new()
var active := {} # workplace -> current agreement
var pending := {} # future job reserved during notice
var frequency := {101:0.5,102:0.5}
var need := {}
var today := {}
var changes := []
var outcomes := {}
var serial := 0
var payments := {}

func _init(seed_value: int, neutral := false, visible_days := 7, history_days := 2, settings = null, policy = null):
	rules = policy if policy!=null else Terms.new()
	super(seed_value,neutral,visible_days,history_days,settings)

func contract(id: int) -> Dictionary:
	for c in active.values():
		if id==c.worker or id==c.owner:
			return c
	return {}

func change(c: Dictionary, action: String, why: String):
	changes.append(events.size())
	record("agreement",[c.owner,c.worker],"#%d · %s and %s · %s · %s" %
		[c.serial,people[c.owner].name,people[c.worker].name,action,why],
		{"action":action,"reason":why,"terms":c.duplicate(true),"days":day-c.start})

func start(t: Dictionary):
	assert(not active.has(t.job) and contract(t.worker).is_empty())
	serial += 1
	var c := t.duplicate(true)
	c.merge({"serial":serial,"start":day,"end":null,"resume":null,"idle":0,"poor":0,
		"shifts":0,"paused_since_pay":false,"review":day+rules.review_days,"last_review":"New agreement"})
	active[c.job] = c
	change(c,"started","%s at %dc · %s" % [c.mode,c.wage,c.why])

func end(c: Dictionary, kind: String, why: String):
	change(c,kind,why)
	active.erase(c.job)

func give_notice(c: Dictionary, why: String):
	c.end = day+c.notice
	c.leaving = why
	change(c,"notice","%s · ends before %s" % [why,stamp(c.end)])

func post_offers():
	today.clear()
	outcomes.clear()
	for job in JOBS:
		var owner: Dictionary = people[workplaces[job].owner]
		for id in WORKERS:
			var paid := ledger.repay(owner,people[id],cfg.loaf_price)
			if paid>0:
				changes.append(events.size())
				record("repayment",[owner.id,id],"%s repaid %dc to %s. Still due %dc." %
					[owner.name,paid,people[id].name,ledger.balance(owner.id,id)],{"amount":paid})
		if active.has(job):
			var c: Dictionary = active[job]
			if c.end!=null and c.end<=day:
				end(c,"notice completed",c.leaving)
			elif c.resume!=null and c.resume<=day:
				c.resume = null
				change(c,"resumed","agreed pause ended")
	for job in pending.keys():
		if pending[job].start<=day:
			start(pending[job])
			pending.erase(job)
	super.post_offers()

# Use the same stock and demand calculations as the trade observer. Reserve
# incumbent work before publishing the remaining openings.
func publish_openings():
	need = vacancies.duplicate(true)
	for job in JOBS:
		var p: Dictionary = plan[workplaces[job].good]
		var busy := need.has(job)
		frequency[job] = lerpf(frequency[job],float(busy),0.25)
		if active.has(job):
			review(active[job],busy)
		if active.has(job) or pending.has(job):
			vacancies.erase(job)
			p.open = false
			var status: String = "reserved for "+stamp(pending[job].start) if pending.has(job) else "position held by "+people[active[job].worker].name
			opening_reason[job] = status+" · "+opening_reason[job]
	super.publish_openings()
	for c in active.values():
		var working := scheduled(c)
		people[c.worker].intent = "Due at "+c.role if working else idle_reason(c)
		people[c.owner].intent = "Expecting "+people[c.worker].name if working else "Working alone"

func scheduled(c: Dictionary) -> bool:
	return c.resume==null and need.has(c.job)

func idle_reason(c: Dictionary) -> String:
	if c.resume!=null:
		return "Suspended by agreement"
	return "Guaranteed day off" if c.mode=="Guaranteed" else "No assigned shift"

func review(c: Dictionary, busy: bool):
	if c.end!=null or c.resume!=null or day==c.start:
		return
	var owner: Dictionary = people[c.owner]
	var w: Dictionary = people[c.worker]
	var debt := ledger.balance(c.owner,c.worker)
	var short_pay: bool = c.mode=="Guaranteed" and owner.coins<c.wage
	var quiet: bool = c.idle>=rules.quiet_days and not busy
	var poor: bool = c.poor>=rules.poor_shifts
	var urgent: bool = w.hunger>=2 and c.idle>0 and c.mode=="Variable"
	if day<c.review and not (short_pay or quiet or poor or urgent or debt>0):
		return
	c.review = day+rules.review_days
	var support: int = w.disposition + (Motivation.value(w,"Family") if w.kin==owner.id else 0)
	var reason := "routine review"
	if debt>0 or short_pay:
		reason = "payroll shortfall"
	elif poor:
		reason = "repeated low output"
	elif quiet:
		reason = "sustained low demand"
	elif urgent:
		reason = "worker needs income"
	c.last_review = stamp(day)+" · "+reason
	var leave: bool = (debt>0 and (support<1 or w.hunger>0 or debt>=2*c.wage)) or (urgent and not busy)
	var dismiss: bool = poor or (quiet and (c.mode=="Guaranteed" or c.idle>=rules.quiet_days*2))
	if leave or dismiss:
		var cause: String = ("worker leaves · " if leave else "employer ends job · ")+reason
		if c.notice==0:
			end(c,"agreed ending",cause)
		elif (not busy and (leave or w.coins>=w.goal)) or (debt>0 and owner.coins<c.wage):
			end(c,"mutual release",cause)
		elif dismiss and owner.honesty<0 and owner.coins<c.wage:
			end(c,"breach",cause)
		else:
			give_notice(c,cause)
	elif (short_pay or debt>0) and not c.paused_since_pay and support>=1 and w.coins>=cfg.loaf_price and not busy:
		# Owner needs relief, worker has a buffer and is prepared to wait.
		c.resume = day+rules.pause_days
		c.paused_since_pay = true
		var proposer: String = w.name if debt>0 else owner.name
		change(c,"suspended",proposer+" requested unpaid pause until "+stamp(c.resume)+" · both agreed")
	elif c.mode=="Guaranteed" and (short_pay or debt>0 or (c.idle>=2 and not busy)) and owner.coins<c.wage*rules.payroll_days and w.ambition>0 and w.coins>=w.goal:
		c.mode = "Variable"
		c.wage += 1
		change(c,"revised","owner proposed fewer paid days, worker accepted %dc per shift" % c.wage)
	elif c.mode=="Variable" and busy and frequency[c.job]>=rules.steady_need and owner.coins>=c.wage*rules.payroll_days and c.shifts>=2 and Motivation.value(w,"Security")>=2:
		c.mode = "Guaranteed"
		change(c,"revised","worker values security · steady work and reserves allow guaranteed %dc/day" % c.wage)
	else:
		record("review",[c.owner,c.worker],"#%d · %s · terms retained after %s." % [c.serial,c.role,reason])

func apply():
	var candidates := {}
	for job in vacancies:
		candidates[job] = {}
		assessments[job] = {}
	for id in WORKERS:
		var w: Dictionary = people[id]
		var c := contract(id)
		var scores := {}
		application[id] = {}
		for job in vacancies:
			var v: Dictionary = vacancies[job]
			var owner: Dictionary = people[v.owner]
			var past: Dictionary = evidence.get(owner.id,{}).get(id,{})
			var target: bool = not c.is_empty() and (not past.is_empty() or owner.kin==id or owner.ambition>=2)
			var free: bool = not c.is_empty() and not scheduled(c) and (c.mode=="Variable" or c.resume!=null)
			var looking: bool = c.is_empty() or free or w.hunger>0 or w.coins<w.goal or c.review==day+rules.review_days
			if not c.is_empty() and ((c.end!=null and not free) or not (target or looking)):
				continue
			var observed := {"id":id,"claim":Hiring.claim(w,v.role),"strength":w.strength,"charisma":w.charisma,"persuasion":w.persuasion}
			var a := Hiring.assessment(owner,observed,v,past,neutral_hiring)
			var offer := rules.offer(owner,v,a,frequency[job],target)
			offer.worker = id
			offer.claim = observed.claim
			var result := consider(w,c,offer,free)
			application[id][job] = result
			assessments[job][id] = a
			if result.willing:
				scores[job] = result.score
				candidates[job][id] = a.score
			record("terms",[owner.id,id],"%s → %s · %s %dc %s · %s" %
				[owner.name,w.name,offer.mode,offer.wage,"(direct)" if target else "(open)",result.reason],result.duplicate(true))
		preferences[id] = Hiring.ranked(scores.keys(),scores,day)
		if c.is_empty():
			w.intent = "Seeking work" if not scores.is_empty() else "No applications"
	for job in vacancies:
		rankings[job] = Hiring.ranked(candidates[job].keys(),candidates[job],day)
		if day>0 and rankings[job].size()>1:
			stats.contested += 1

func consider(w: Dictionary, c: Dictionary, offer: Dictionary, free: bool) -> Dictionary:
	var estimate := rules.value(w,offer,offer.frequency)
	var path := "new hire"
	var hurdle := 0.0
	var incumbent := 0.0
	var current := {}
	if not c.is_empty():
		current = rules.value(w,c,frequency[c.job])
		current.role = c.role
		current.mode = c.mode
		current.wage = c.wage
		incumbent = current.score
		var debt := ledger.balance(c.owner,w.id)
		current.debt = debt
		hurdle = incumbent + rules.switching_cost - minf(debt, c.wage)
		path = rules.departure(c,w,people[c.owner],scheduled(c),offer.wait,debt)
		if c.end!=null or c.resume!=null or offer.mode=="Casual" or estimate.score<=hurdle or path=="cannot start in time":
			if free:
				offer.mode = "Casual"
				offer.notice = 0
				offer.wage = vacancies[offer.job].wage
				offer.why = "one free day"
				estimate = rules.value(w,offer,1.0)
				path = "side shift"
				hurdle = 0.0
			elif c.end!=null or c.resume!=null or offer.mode=="Casual":
				path = "already committed"
	var willing: bool = estimate.score>maxf(0.0,hurdle) and path not in ["already committed","cannot start in time"]
	var reason := path
	if not willing and path not in ["already committed","cannot start in time"]:
		reason = "keep current job" if not current.is_empty() and path!="side shift" else "prefer rest"
	estimate.merge({"terms":offer,"willing":willing,"claim":offer.claim,"reason":reason,"path":path,"hurdle":hurdle,"incumbent":incumbent,"current":current})
	return estimate

func choose():
	matching = Hiring.match_shifts(vacancies.keys(),rankings,preferences)
	for proposal in matching.proposals:
		var v: Dictionary = vacancies[proposal.job]
		var worker: Dictionary = people[proposal.worker]
		var response := "accepted" if proposal.accepted else "declined"
		if proposal.prior!=-1:
			response += " · also offered "+workplaces[proposal.prior].role
			if day>0:
				stats.fallback += 1
		note("proposal",[v.owner,worker.id],[people[v.owner].name,worker.name,response],proposal.duplicate())
	for job in matching.by_job:
		var id: int = matching.by_job[job]
		var a: Dictionary = application[id][job]
		var t: Dictionary = a.terms
		var old := contract(id)
		if t.mode=="Casual":
			schedule(t)
		elif not old.is_empty() and a.path=="notice":
			give_notice(old,"accepted "+t.role)
			pending[job] = t.duplicate(true)
			pending[job].start = old.end
			changes.append(events.size())
			record("reserved",[t.owner,id],"%s will start at %s on %s after notice." % [people[id].name,t.role,stamp(old.end)])
		else:
			if not old.is_empty():
				end(old,a.path,"accepted "+t.role)
			start(t)
	for job in JOBS:
		var owner: Dictionary = people[workplaces[job].owner]
		if active.has(job) and scheduled(active[job]):
			schedule(active[job])
		var id: int = commitments.get(job,{}).get("worker",-1)
		owner.intent = "Working with "+people[id].name if id!=-1 else "Working alone"
		note("hire",[owner.id,id] if id!=-1 else [owner.id],[owner.name,owner.intent],
			{"job":job,"worker":id,"ranked":rankings.get(job,[]).duplicate(),"assessments":assessments.get(job,{}).duplicate(true)})
	for id in WORKERS:
		if not today.has(id):
			var c := contract(id)
			if not c.is_empty():
				people[id].intent = idle_reason(c)
			else:
				people[id].intent = "No vacancy" if vacancies.is_empty() else ("Declined work" if preferences[id].is_empty() else "Lost competition")

func schedule(t: Dictionary):
	var v: Dictionary = need[t.job]
	assert(not today.has(t.worker) and not commitments.has(t.job))
	var paid := mini(t.wage,people[t.owner].coins)
	commitments[t.job] = {"worker":t.worker,"owner":t.owner,"wage":paid,"capacity":v.capacity,"base":v.base,
		"claim":t.claim,"bonus":cfg.shift_bonus}
	today[t.worker] = t
	people[t.worker].intent = "Working at "+t.role

func finish_work():
	for id in WORKERS:
		var c := contract(id)
		var working := today.has(id)
		var paid := 0
		var due := 0
		var result := ""
		if not c.is_empty():
			if scheduled(c):
				c.idle = 0
				c.shifts += 1
				var output: Dictionary = evidence.get(c.owner,{}).get(id,{})
				if not output.is_empty() and events[output.last_event].day==day:
					c.poor = c.poor+1 if events[output.last_event].facts.actual<cfg.shift_bonus+2 else 0
			elif c.resume==null:
				c.idle += 1
		if working:
			var t: Dictionary = today[id]
			due = t.wage
			paid = payments[id]
			result = "worked"
			if day>0:
				stats.repeat += int(last_job.get(id,-1)==t.job)
				last_job[id] = t.job
		elif not c.is_empty():
			if c.resume!=null:
				result = "suspended"
			elif c.mode=="Guaranteed":
				result = "guaranteed idle"
				due = c.wage
				paid = mini(due,people[c.owner].coins)
				people[c.owner].coins -= paid
				people[id].coins += paid
				if paid>0:
					paid_today[id] = c.job
			else:
				result = "variable idle"
		else:
			result = "no_offer" if vacancies.is_empty() else ("declined" if preferences[id].is_empty() else "lost")
		var owner_id: int = today[id].owner if working else c.get("owner",-1)
		if due>0:
			if not c.is_empty() and c.owner==owner_id and paid==due:
				c.paused_since_pay = false
			ledger.accrue(owner_id,id,due,paid)
			if paid<due:
				changes.append(events.size())
				record("arrears",[owner_id,id],"%s owes %s another %dc · %dc paid of %dc due." %
					[people[owner_id].name,people[id].name,due-paid,paid,due],{"short":due-paid})
		outcomes[id] = {"result":result,"paid":paid,"due":due,"owner":owner_id}
		record("payroll",[owner_id,id] if owner_id!=-1 else [id],"%s · %s · %dc received of %dc due." %
			[people[id].name,result.replace("_"," "),paid,due],outcomes[id].duplicate())
		if day<=0:
			continue
		var h: Dictionary = work_history[id]
		h[result] = h.get(result,0)+1
		h.paid += int(paid>0)
		if result in ["lost","declined","no_offer"]:
			stats[result] += 1
		jobless[id] = 0 if paid>0 else jobless.get(id,0)+1
		longest_jobless[id] = maxi(longest_jobless.get(id,0),jobless[id])

func work():
	payments.clear()
	for shift in commitments.values():
		payments[shift.worker] = shift.wage
	super.work()

func check_balance():
	super.check_balance()
	assert(ledger.earned-ledger.received==ledger.total())
	var seen := []
	for c in active.values():
		assert(c.worker not in seen)
		seen.append(c.worker)
	for job in pending:
		var t: Dictionary = pending[job]
		assert(not active.has(job) and contract(t.worker).get("end",null)==t.start)
