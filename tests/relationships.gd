extends SceneTree
const World = preload("res://simulation/hamlet.gd")
const Social = preload("res://simulation/characters/relationships.gd")
const Hiring = preload("res://simulation/employment/hiring.gd")

func _init():
	var settings := Social.new()
	settings.prior_contact_chance = 0.0
	var w := World.new(2,false,7,0,null,null,settings)
	var seller: Dictionary = w.people[12]
	var customer: Dictionary = w.people[22]
	seller.disposition = -3
	customer.disposition = 3
	assert(w.social.relation(12,22).is_empty())
	var n: int = w.events.size()
	var cash: int = seller.coins+customer.coins
	w.transfer(seller,customer,"bread",1,w.cfg.loaf_price)
	assert(w.events.size()==n+1 and seller.coins+customer.coins==cash)
	assert(w.social.relation(12,22).is_empty() and not w.social.impression(12,22,w.day).is_empty())
	var i: Dictionary = w.social.impression(12,22,w.day)
	assert(not "name_known" in i and i.description=="Regular customer")
	w.social.expire(w.day+settings.impression_days)
	assert(w.social.impression(12,22,w.day+settings.impression_days).is_empty())
	# Generated events do not change wealth, skills, needs or kinship.
	var a := World.new(2,false,7,0,null,null,settings)
	var b := World.new(2,false,7,0)
	assert(a.people==b.people and a.rng.state==b.rng.state and a.cash_total==b.cash_total)
	assert(a.social.relation(12,22).is_empty())
	for e in b.events:
		assert(e.kind=="history" and e.facts.origin=="generated" and e.day<b.day)
	# Repeated commerce gives an asymmetric path to acquaintance; ordinary purchases cap at limited goodwill.
	var sr := Social.new()
	var asymmetric := false
	for encounter in 50:
		sr.observe(seller,customer,"sale",encounter,encounter,0.5,false,false,"Regular customer")
		sr.observe(customer,seller,"sale",encounter,encounter,0.5,false,false,"Local baker")
		if sr.relation(12,22).is_empty() and not sr.relation(22,12).is_empty():
			asymmetric = true
	assert(asymmetric)
	var regular := sr.affection(sr.relation(12,22))
	assert(regular>0 and regular<=12 and not sr.relation(12,22).name_known)
	# Add varied ordinary encounters. No automatic variety bonus.
	for encounter in 20:
		sr.observe(seller,customer,"attendance",encounter,encounter,1.0,true,true)
		sr.observe(seller,customer,"gift",encounter,encounter,1.0,true,true)
	assert(sr.affection(sr.relation(12,22))>regular+30)
	assert(sr.relation(12,22).name_known and sr.relation(22,12).affection_parts.size()==1)
	assert(sr.relation(12,22).recent.size()<=Social.RECENT_LIMIT)
	# Direct payment evidence outweighs a trusting personality and affection.
	customer.generosity = 3
	for k in 20:
		sr.observe(customer,seller,"gift",k,k,1.0,true,true)
		sr.observe(customer,seller,"payment",k,k,-1.0,true,true)
	var late := sr.probability(customer,12,"payment")
	assert(late<0.35 and sr.trust(sr.relation(22,12))<0 and sr.affection(sr.relation(22,12))>0)
	sr.observe(customer,seller,"repayment",50,50,1.0,true,true)
	assert(sr.relation(22,12).evidence.payment.count==20 and sr.probability(customer,12,"payment")<0.35)
	var reliable := Social.new()
	for k in 20:
		reliable.observe(customer,seller,"payment",k,k,1.0,true,true)
	assert(reliable.probability(customer,12,"payment")>0.9)
	var t := {"owner":12,"role":"Bakery","wage":9,"mode":"Guaranteed"}
	var low := t.duplicate()
	low.wage = 7
	customer.hunger = 2
	var late_offer := w.rules.value(customer,t,1.0,sr.view(customer,12,"payment"))
	var reliable_offer := w.rules.value(customer,low,1.0,reliable.view(customer,12,"payment"))
	assert(reliable_offer.score>late_offer.score)
	# Constant actual skill/hidden honesty does not enter an estimate. Attendance can be reliable with low output.
	var assessment := Hiring.assessment(seller,{"id":22,"claim":2,"strength":2,"charisma":3,"persuasion":2},
		{"role":"Bakery","capacity":6,"tight":false,"batch_bonus":2},{"count":3,"total":9,"last_event":5},
		false,sr.view(seller,22,"attendance"),sr.probability(seller,22,"claim"))
	assert(assessment.expected<4 and assessment.reliability>0.9)
	# Private calculations create no relationships; a willing application produces contact only at resolution.
	w = World.new(2,false,7,0,null,null,settings)
	var baseline: Dictionary = w.social.ties.duplicate(true)
	w.advance()
	w.advance()
	assert(w.social.ties==baseline)
	w.advance()
	for id in w.application:
		for job in w.application[id]:
			var opt: Dictionary = w.application[id][job]
			if opt.willing or opt.terms.targeted:
				assert(not w.social.relation(id,opt.terms.owner).is_empty())
				assert(not w.social.relation(opt.terms.owner,id).is_empty())
	var changed := World.new(16,false,7)
	var did_change := false
	while not changed.done():
		changed.advance()
		for job in changed.matching.get("affection_changed",[]):
			assert(changed.matching.by_job.get(job,-1)!=changed.matching.without_affection.get(job,-1))
			did_change = true
	assert(did_change)
	settings.affection_weight = 0.0
	var no_affection := World.new(16,false,7,2,null,null,settings)
	while not no_affection.done():
		no_affection.advance()
		assert(no_affection.matching.get("affection_changed",[]).is_empty())
	print("Sparse contact, asymmetric acquaintance, bounded gains, trust and wage predictions passed.")
	quit()
