extends RefCounted
## The active hamlet. Decisions and state belong here; the observer reads them.
const Hiring = preload("employment/hiring.gd")
const Motivation = preload("characters/motivations.gd")
const Relationships = preload("characters/relationships.gd")
var social: Relationships
var review_today := {}
const PHASES = ["Dawn", "Applications", "Hiring", "Work", "Market", "Supper"]
const BREAD = 6
const GRAIN = 3
const FARM = 101
const BAKERY = 102
const OWNERS = [11, 12]
const WORKERS = [21, 22]
const TEMPLATES = {
	"opening":"%s %s. %s",
	"apply":"%s: %s.",
	"proposal":"%s offered %s a shift. %s",
	"hire":"%s: %s.",
	"work":"%s produced %d %s alone.",
	"paid":"%s earned %dc at %s. Added %d %s; owner made %d. %s",
	"grain":"%s bought %d grain from %s for %dc.",
	"bread":"%s bought a loaf from %s for %dc.",
	"gift":"%s shared a loaf with %s.",
	"supper":"%s",
	"end":"Week complete. %d missed meals.",
	"run_end":"Run complete. %d missed meals (including prehistory)."
}
var people := {}
var workplaces := {}
var day := -1
var phase := 0
var last_day: int
var village: String
var rng := RandomNumberGenerator.new()
var events := []
var vacancies := {}
var opening_reason := {}
var application := {}
var assessments := {}
var preferences := {}
var rankings := {}
var matching := {}
var decision_day := -1
var commitments := {}
var evidence := {} # owner -> worker -> observations for this owner's craft only
var cash_total := 0
var initial_food := 0
var reaped := 0
var eaten := 0
var missed := 0
var settled := 0
var neutral_hiring: bool
var individual_motivations: bool
var prior_days: int
var stats := {"vacancies":[0,0,0],"no_offer":0,"declined":0,"lost":0,"paid":0,
	"contested":0,"fallback":0,"employed_hungry":0,"repeat":0}
var last_job := {}
var jobless := {}
var longest_jobless := {}
var paid_today := {}
const Route = preload("economy/route.gd")
const Economy = preload("economy/settings.gd")
var cfg: Economy
var route: Route
var plan := {}
var history := {}
var last_visit := {}
var last_market := {}
var work_history := {}
var net_cash := 0
var net_units := {"grain":0,"bread":0}
var start_grain := 0
var baked := 0
const Terms = preload("employment/terms.gd")
const Payroll = preload("employment/payroll.gd")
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

## World creation and clock

func _init(seed_value: int, neutral := false, visible_days := 7, history_days := 2, settings = null, policy = null, relationship_settings = null):
	rules = policy if policy!=null else Terms.new()
	generate_residents(seed_value,neutral,visible_days)
	cfg = settings if settings != null else Economy.new()
	prior_days = history_days
	day = 1-prior_days
	social = relationship_settings.duplicate() if relationship_settings!=null else Relationships.new()
	generate_shared_history(seed_value)
	route = Route.new(seed_value,cfg,day)
	for id in WORKERS:
		work_history[id] = {"paid":0,"declined":0,"lost":0,"no_offer":0}
	for p in people.values():
		start_grain += p.grain
	for good in Route.GOODS:
		history[good] = {"local":4.0,"orders":0.0,"visits":0}
	while day < 1:
		advance()

func generate_residents(seed_value: int, neutral: bool, visible_days: int):
	rng.seed = seed_value
	neutral_hiring = neutral
	last_day = maxi(1,visible_days)
	individual_motivations = true
	prior_days = 0
	day = 1 - prior_days
	village = ["Alder","Fern","Moss","Willow","Ash"][roll(4)] + ["wick","ford","mere","holt"][roll(3)]
	workplaces = {
		FARM:{"id":FARM,"owner":11,"role":"Farm","good":"grain"},
		BAKERY:{"id":BAKERY,"owner":12,"role":"Bakery","good":"bread"}}
	var names = [["Tobin","Oren","Fen"],["Iven","Nell","Alys"],["Mara","Edra","Kit"],["Bren","Sera","Rowan"]]
	var ids := OWNERS + WORKERS
	for i in ids.size():
		var id: int = ids[i]
		var p := {"id":id,"name":names[i][roll(2)],"role":["Farmer","Baker","Laborer","Laborer"][i],
			"coins":36+roll(19) if i < 2 else 5+roll(8),
			"grain":4+roll(4) if i < 2 else 0,"bread":2+roll(2) if i == 1 else roll(2),
			"hunger":0,"goal":5+roll(2) if i < 2 else 9+roll(9),
			"skills":{"Farm":1+roll(2),"Bakery":1+roll(2)},
			"strength":1+roll(4),"charisma":1+roll(4),"persuasion":1+roll(2),
			"disposition":roll(6)-3,"generosity":roll(6)-3,"honesty":roll(6)-3,"ambition":roll(6)-3,
			"kin":-1,"intent":"Getting ready"}
		if individual_motivations:
			p.motivation = Motivation.generate(seed_value,id)
		people[id] = p
		cash_total += p.coins
		initial_food += p.grain + p.bread
	var relative: int = OWNERS[roll(1)]
	var worker: int = WORKERS[roll(1)]
	people[relative].kin = worker
	people[worker].kin = relative

