extends SceneTree
const Model = preload("res://simulation/hamlet.gd")
const Hiring = preload("res://simulation/employment/hiring.gd")
const Motivation = preload("res://simulation/characters/motivations.gd")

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
	# Same offers, skills and stock: only individually held motivations change.
	var a := Model.new(2,false,7,0)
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
	print("Individual motivation and skill independence checks passed.")
	quit()
