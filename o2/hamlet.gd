extends RefCounted
## O2a: independent simulation records, stable IDs, one shift per person.
const Hiring = preload("hiring.gd")
const Motivation = preload("motivations.gd")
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

func _init(seed_value: int, neutral := false, visible_days := 7, individualized := false, history_days := 2):
	rng.seed = seed_value
	neutral_hiring = neutral
	last_day = maxi(1,visible_days)
	individual_motivations = individualized
	prior_days = maxi(0,history_days)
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
	while day < 1:
		advance()

func roll(high: int) -> int:
	return rng.randi_range(0,high)

func stamp(d: int) -> String:
	return "Day %d" % d if d > 0 else "Prior %d" % (d + prior_days)

func note(kind: String, actors: Array, args: Array, facts := {}):
	events.append({"id":events.size(),"day":day,"phase":phase,"kind":kind,"actors":actors,
		"args":args,"facts":facts})

func format_event(event: Dictionary) -> String:
	return "%s · %s   %s" % [stamp(event.day),PHASES[event.phase],TEMPLATES[event.kind] % event.args]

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
	clear_offers()
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var p: Dictionary = people[place.owner]
		var stock: int = p.grain if job == FARM else p.bread
		var base := solo_output(job)
		var capacity := 4 if job == FARM else mini(4,maxi(0,p.grain-base))
		var wage := 5 + int(p.coins >= 24) + int(stock <= 2)
		var reason := "stock %d below target %d; can fund a shift" % [stock,p.goal]
		var open := false
		if stock >= p.goal:
			reason = "reserve met (%d/%d)" % [stock,p.goal]
		elif capacity == 0:
			reason = "no grain left for extra baking after own batch"
		elif p.coins < wage + (BREAD if job == FARM else GRAIN):
			reason = "cannot fund %dc plus supply reserve (%dc on hand)" % [wage,p.coins]
		else:
			open = true
			vacancies[job] = {"id":job,"owner":place.owner,"role":place.role,"wage":wage,
				"capacity":capacity,"tight":stock <= 2 or p.coins < 20,"base":base}
		opening_reason[job] = reason
		p.intent = "Offering %dc" % wage if open else "Working alone"
		note("opening",[place.owner],[p.name,"offers %dc" % wage if open else "passes",reason],
			{"job":job,"open":open,"wage":wage,"stock":stock,"goal":p.goal})
	if day > 0:
		stats.vacancies[vacancies.size()] += 1

func apply():
	for worker in WORKERS:
		var p: Dictionary = people[worker]
		var scores := {}
		application[worker] = {}
		var lines := []
		for job in [FARM,BAKERY]:
			if not vacancies.has(job):
				continue
			var v: Dictionary = vacancies[job]
			var result := Hiring.worker_score(p,v)
			result.claim = Hiring.claim(p,v.role)
			result.willing = result.score > 0
			application[worker][job] = result
			if result.willing:
				scores[job] = result.score
			lines.append(("%s %s (%+.1f vs rest)" if individual_motivations else "%s %s (%+d vs rest)") % [v.role,"applies" if result.willing else "declines",result.score])
		preferences[worker] = Hiring.ranked(scores.keys(),scores,day)
		p.intent = "Seeking work" if not scores.is_empty() else "No accepted applications"
		note("apply",[worker],[p.name,"; ".join(lines) if not lines.is_empty() else "no vacancies"],{"worker":worker,"options":application[worker].duplicate(true)})
	for job in vacancies:
		var v: Dictionary = vacancies[job]
		var owner: Dictionary = people[v.owner]
		assessments[job] = {}
		var scores := {}
		for worker in WORKERS:
			var option: Dictionary = application[worker].get(job,{})
			if not option.get("willing",false):
				continue
			var w: Dictionary = people[worker]
			var observed := {"id":worker,"claim":option.claim,"charisma":w.charisma,
				"persuasion":w.persuasion,"strength":w.strength}
			var record: Dictionary = evidence.get(v.owner,{}).get(worker,{})
			var result := Hiring.assessment(owner,observed,v,record,neutral_hiring)
			assessments[job][worker] = result
			scores[worker] = result.score
		rankings[job] = Hiring.ranked(scores.keys(),scores,day)
		if day > 0 and scores.size() > 1:
			stats.contested += 1