## Generated experiences precede the actively simulated days. No transactions are replayed.
func generate_shared_history(seed_value: int):
	var history_rng := RandomNumberGenerator.new()
	history_rng.seed = seed_value * 3571 + 41
	var pairs := []
	var ids := people.keys()
	ids.sort()
	for i in ids.size():
		for j in range(i+1,ids.size()):
			var a: int = ids[i]
			var b: int = ids[j]
			if people[a].kin==b or history_rng.randf()<social.prior_contact_chance:
				pairs.append([a,b])
	var start := day
	var generated := []
	for pair in pairs:
		var kin: bool = people[pair[0]].kin==pair[1]
		generated.append({"when":start-30,"pair":pair,"kind":"shared","kin":kin})
		for i in history_rng.randi_range(1,3):
			var kept := history_rng.randf()<0.82
			generated.append({"when":start-23+i*7,"pair":pair,"kind":("gift" if history_rng.randf()<0.6 else "kept") if kept else "promise","helper":pair[i%2],"other":pair[1-i%2]})
	generated.sort_custom(func(a,b): return a.when<b.when or (a.when==b.when and a.pair[0]*100+a.pair[1]<b.pair[0]*100+b.pair[1]))
	for g in generated:
		day = g.when
		var pair: Array = g.pair
		if g.kind=="shared":
			var context := "grew up as siblings" if g.kin else "met while helping with local work"
			record("history",pair,"%s and %s %s." % [people[pair[0]].name,people[pair[1]].name,context],{"origin":"generated"})
			encounter(pair[0],pair[1],"shared",0.20,0.20,true,true)
		elif g.kind=="gift":
			record("history",pair,"%s helped %s with a small task in the past." % [people[g.helper].name,people[g.other].name],{"origin":"generated"})
			encounter(g.helper,g.other,"gift",0.15,0.65,true,true)
		elif g.kind=="kept":
			record("history",pair,"%s kept an agreed meeting with %s in the past." % [people[g.helper].name,people[g.other].name],{"origin":"generated"})
			observe(g.other,g.helper,"promise",1.0,true,true)
		else:
			record("history",pair,"%s did not keep an agreed meeting with %s in the past." % [people[g.helper].name,people[g.other].name],{"origin":"generated"})
			observe(g.other,g.helper,"promise",-1.0,true,true)
	day = start

func observe(observer: int, subject: int, kind: String, quality: float, meaningful := false, named := false, description := "", context := ""):
	if not people.has(observer) or not people.has(subject):
		return
	var e: Dictionary = events.back()
	var change := social.observe(people[observer],people[subject],kind,e.id,day,quality,meaningful,named,description,context)
	if not change.is_empty():
		if not e.facts.has("relationships"):
			e.facts.relationships = []
		e.facts.relationships.append({"observer":observer,"subject":subject,"kind":kind,"delta":change.delta})

func encounter(a: int,b: int,kind: String,quality_a: float,quality_b: float,meaningful := false,named := false, description_a := "",description_b := ""):
	observe(a,b,kind,quality_a,meaningful,named,description_a)
	observe(b,a,kind,quality_b,meaningful,named,description_b)

func roll(high: int) -> int:
	return rng.randi_range(0,high)

func done() -> bool:
	return day > last_day

func advance():
	if done():
		return
	match phase:
		0: post_offers()
		1: apply()
		2: choose()
		3: work()
		4: trade()
		5: supper()
	phase = (phase + 1) % PHASES.size()
	if phase == 0:
		day += 1
		commitments.clear()
		for p in people.values():
			p.intent = ("Run complete" if individual_motivations else "Week complete") if done() else "Getting ready for work"
	check_balance()

# Advance through the same phases; examine only new events.
func advance_to_significant() -> int:
	var count := 0
	while not done():
		var start := events.size()
		advance()
		count += 1
		for i in range(start,events.size()):
			var event: Dictionary = events[i]
			if event.kind in ["gift","end","run_end","visit","agreement","arrears"] or (event.kind=="review" and event.facts.reason!="routine review") or (event.kind == "hire" and event.facts.ranked.size() > 1) or (event.kind == "proposal" and (not event.facts.accepted or event.facts.prior != -1)) or (event.kind == "supper" and event.args[0] != "Everyone ate."):
				return count
	return count

## Employment agreements

func contract(id: int) -> Dictionary:
	for c in active.values():
		if id==c.worker or id==c.owner:
			return c
	return {}

