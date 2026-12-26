extends SceneTree
const Model = preload("res://o2/hamlet.gd")
const Hiring = preload("res://o2/hiring.gd")
const Motivation = preload("res://o2/motivations.gd")

func _init():
	# Same offers, skills and stock: only individually held motivations change.
	var a := Model.new(2,false,7,true,0)
	var b := Model.new(2,false,7,false,0)
	for id in a.people:
		var plain: Dictionary = a.people[id].duplicate(true)
		plain.erase("motivation")
		assert(plain == b.people[id])
	var worker: Dictionary = a.people[22].duplicate(true)
	worker.kin = 11
	worker.motivation = {"values":{"Family":4},"preferences":{},"interests":{"Farm":3,"Bakery":-3}}
	var farm := {"owner":11,"role":"Farm","wage":6}
	var bakery := {"owner":12,"role":"Bakery","wage":6}
	assert(Hiring.worker_score(worker,farm).score > Hiring.worker_score(worker,bakery).score)
	worker.motivation.values.Family = 0
	worker.motivation.interests = {"Farm":-3,"Bakery":3}
	assert(Hiring.worker_score(worker,farm).score < Hiring.worker_score(worker,bakery).score)
	# Isolate the family value and employer preference independently.
	worker.motivation.interests = {}
	var low_family := Hiring.worker_score(worker,farm)
	worker.motivation.values.Family = 4
	assert(Hiring.worker_score(worker,farm).score == low_family.score + 4)
	var employer: Dictionary = a.people[11].duplicate(true)
	employer.kin = worker.id
	employer.motivation.values.Family = 0
	var candidate := {"id":worker.id,"claim":2,"charisma":2,"persuasion":2,"strength":2}
	var employer_offer := {"role":"Farm","capacity":4,"tight":false}
	var low_rank := Hiring.assessment(employer,candidate,employer_offer,{})
	employer.motivation.values.Family = 4
	assert(is_equal_approx(Hiring.assessment(employer,candidate,employer_offer,{}).score,low_rank.score+3))
	worker.motivation.interests = {"Farm":-3,"Bakery":3}
	var before := Hiring.worker_score(worker,farm)
	worker.skills.Farm = 3 if worker.skills.Farm != 3 else 1
	assert(before == Hiring.worker_score(worker,farm))
	worker.motivation.preferences = {"Outdoors":2,"Physical":1}
	assert(Motivation.interest(worker,"Farm").score == 0)
	worker.motivation.values.Security = 4
	worker.coins = 0
	assert(Hiring.worker_score(worker,farm).savings == 2)
	worker.motivation.values.Security = 0
	assert(Hiring.worker_score(worker,farm).savings == 0)
	var totals := {}
	for variant in ["O2a","O2b.1","Neutral O2b.1","30-day O2b.1"]:
		var tally := {"paid":0,"no_offer":0,"declined":0,"lost":0,"contested":0,"fallback":0,"vacancies":[0,0,0],"missed":0,"week_jobless":0,"both_worked":0,"employed_hungry":0}
		var duration := 30 if variant.begins_with("30") else 7
		for seed_value in range(1,501):
			var m := Model.new(seed_value,variant.begins_with("Neutral"),duration,variant != "O2a")
			var twin := Model.new(seed_value,variant.begins_with("Neutral"),duration,variant != "O2a")
			while not m.done():
				m.advance()
				twin.advance()
				assert(m.people == twin.people and m.events.size() == twin.events.size())
			assert(m.events == twin.events)
			assert(m.eaten+m.missed == (duration+2)*4)
			assert(m.stats.paid + m.stats.lost + m.stats.declined + m.stats.no_offer == duration*2)
			for k in ["paid","no_offer","declined","lost","contested","fallback","employed_hungry"]:
				tally[k] += m.stats[k]
			for j in 3:
				tally.vacancies[j] += m.stats.vacancies[j]
			tally.missed += m.missed
			tally.week_jobless += int(m.longest_jobless.values().has(duration))
			tally.both_worked += int(m.last_job.size() == 2)
		totals[variant] = tally
		print(variant,": ",tally)
	assert(totals["O2a"].paid == 2893 and totals["O2a"].missed == 1739)
	# Configurable duration and event jump equivalence (including no prehistory).
	for history in [0,2,14]:
		var m := Model.new(2,false,17,true,history)
		var n := Model.new(2,false,17,true,history)
		assert(m.day == 1 and m.eaten + m.missed == history*4)
		while not m.done():
			var count := m.advance_to_significant()
			assert(count > 0)
			for i in count:
				n.advance()
			assert(m.events == n.events and m.people == n.people)
		assert(m.eaten+m.missed == (history+17)*4)
	print("O2b.1: counterfactual motivation, skill independence, seed consistency, balance, duration and jump checks passed")
	quit()