func choose():
	matching = Hiring.match_shifts(vacancies.keys(),rankings,preferences)
	for proposal in matching.proposals:
		var v: Dictionary = vacancies[proposal.job]
		var p: Dictionary = people[proposal.worker]
		var result := "Accepted."
		if not proposal.accepted:
			result = "Declined; prefers %s." % workplaces[proposal.prior].role
		elif proposal.prior != -1:
			result = "Accepted instead of %s." % workplaces[proposal.prior].role
		note("proposal",[v.owner,p.id],[people[v.owner].name,p.name,result],proposal.duplicate())
		if day > 0 and (not proposal.accepted or proposal.prior != -1):
			stats.fallback += 1
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var owner: Dictionary = people[place.owner]
		var worker: int = matching.by_job.get(job,-1)
		if worker != -1:
			var v: Dictionary = vacancies[job]
			assert(owner.coins >= v.wage and v.capacity > 0)
			assert(job != BAKERY or owner.grain >= v.base + v.capacity)
			# Exclusive work phase: wage and grain cannot be spent elsewhere until settlement.
			commitments[job] = {"worker":worker,"owner":v.owner,"wage":v.wage,"capacity":v.capacity,"base":v.base}
			owner.intent = "Working with "+people[worker].name
			people[worker].intent = "Working at "+place.role
		else:
			owner.intent = "Working alone"
		note("hire",[place.owner,worker] if worker != -1 else [place.owner],[owner.name,owner.intent],{"job":job,"worker":worker,
			"ranked":rankings.get(job,[]).duplicate(),"assessments":assessments.get(job,{}).duplicate(true)})
	for worker in WORKERS:
		if not matching.by_worker.has(worker):
			people[worker].intent = "No vacancy" if vacancies.is_empty() else ("Declined work" if preferences[worker].is_empty() else "Lost competition")
			if day > 0:
				var bucket := "no_offer" if vacancies.is_empty() else ("declined" if preferences[worker].is_empty() else "lost")
				stats[bucket] += 1
				jobless[worker] = jobless.get(worker,0)+1
				longest_jobless[worker] = maxi(longest_jobless.get(worker,0),jobless[worker])
		elif day > 0:
			jobless[worker] = 0
			var job: int = matching.by_worker[worker]
			stats.repeat += int(last_job.get(worker,-1) == job)
			last_job[worker] = job

func solo_output(job: int) -> int:
	var place: Dictionary = workplaces[job]
	var p: Dictionary = people[place.owner]
	return maxi(1,2 + int(p.skills[place.role] >= 2) - int(p.hunger >= 2))

func work():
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

func trade():
	var f: Dictionary = people[11]
	var b: Dictionary = people[12]
	var qty := mini(f.grain,mini(maxi(0,8-b.grain),b.coins / GRAIN))
	f.grain -= qty
	b.grain += qty
	b.coins -= qty * GRAIN
	f.coins += qty * GRAIN
	note("grain",[11,12],[b.name,qty,f.name,qty*GRAIN],{"quantity":qty})
	var customers := [11,21,22]
	var offset := posmod(day,customers.size())
	for id in customers.slice(offset) + customers.slice(0,offset):
		var p: Dictionary = people[id]
		if p.bread == 0 and b.bread > 1 and p.coins >= BREAD:
			p.coins -= BREAD
			b.coins += BREAD
			p.bread += 1
			b.bread -= 1
			note("bread",[id,12],[p.name,b.name,BREAD])
	for p in people.values():
		p.intent = "Ready for supper" if p.bread else "Needs a meal"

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

# Advance through the same phases; examine only new events.
func advance_to_significant() -> int:
	var count := 0
	while not done():
		var start := events.size()
		advance()
		count += 1
		for i in range(start,events.size()):
			var event: Dictionary = events[i]
			if event.kind in ["gift","end","run_end","visit","agreement","arrears"] or (event.kind == "hire" and event.facts.ranked.size() > 1) or (event.kind == "proposal" and (not event.facts.accepted or event.facts.prior != -1)) or (event.kind == "supper" and event.args[0] != "Everyone ate."):
				return count
	return count

func check_balance():
	check_local_balance(cash_total,initial_food + reaped - eaten)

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