func change(c: Dictionary, action: String, why: String, responsible := -1):
	changes.append(events.size())
	record("agreement",[c.owner,c.worker],"#%d · %s and %s · %s · %s" %
		[c.serial,people[c.owner].name,people[c.worker].name,action,why],
		{"action":action,"reason":why,"terms":c.duplicate(true),"days":day-c.start,"responsible":responsible})
	if action=="breach" and responsible!=-1:
		var harmed: int = c.worker if responsible==c.owner else c.owner
		observe(harmed,responsible,"breach",-1.0,true,true,"","attendance" if responsible==c.worker else "commitment")

func start(t: Dictionary):
	assert(not active.has(t.job) and contract(t.worker).is_empty())
	serial += 1
	var c := t.duplicate(true)
	c.merge({"serial":serial,"start":day,"end":null,"resume":null,"idle":0,"poor":0,
		"shifts":0,"paused_since_pay":false,"review":day+rules.review_days,"last_review":"New agreement"})
	active[c.job] = c
	change(c,"started","%s at %dc · %s" % [c.mode,c.wage,c.why])

func end(c: Dictionary, kind: String, why: String, responsible := -1):
	change(c,kind,why,responsible)
	active.erase(c.job)

func give_notice(c: Dictionary, why: String):
	c.end = day+c.notice
	c.leaving = why
	change(c,"notice","%s · ends before %s" % [why,stamp(c.end)])

func scheduled(c: Dictionary) -> bool:
	return c.resume==null and need.has(c.job)

func idle_reason(c: Dictionary) -> String:
	if c.resume!=null:
		return "Suspended by agreement"
	return "Guaranteed day off" if c.mode=="Guaranteed" else "No assigned shift"

func work_margin(job: int) -> int:
	return cfg.grain_price if job==FARM else cfg.loaf_price-cfg.grain_price

func worker_value(w: Dictionary, terms: Dictionary, freq: float) -> Dictionary:
	return rules.value(w,terms,freq,social.view(w,terms.owner,"payment"))

func assess(owner: Dictionary, observed: Dictionary, v: Dictionary, past: Dictionary) -> Dictionary:
	return Hiring.assessment(owner,observed,v,past,neutral_hiring,social.view(owner,observed.id,"attendance"),
		social.probability(owner,observed.id,"claim"))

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
	var reason := "routine review"
	if debt>0 or short_pay:
		reason = "payroll shortfall"
	elif poor:
		reason = "repeated low output"
	elif quiet:
		reason = "sustained low demand"
	elif urgent:
		reason = "worker needs income"
	var pressure_key := [reason,debt,short_pay,urgent]
	if day<c.review and (reason=="routine review" or c.get("pressure",[])==pressure_key):
		return
	c.pressure = pressure_key
	c.review = day+rules.review_days
	c.last_review = stamp(day)+" · "+reason
	var place: Dictionary = workplaces[c.job]
	var capacity := 4+cfg.shift_bonus
	# Forecast normal capacity, since recent demand already accounts for current lack of inputs.
	var v := {"role":place.role,"capacity":capacity,"batch_bonus":cfg.shift_bonus,"tight":owner.coins<20,"margin":work_margin(c.job)}
	var prior: Dictionary = evidence.get(owner.id,{}).get(w.id,{})
	var observed: Dictionary = c.get("observed",{"id":w.id,"claim":c.claim,"strength":3,"charisma":3,"persuasion":2})
	var assessment := assess(owner,observed,v,prior)
	var freq: float = frequency[c.job]
	var employer := rules.employer_value(owner,c,assessment,freq,work_margin(c.job))
	var employee := worker_value(w,c,freq)
	# An empty variable position can still be kept while seeking a side shift.
	# Compare staying with solo production / time free, accounting for the sunk notice cost.
	var owner_floor := -0.75
	var worker_floor := -rules.switching_cost if c.mode=="Guaranteed" else -rules.switching_cost*0.5
	var dismiss: bool = employer.score<owner_floor and (poor or quiet or short_pay or debt>0 or c.shifts>=2)
	var leave: bool = employee.score<worker_floor and (urgent or debt>0 or quiet or c.shifts>=2)
	# Give both parties a chance to accept a sustainable alternative before ending.
	var proposal := {}
	var choice := "retain"
	if c.mode=="Guaranteed" and (short_pay or debt>0 or (c.idle>=2 and not busy)) and owner.coins<c.wage*rules.payroll_days:
		var revised := c.duplicate()
		revised.mode = "Variable"
		revised.wage += 1
		var new_owner := rules.employer_value(owner,revised,assessment,freq,work_margin(c.job))
		var new_worker := worker_value(w,revised,freq)
		# Affection can justify a concession to the other party.
		var concession: float = maxf(0.0,employee.social)+maxf(0.0,employee.family)*0.5
		proposal = {"terms":revised.mode,"wage":revised.wage,"owner":new_owner.score,"worker":new_worker.score,
			"concession":concession}
		if new_owner.score>employer.score and new_owner.score>=owner_floor and new_worker.score>=maxf(worker_floor,employee.score-concession):
			choice = "variable"
	elif c.mode=="Variable" and busy and freq>=rules.steady_need and owner.coins>=c.wage*rules.payroll_days and c.shifts>=2 and Motivation.value(w,"Security")>=2:
		var revised := c.duplicate()
		revised.mode = "Guaranteed"
		var new_owner := rules.employer_value(owner,revised,assessment,freq,work_margin(c.job))
		var new_worker := worker_value(w,revised,freq)
		var concession: float = maxf(0.0,employer.personal)
		proposal = {"terms":revised.mode,"wage":revised.wage,"owner":new_owner.score,"worker":new_worker.score,
			"concession":concession}
		if new_owner.score>=maxf(owner_floor,employer.score-concession) and new_worker.score>=maxf(worker_floor,employee.score):
			choice = "guaranteed"
	if choice=="retain" and (dismiss or leave):
		choice = "end"
	if choice=="retain" and (short_pay or debt>0) and not c.paused_since_pay and not busy and w.coins>=cfg.loaf_price:
		if employee.score>=worker_floor and employee.score<=maxf(0.0,employee.social+employee.family) and employer.score<0.0:
			choice = "pause"
	var facts := {"reason":reason,"owner":employer,"worker":employee,"owner_floor":owner_floor,"worker_floor":worker_floor,
		"dismiss":dismiss,"leave":leave,"choice":choice,"proposal":proposal,"debt":debt,"serial":c.serial}
	review_today[c.job] = facts
	changes.append(events.size())
	record("review",[c.owner,c.worker],"#%d · %s review · employer %.1f (%s), worker %.1f (%s) · %s." %
		[c.serial,reason,employer.score,"end" if dismiss else "stay",employee.score,"leave" if leave else "stay",choice],facts.duplicate(true))
	if choice=="end":
		var cause: String = ("worker leaves · " if leave else "employer ends job · ")+reason
		if c.notice==0:
			end(c,"agreed ending",cause)
		elif (leave and dismiss) or (not busy and (leave or w.coins>=w.goal)) or (debt>0 and owner.coins<c.wage):
			end(c,"mutual release",cause)
		elif dismiss and owner.honesty<0 and owner.coins<c.wage:
			end(c,"breach",cause,owner.id)
		else:
			give_notice(c,cause)
	elif choice=="variable":
		c.mode = "Variable"
		c.wage += 1
		change(c,"revised","both accepted fewer paid days at %dc per shift" % c.wage)
	elif choice=="guaranteed":
		c.mode = "Guaranteed"
		change(c,"revised","both accepted guaranteed %dc/day" % c.wage)
	elif choice=="pause":
		c.resume = day+rules.pause_days
		c.paused_since_pay = true
		change(c,"suspended","both agreed to unpaid pause until "+stamp(c.resume))

