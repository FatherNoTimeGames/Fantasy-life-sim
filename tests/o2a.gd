extends SceneTree
const Model = preload("../o2/hamlet.gd")
const Hiring = preload("../o2/hiring.gd")
func _init():
	# Two employers want the same worker; their preference decides the conflict.
	var result := Hiring.match_shifts([102,101],{101:[21,22],102:[21,22]},{21:[102,101],22:[101,102]})
	assert(result.by_job == {102:21,101:22})
	assert(result.proposals.size() == 3)
	var owner := {"kin":-1,"skills":{"Farm":2},"disposition":0}
	var claim := {"id":21,"claim":3,"charisma":3,"persuasion":2,"strength":4}
	var vacancy := {"role":"Farm","capacity":4,"tight":false}
	var first := Hiring.assessment(owner,claim,vacancy,{})
	var later := Hiring.assessment(owner,claim,vacancy,{"count":3,"total":12,"last_event":5})
	assert(first.strength == 1 and later.estimate <= 4 and later.estimate > first.estimate)
	var altered := claim.duplicate()
	altered["actual_skill"] = 1
	altered["honesty"] = -3
	assert(first == Hiring.assessment(owner,altered,vacancy,{}))
	var suspicious := owner.duplicate()
	suspicious.disposition = -3
	assert(Hiring.assessment(suspicious,claim,vacancy,{}).credibility < first.credibility)
	var totals := {"vacancies":[0,0,0],"no_offer":0,"declined":0,"lost":0,"paid":0,"contested":0,"fallback":0,"employed_hungry":0,"repeat":0}
	var neutral := totals.duplicate(true)
	var max_jobless := 0
	var max_neutral := 0
	var missed := 0
	var neutral_missed := 0
	var distinct := 0
	var neutral_distinct := 0
	var long_jobless_seeds := 0
	var neutral_long_jobless_seeds := 0
	var first_contests := []
	for seed_value in range(1,501):
		var a := Model.new(seed_value)
		var b := Model.new(seed_value)
		var c := Model.new(seed_value,true)
		var worked := {}
		var neutral_worked := {}
		for step in 42:
			var due := a.commitments.size() if a.phase == 3 else 0
			var settled := a.settled
			# Reinsert people in reverse order. Identity, ranking and outcomes must not change.
			var reverse := {}
			var ids := b.people.keys()
			ids.reverse()
			for id in ids:
				reverse[id] = b.people[id]
			b.people = reverse
			a.advance()
			b.advance()
			c.advance()
			assert(a.settled == settled + due)
			assert(a.people == b.people and a.events == b.events and a.matching == b.matching)
			if c.phase == 3:
				for shift in c.commitments.values():
					neutral_worked[shift.worker] = true
			if a.phase == 3:
				for job in a.commitments:
					var shift: Dictionary = a.commitments[job]
					assert(a.preferences[shift.worker].has(job))
					assert(a.rankings[job].has(shift.worker))
					worked[shift.worker] = true
				if a.matching.by_job.size() == 1 and a.stats.contested > 0 and first_contests.size() < 8:
					first_contests.append([seed_value,a.day,a.matching.duplicate(true)])
		assert(a.done() and a.eaten + a.missed == 36)
		assert(a.stats.paid + a.stats.lost + a.stats.declined + a.stats.no_offer == 14)
		if worked.size() == 2:
			distinct += 1
		if neutral_worked.size() == 2:
			neutral_distinct += 1
		long_jobless_seeds += int(a.longest_jobless.values().has(7))
		neutral_long_jobless_seeds += int(c.longest_jobless.values().has(7))
		for key in totals:
			if key == "vacancies":
				for i in 3:
					totals[key][i] += a.stats[key][i]
					neutral[key][i] += c.stats[key][i]
			else:
				totals[key] += a.stats[key]
				neutral[key] += c.stats[key]
		for n in a.longest_jobless.values():
			max_jobless = maxi(n,max_jobless)
		for n in c.longest_jobless.values():
			max_neutral = maxi(n,max_neutral)
		missed += a.missed
		neutral_missed += c.missed
	print("500 seeds: ",totals," max consecutive jobless ",max_jobless," both worked ",distinct," week-long jobless seeds ",long_jobless_seeds," missed meals (incl history) ",missed)
	print("Neutral: ",neutral," max consecutive jobless ",max_neutral," both worked ",neutral_distinct," week-long jobless seeds ",neutral_long_jobless_seeds," missed meals (incl history) ",neutral_missed)
	print("Examples: ",first_contests)
	assert(totals.contested > 0 and totals.fallback > 0 and totals.declined > 0 and distinct > 0)
	quit()
