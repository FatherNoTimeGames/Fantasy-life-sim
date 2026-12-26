extends SceneTree
const Model = preload("../hamlet.gd")
func _init():
	var flips = 0
	var remembered_by_offer_count = [0, 0, 0]
	var any_reversal = 0
	var lower = 0
	var missed = 0
	var droughts = 0
	var no_work = 0
	var examples = []
	for n in range(1,501):
		var a = Model.new(n)
		var b = Model.new(n)
		for step in 35:
			var due = int(a.phase == 2 and a.hired >= 0)
			var before = a.settled
			a.advance()
			b.advance()
			assert(a.settled == before + due)
			assert(a.people == b.people and a.journal == b.journal and a.choice == b.choice)
			if a.phase == 2:
				if a.choice.favor >= 0:
					var offer_count = int(a.offers[0] > 0) + int(a.offers[1] > 0)
					remembered_by_offer_count[offer_count] += 1
					if a.hired != a.choice.without.best:
						assert(offer_count == 2)
						any_reversal += 1
				if a.hired < 0:
					no_work += 1
				elif a.offers[a.hired] < a.offers[1-a.hired]:
					lower += 1
					if a.hired != a.choice.without.best:
						flips += 1
						if examples.size() < 3:
							examples.append([n,a.choice])
		assert(a.done() and a.eaten + a.missed == 27)
		missed += a.missed
		if a.people.any(func(p): return p.hunger >= 3):
			droughts += 1
	print("Remembered favor with zero, one, two offers ", remembered_by_offer_count,
		" | all reversals ", any_reversal, " | lower-pay reversals ", flips)
	assert(any_reversal >= flips)
	print("500 seeds: lower pay ",lower,", reversed ",flips,", no shift ",no_work,", hungry at least 3 days at end ",droughts,", missed ",missed,". Examples ",examples)
	var reported = Model.new(9702)
	while not reported.done():
		reported.advance()
	assert(reported.people[1].name == "Iven" and reported.people[2].name == "Edra")
	var production_notes = 0
	for entry in reported.journal:
		assert("Oven used" not in entry)
		if "The oven used " in entry and "Harvest +" in entry:
			production_notes += 1
	assert(production_notes == 9)
	print("Seed 9702 production journal: clear equipment label on all nine days.")
	var reserve_seed = Model.new(25540)
	assert(reserve_seed.people[0].name == "Oren")
	assert(reserve_seed.people[0].grain == 6 and reserve_seed.people[0].goal == 6)
	reserve_seed.advance()
	assert(reserve_seed.offers[0] == 0 and reserve_seed.explanations[0] == "Oren passes · reserve met")
	assert(reserve_seed.offers[1] == 6)
	while reserve_seed.day == 1:
		reserve_seed.advance()
	assert(reserve_seed.people[0].grain == 3)
	reserve_seed.advance()
	assert(reserve_seed.offers[0] == 6)
	print("Seed 25540: reserve met at dawn, employment resumes after grain sale.")
	quit(int(flips == 0))