## Staffing and applications

func clear_offers():
	decision_day = day
	vacancies.clear()
	opening_reason.clear()
	application.clear()
	assessments.clear()
	preferences.clear()
	rankings.clear()
	matching.clear()
	paid_today.clear()

func post_offers():
	social.expire(day)
	review_today.clear()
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
				observe(id,owner.id,"repayment",1.0,true,true)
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
	calculate_openings()

func calculate_openings():
	clear_offers()
	plan = {}
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var p: Dictionary = people[place.owner]
		var good: String = place.good
		var stock: int = p[good]
		var base := solo_output(job)
		var full: int = 4+cfg.shift_bonus
		var capacity := full if job == FARM else clampi(p.grain-base,0,full)
		var local := roundi(history[good].local)
		var expected := forecast(p,good)
		var days := route.next_day-day+1
		var target: int = p.goal + local + ceili(float(expected)/days)
		var wage: int = cfg.base_wage + int(stock<=2) - int(p.coins<20)
		var supply := route.local_price("bread" if job==FARM else "grain")
		var reason := "%d in stock + %d solo vs target %d" % [stock,mini(base,p.grain) if job==BAKERY else base,target]
		var why := "hire for expected demand"
		var open := false
		var margin := cfg.grain_price if job==FARM else cfg.loaf_price-cfg.grain_price
		var solo := base if job==FARM else mini(base,p.grain)
		if stock+solo >= target:
			why = "enough without help"
		elif capacity == 0:
			why = "no spare grain"
		elif capacity*margin < wage and stock+solo >= local:
			why = "limited batch cannot cover wage"
		elif p.coins < wage+supply:
			why = "need %dc for pay and supplies, have %dc" % [wage+supply,p.coins]
		else:
			open = true
			vacancies[job] = {"id":job,"owner":p.id,"role":place.role,"wage":wage,"capacity":capacity,
				"tight":stock<=2 or p.coins<20,"base":base,"batch_bonus":cfg.shift_bonus,"margin":margin}
		opening_reason[job] = reason+" · "+why
		plan[good] = {"job":job,"open":open,"wage":wage,"stock":stock,"goal":p.goal,"local":local,
			"target":target,"days":days,"estimate":expected,"said":route.intention.get(good,-1),
			"orders":history[good].orders,"weight":forecast_weight(p),"day":day,"why":why}
	publish_openings()

