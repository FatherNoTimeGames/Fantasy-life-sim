extends SceneTree
const World = preload("res://simulation/hamlet.gd")
const Economy = preload("res://simulation/economy/settings.gd")

func through_work(w, d: int):
	while w.day<d or w.phase<4:
		w.advance()

func has_change(w, action: String) -> bool:
	for i in w.changes:
		if w.events[i].facts.get("action","")==action:
			return true
	return false

func _init():
	need_comparisons()
	var seen := {}
	for seed_value in [2,12,37,119,9702,25540]:
		var ordinary := World.new(seed_value,false,90)
		while not ordinary.done():
			ordinary.advance()
			for c in ordinary.active.values():
				seen[c.mode] = true
			for e in ordinary.outcomes.values():
				assert(e.paid<=e.due)
		assert(ordinary.ledger.earned==ordinary.ledger.received+ordinary.ledger.total())
	assert(seen.has("Guaranteed") and seen.has("Variable"))
	var w: World
	# Partial pay, termination, and repayment to a former worker.
	w = World.new(2,false,10,0)
	var owner: Dictionary = w.people[11]
	var worker: Dictionary = w.people[21]
	var other: Dictionary = w.people[12]
	other.coins += owner.coins-3
	owner.coins = 3
	w.start({"owner":11,"worker":21,"job":101,"role":"Farm","mode":"Guaranteed",
		"wage":10,"notice":2,"why":"fixture","claim":1})
	var before: int = worker.coins
	through_work(w,1)
	assert(w.outcomes[21].result=="guaranteed idle" and w.outcomes[21].paid==3)
	assert(owner.coins==0 and worker.coins==before+3 and w.ledger.balance(11,21)==7)
	w.end(w.contract(21),"mutual release","cash exhausted")
	assert(w.ledger.balance(11,21)==7)
	assert(w.social.relation(21,11).evidence.payment.count==1)
	while w.day<2:
		w.advance()
	other.coins -= 15
	owner.coins += 15
	before = worker.coins
	w.advance()
	assert(w.ledger.balance(11,21)==0 and worker.coins==before+7)
	assert(w.ledger.earned==w.ledger.received)
	assert(w.social.relation(21,11).evidence.payment.count==1 and w.social.relation(21,11).evidence.repayment.count==1)

	# Retention with fixed reported output, attendance history and circumstances.
	var liked: World = review_fixture(true,80)
	var cold: World = review_fixture(false,80)
	var tight: World = review_fixture(true,2)
	assert(liked.review_today[101].choice=="retain")
	assert(cold.review_today[101].dismiss)
	assert(tight.review_today[101].dismiss)
	assert(liked.review_today[101].owner.benefit<liked.review_today[101].owner.cost)
	assert(liked.social.probability(liked.people[11],21,"attendance")>0.9)
	# Match stepping to event jumps through long and distressed runs.
	for seed_value in [2,32,37,119,9702,25540]:
		for shock in [false,true]:
			var cfg := Economy.new()
			if shock:
				cfg.purse = 0
				cfg.bread_demand = 0
				cfg.grain_demand = 0
				cfg.base_wage = 14
			var a := World.new(seed_value,false,90,2,cfg)
			var b := World.new(seed_value,false,90,2,cfg)
			while not a.done():
				var steps := a.advance_to_significant()
				assert(steps>0)
				for i in steps:
					b.advance()
			assert(a.events==b.events and a.people==b.people and a.active==b.active)
			assert(a.ledger.amounts==b.ledger.amounts and a.route.cart==b.route.cart)
			assert(a.ledger.received+a.ledger.total()==a.ledger.earned)
	print("Employment, recruitment, departures, settlement, deterministic replay and distress checks passed.")
	quit()

func need_comparisons():
	var w := World.new(2,false,7,0)
	var worker: Dictionary = w.people[21]
	worker.motivation.values.Security = 2
	worker.coins = worker.goal+1
	worker.hunger = 0
	var secure := {"mode":"Guaranteed","owner":11,"wage":8,"role":"Farm","notice":1,"job":101}
	var uneven := secure.duplicate()
	uneven.mode = "Variable"
	uneven.wage = 11
	# Isolate need by holding interest and work frequency constant.
	var a := w.rules.value(worker,secure,0.6)
	var b := w.rules.value(worker,uneven,0.6)
	assert(a.income>b.income and a.score>b.score)
	var better := secure.duplicate()
	better.wage = 9
	var gap: float = w.rules.value(worker,better,0.6).score-a.score
	assert(gap<w.rules.switching_cost)
	worker.coins = 0
	worker.hunger = 1
	var urgent := w.rules.value(worker,secure,0.6)
	assert(urgent.score-w.rules.value(worker,uneven,0.6).score>a.score-b.score)
	assert(w.rules.value(worker,better,0.6).score-urgent.score>w.rules.switching_cost)
	var employer: Dictionary = w.people[11]
	employer.generosity = 0
	worker.honesty = 1
	assert(w.rules.departure(secure,worker,employer,true,0,0)=="cannot start in time")
	secure.notice = 0
	assert(w.rules.departure(secure,worker,employer,true,0,0)=="agreed ending")

func review_fixture(liked: bool, coins: int):
	var w := World.new(2,false,7,0)
	var owner: Dictionary = w.people[11]
	var employee: Dictionary = w.people[21]
	owner.kin = -1
	employee.kin = -1
	owner.generosity = 0
	owner.disposition = 0
	employee.hunger = 1
	owner.coins = coins
	employee.coins = 2
	w.social.ties.clear()
	w.social.impressions.clear()
	for i in 20:
		w.social.observe(owner,employee,"attendance",0,0,1.0,true,true)
		if liked:
			w.social.observe(owner,employee,"gift",0,0,1.0,true,true)
	w.start({"owner":11,"worker":21,"job":101,"role":"Farm","mode":"Variable","wage":13,
		"notice":2,"why":"fixture","claim":1})
	var c := w.contract(21)
	c.poor = 3
	c.shifts = 3
	w.evidence[11] = {21:{"count":3,"total":9,"last_event":0}}
	w.day = 2
	w.frequency[101] = 0.8
	w.review(c,true)
	return w