# Reserve incumbent work before publishing the remaining openings.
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
	record_openings()
	for c in active.values():
		var working := scheduled(c)
		people[c.worker].intent = "Due at "+c.role if working else idle_reason(c)
		people[c.owner].intent = "Expecting "+people[c.worker].name if working else "Working alone"

func record_openings():
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var p: Dictionary = people[place.owner]
		var good: String = place.good
		var wage: int = plan[good].wage
		var open: bool = plan[good].open
		p.intent = "Offering %dc" % wage if open else "Working alone"
		note("opening",[p.id],[p.name,"offers %dc" % wage if open else "passes",opening_reason[job]],plan[good].duplicate())
	if day>0:
		stats.vacancies[vacancies.size()] += 1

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
			var target: bool = not c.is_empty() and (not past.is_empty() or owner.kin==id or owner.ambition>=2 or social.affection(social.relation(owner.id,id))>=30.0)
			var free: bool = not c.is_empty() and not scheduled(c) and (c.mode=="Variable" or c.resume!=null)
			var looking: bool = c.is_empty() or free or w.hunger>0 or w.coins<w.goal or c.review==day+rules.review_days
			if not c.is_empty() and ((c.end!=null and not free) or not (target or looking)):
				continue
			var observed := {"id":id,"claim":Hiring.claim(w,v.role),"strength":w.strength,"charisma":w.charisma,"persuasion":w.persuasion}
			var a := assess(owner,observed,v,past)
			var offer := rules.offer(owner,v,a,frequency[job],target)
			offer.worker = id
			offer.claim = observed.claim
			offer.observed = observed.duplicate()
			var result := consider(w,c,offer,free)
			application[id][job] = result
			var economic := rules.employer_value(owner,result.terms,a,frequency[job],work_margin(job))
			a.economics = economic
			a.score = 0.0 if neutral_hiring else economic.score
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
	var estimate := worker_value(w,offer,offer.frequency)
	var path := "new hire"
	var hurdle := 0.0
	var incumbent := 0.0
	var current := {}
	if not c.is_empty():
		current = worker_value(w,c,frequency[c.job])
		current.role = c.role
		current.mode = c.mode
		current.wage = c.wage
		incumbent = current.score
		var debt := ledger.balance(c.owner,w.id)
		current.debt = debt
		hurdle = incumbent + rules.switching_cost
		path = rules.departure(c,w,people[c.owner],scheduled(c),offer.wait,debt)
		if c.end!=null or c.resume!=null or offer.mode=="Casual" or estimate.score<=hurdle or path=="cannot start in time":
			if free:
				offer.mode = "Casual"
				offer.notice = 0
				offer.wage = vacancies[offer.job].wage
				offer.why = "one free day"
				estimate = worker_value(w,offer,1.0)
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
	matching.affection_changed = compare_affection()
	for id in WORKERS:
		for job in JOBS:
			if not application.get(id,{}).has(job):
				continue
			var option: Dictionary = application[id][job]
			if option.willing or option.terms.targeted:
				var employer: int = option.terms.owner
				record("contact",[employer,id],"%s and %s discussed %s work." % [people[employer].name,people[id].name,option.terms.role],
					{"direct":option.terms.targeted,"applied":option.willing,"job":job})
				encounter(employer,id,"application",0.25,0.25,true,true)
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
				end(old,a.path,"accepted "+t.role,id if a.path=="breach" else -1)
			start(t)
	for job in JOBS:
		var owner: Dictionary = people[workplaces[job].owner]
		if active.has(job) and scheduled(active[job]):
			schedule(active[job])
		var id: int = commitments.get(job,{}).get("worker",-1)
		owner.intent = "Working with "+people[id].name if id!=-1 else "Working alone"
		note("hire",[owner.id,id] if id!=-1 else [owner.id],[owner.name,owner.intent],
			{"job":job,"worker":id,"ranked":rankings.get(job,[]).duplicate(),"assessments":assessments.get(job,{}).duplicate(true),"affection_changed":matching.affection_changed.has(job),"without_affection_worker":matching.without_affection.get(job,-1)})
	for id in WORKERS:
		if not today.has(id):
			var c := contract(id)
			if not c.is_empty():
				people[id].intent = idle_reason(c)
			else:
				people[id].intent = "No vacancy" if vacancies.is_empty() else ("Declined work" if preferences[id].is_empty() else "Lost competition")

# A narrow comparison on frozen terms. Re-rank willing and unwilled alternatives with
# affection removed, preserving kinship, reliability, offer formation and notice constraints.
func compare_affection() -> Array:
	var alt_ranks := {}
	var alt_preferences := {}
	var scores_by_job := {}
	for job in vacancies:
		scores_by_job[job] = {}
	for id in WORKERS:
		var worker_scores := {}
		for job in application.get(id,{}):
			var opt: Dictionary = application[id][job]
			var score: float = opt.score-opt.social*opt.load
			var hurdle: float = opt.hurdle
			if not opt.current.is_empty() and opt.path!="side shift":
				hurdle -= opt.current.social*opt.current.load
			if score>maxf(0.0,hurdle) and opt.path not in ["already committed","cannot start in time"]:
				worker_scores[job] = score
				var a: Dictionary = assessments[job][id]
				scores_by_job[job][id] = 0.0 if neutral_hiring else a.score-a.social*maxf(0.25,1.0 if opt.terms.mode=="Casual" else frequency[job])
		alt_preferences[id] = Hiring.ranked(worker_scores.keys(),worker_scores,day)
	for job in vacancies:
		alt_ranks[job] = Hiring.ranked(scores_by_job[job].keys(),scores_by_job[job],day)
	var alternative := Hiring.match_shifts(vacancies.keys(),alt_ranks,alt_preferences)
	matching.without_affection = alternative.by_job.duplicate()
	var changed := []
	for job in vacancies:
		if matching.by_job.get(job,-1)!=alternative.by_job.get(job,-1):
			changed.append(job)
	return changed

func schedule(t: Dictionary):
	var v: Dictionary = need[t.job]
	assert(not today.has(t.worker) and not commitments.has(t.job))
	var paid := mini(t.wage,people[t.owner].coins)
	commitments[t.job] = {"worker":t.worker,"owner":t.owner,"wage":paid,"capacity":v.capacity,"base":v.base,
		"claim":t.claim,"bonus":cfg.shift_bonus}
	today[t.worker] = t
	people[t.worker].intent = "Working at "+t.role

## Production and pay

func solo_output(job: int) -> int:
	var place: Dictionary = workplaces[job]
	var p: Dictionary = people[place.owner]
	return maxi(1,cfg.solo_batch + int(p.skills[place.role]>=2) - int(p.hunger>=2))

func work():
	payments.clear()
	for shift in commitments.values():
		payments[shift.worker] = shift.wage
	var before: int = people[12].bread
	produce_and_pay()
	baked += people[12].bread-before
	finish_work()

func produce_and_pay():
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var owner: Dictionary = people[place.owner]
		var base := solo_output(job)
		if job == BAKERY:
			base = mini(base,owner.grain)
		var extra := 0
		if commitments.has(job):
			var shift: Dictionary = commitments[job]
			var worker: Dictionary = people[shift.worker]
			var bonus: int = shift.bonus if shift.has("bonus") else vacancies[job].get("batch_bonus",0)
			var potential: int = maxi(0,worker.skills[place.role] + bonus + Hiring.strength_bonus(place.role,worker.strength) - int(worker.hunger >= 2))
			extra = mini(potential,shift.capacity)
			assert(not paid_today.has(worker.id))
			owner.coins -= shift.wage
			worker.coins += shift.wage
			paid_today[worker.id] = job
			settled += 1
			if day > 0:
				stats.paid += 1
			# A full bin can hide capability; don't treat capped output as a shortfall.
			var comparable: bool = extra < shift.capacity or shift.capacity >= 4 + bonus
			var claim_value: int = shift.claim if shift.has("claim") else application[worker.id][job].claim
			var event_id := events.size()
			if comparable:
				if not evidence.has(owner.id):
					evidence[owner.id] = {}
				if not evidence[owner.id].has(worker.id):
					evidence[owner.id][worker.id] = {"count":0,"total":0,"last_event":-1}
				var record: Dictionary = evidence[owner.id][worker.id]
				record.count += 1
				record.total += extra
				record.last_event = event_id
			note("paid",[owner.id,worker.id],[worker.name,shift.wage,place.role,extra,place.good,base,
				"Output evidence recorded." if comparable else "Capacity reached; no firm ability inference."],
				{"job":job,"worker":worker.id,"wage":shift.wage,"claim":claim_value,
				"actual":extra,"capacity":shift.capacity,"comparable":comparable})
			observe(owner.id,worker.id,"attendance",1.0,true,true)
			observe(worker.id,owner.id,"shared",0.12,true,true)
		else:
			note("work",[owner.id],[owner.name,base,place.good],{"job":job,"base":base})
		var total := base + extra
		if job == FARM:
			owner.grain += total
			reaped += total
		else:
			owner.grain -= total
			owner.bread += total
	commitments.clear()
	for p in people.values():
		p.intent = "Heading to market"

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
		if due>0:
			observe(id,owner_id,"payment",2.0*float(paid)/due-1.0,true,true)
		if day<=0:
			continue
		var h: Dictionary = work_history[id]
		h[result] = h.get(result,0)+1
		h.paid += int(paid>0)
		if result in ["lost","declined","no_offer"]:
			stats[result] += 1
		jobless[id] = 0 if paid>0 else jobless.get(id,0)+1
		longest_jobless[id] = maxi(longest_jobless.get(id,0),jobless[id])

## Market and trader

func forecast_weight(owner: Dictionary) -> float:
	return clampf(cfg.intention_weight + owner.disposition*0.1,0.0,1.0)

func forecast(owner: Dictionary, good: String) -> int:
	var h: Dictionary = history[good]
	if not route.intention.has(good):
		return 0
	var weight := forecast_weight(owner)
	return roundi(lerpf(h.orders,route.intention[good],weight))

func allocation(p: Dictionary, good: String, local: int, wanted: int, bid: int) -> Dictionary:
	var price := route.local_price(good)
	var pressure := 1.0 if p.coins < cfg.base_wage+price else 0.0
	var incentive: float = bid-price + 0.35*p.ambition + pressure
	var priority: float = cfg.local_preference + 0.4*p.generosity + 0.25*Motivation.value(p,"Security")
	var first := incentive > priority
	var floor_stock := 1 if good=="bread" else 0
	var keep := floor_stock + clampi(roundi(p.goal*0.5+Motivation.value(p,"Security")-incentive),0,p.goal)
	var free := maxi(0,p[good]-floor_stock)
	var export_qty := mini(wanted,maxi(0,p[good]-keep-(0 if first else local)))
	var home := mini(local,free-export_qty)
	return {"home":home,"out":export_qty,"keep":keep,"priority":priority,
		"incentive":incentive,"first":first,"available":p[good],"local":local}

func transfer(seller: Dictionary,buyer: Dictionary,good: String,qty: int,price: int):
	if qty<=0:
		return
	var cost := qty*price
	assert(seller[good]>=qty and buyer.coins>=cost and buyer.id!=seller.id)
	buyer.coins -= cost
	seller.coins += cost
	buyer[good] += qty
	seller[good] -= qty
	var flow := int(seller.id==Route.ID)-int(buyer.id==Route.ID)
	net_units[good] += flow*qty
	net_cash -= flow*cost
	record("sale",[seller.id,buyer.id],"%s bought %d %s from %s for %dc (%dc each)." %
		[buyer.name,qty,good,seller.name,cost,price],
		{"good":good,"quantity":qty,"price":price,"flow":flow,"seller":seller.id,"buyer":buyer.id})
	encounter(seller.id,buyer.id,"sale",0.5,0.5,false,false,"Regular customer", "Local "+("farmer" if good=="grain" else "baker"))

func trade():
	var visiting: bool = day==route.next_day
	if visiting:
		route.arrive(self)
	last_market = {}
	for good in Route.GOODS:
		sell(good,visiting)
	if visiting:
		last_visit = last_market.duplicate(true)
		route.depart(self)
	for p in people.values():
		p.intent = "Ready for supper" if p.bread else "Needs a meal"

func sell(good: String,visiting: bool):
	var grain := good=="grain"
	var p: Dictionary = people[11 if grain else 12]
	var price := route.local_price(good)
	# A cheaper import gets first refusal. Each household buys at most one loaf.
	var incoming: int = route.imports[good] if visiting else 0
	var import_price := maxi(1,price-1)
	var imported := 0
	var customers := []
	var local := 0
	if grain:
		var baker: Dictionary = people[12]
		imported = mini(incoming,mini(maxi(0,cfg.grain_bin-baker.grain),baker.coins/import_price))
		transfer(route.cart,baker,good,imported,import_price)
		local = mini(maxi(0,cfg.grain_bin-baker.grain),baker.coins/price)
		customers.append(baker)
		if baker.grain+local<cfg.grain_bin:
			record("shortfall",[12],"%s can afford %d more grain, short of the %d-unit bin target." % [baker.name,local,cfg.grain_bin])
	else:
		var ids := [11,21,22]
		for i in ids.size():
			var buyer: Dictionary = people[ids[posmod(day+i,ids.size())]]
			if buyer.bread==0 and imported<incoming and buyer.coins>=import_price:
				transfer(route.cart,buyer,good,1,import_price)
				imported += 1
			elif buyer.bread==0 and buyer.coins>=price:
				customers.append(buyer)
			elif buyer.bread==0:
				record("shortfall",[buyer.id],"%s has %dc, below the cheapest available loaf at %dc." %
					[buyer.name,buyer.coins,import_price if imported<incoming else price])
		local = customers.size()
	var bid := price
	var wanted := 0
	var requested := 0
	if visiting:
		var offer: Dictionary = route.offers[good]
		bid = offer.bid
		requested = offer.wanted
		wanted = mini(requested,mini(route.room(),route.cart.coins/bid))
	var split := allocation(p,good,local,wanted,bid)
	var remaining: int = split.home
	for buyer in customers:
		var need := local if grain else 1
		var qty := mini(remaining,need)
		transfer(p,buyer,good,qty,price)
		if qty<need:
			var reason := "Linn took priority" if split.first and split.out>0 else "stock ran short"
			record("shortfall",[buyer.id,p.id],"%s wanted %d %s from %s and got %d · %s." % [buyer.name,need,good,p.name,qty,reason])
		remaining -= qty
	transfer(p,route.cart,good,split.out,bid)
	var h: Dictionary = history[good]
	# The baker also consumes one loaf. Grain requests can include bin refill.
	h.local = lerpf(h.local,float(mini(local,6) if grain else local+1),0.3)
	var why := "local orders only"
	if visiting:
		h.orders = lerpf(h.orders,float(wanted),1.0 if h.visits==0 else 0.5)
		h.visits += 1
		if incoming>0:
			why = "cheaper imports first"
		elif requested==0:
			why = "no outside order"
		elif wanted==0:
			why = "cart or funds exhausted"
		else:
			why = "merchant first" if split.first else "local buyers first"
			if split.out<wanted:
				why += ", reserve" if p[good]>0 else ", sold out"
		split.merge({"day":day,"good":good,"bid":bid,"wanted":wanted,"requested":requested,"incoming":incoming,
			"imported":imported,"estimate":plan[good].estimate,"said":plan[good].said,"why":why,"left":p[good]})
		var terms := "%d at %dc" % [wanted,bid] if wanted else "none"
		var estimate := str(split.estimate) if split.said>=0 else "unknown"
		record("allocation",[p.id,Route.ID],"%s · %s forecast %s, order %s. Sold %d away, %d locally, kept %d. %s." %
			[p.name,good,estimate,terms,split.out,split.home,p[good],why],split.duplicate())
	else:
		split.merge({"day":day,"good":good,"imported":0,"left":p[good],"why":why})
	last_market[good] = split

## Daily needs

func supper():
	for id in OWNERS + WORKERS:
		var p: Dictionary = people[id]
		if p.bread == 0:
			for donor_id in OWNERS:
				var donor: Dictionary = people[donor_id]
				var family := int(donor.kin == id)
				if individual_motivations and family:
					family = roundi(Motivation.value(donor,"Family") / 2.0)
				if donor_id != id and donor.bread > 1 and roll(6) < 2 + donor.generosity + family + mini(2,p.hunger):
					donor.bread -= 1
					p.bread += 1
					note("gift",[donor_id,id],[donor.name,p.name])
					encounter(donor_id,id,"gift",0.25,1.0,true,false)
					break
	var hungry := []
	for id in OWNERS + WORKERS:
		var p: Dictionary = people[id]
		if p.bread:
			p.bread -= 1
			p.hunger = 0
			eaten += 1
		else:
			p.hunger += 1
			missed += 1
			hungry.append(p.name)
			if day > 0 and paid_today.has(id):
				stats.employed_hungry += 1
	note("supper",OWNERS+WORKERS,["Everyone ate." if hungry.is_empty() else "Missed supper: "+", ".join(hungry)])
	if day == last_day:
		note("run_end" if individual_motivations else "end",[],[missed])

## Event records and invariants

func stamp(d: int) -> String:
	return "Day %d" % d if d > 0 else ("Before prehistory (%d days before Day 1)" % (1-d) if d+prior_days<=0 else "Prior %d" % (d + prior_days))

func note(kind: String, actors: Array, args: Array, facts := {}):
	events.append({"id":events.size(),"day":day,"phase":phase,"kind":kind,"actors":actors,
		"args":args,"facts":facts})

func record(kind: String, actors: Array, message: String, facts := {}):
	note(kind,actors,[message],facts)

func format_event(event: Dictionary) -> String:
	if TEMPLATES.has(event.kind):
		return "%s · %s   %s" % [stamp(event.day),PHASES[event.phase],TEMPLATES[event.kind] % event.args]
	return "%s · %s   %s" % [stamp(event.day),PHASES[event.phase],event.args[0]]

func check_balance():
	check_local_balance(cash_total+net_cash,initial_food+reaped-eaten+net_units.grain+net_units.bread)
	assert(route.cart.coins>=0 and route.room()>=0)
	assert(route.cart.coins+net_cash==route.initial_purse+route.outside_cash)
	for good in Route.GOODS:
		assert(route.cart[good]>=0 and route.cart[good]+net_units[good]==route.outside_units[good])
	var grain := 0
	for p in people.values():
		grain += p.grain
	assert(grain==start_grain+reaped-baked+net_units.grain)
	assert(ledger.earned-ledger.received==ledger.total())
	var seen := []
	for c in active.values():
		assert(c.worker not in seen)
		seen.append(c.worker)
	for job in pending:
		var t: Dictionary = pending[job]
		assert(not active.has(job) and contract(t.worker).get("end",null)==t.start)

func check_local_balance(expected_cash: int, expected_food: int):
	var coins := 0
	var food := 0
	for p in people.values():
		assert(p.coins >= 0 and p.grain >= 0 and p.bread >= 0)
		coins += p.coins
		food += p.grain + p.bread
	assert(coins == expected_cash)
	assert(food == expected_food)
	var reserved := []
	for shift in commitments.values():
		assert(not reserved.has(shift.worker))
		reserved.append(shift.worker)
		assert(people[shift.owner].coins >= shift.wage)
