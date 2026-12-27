extends RefCounted
## Pure decision rules. No scenes, RNG, inventory changes or global NPC scan.
const Motivation = preload("../characters/motivations.gd")

static func strength_bonus(role: String, strength: int) -> int:
	return int(role == "Farm" and strength >= 4)

static func claim(worker: Dictionary, role: String) -> int:
	var skill: int = worker.skills[role]
	# Only exaggerate real ability, never invent qualifications.
	var pressure := int(worker.coins < worker.goal) + int(worker.hunger > 0)
	return mini(4, skill + int(worker.honesty < 0 and pressure + worker.ambition >= 1))

static func worker_score(worker: Dictionary, vacancy: Dictionary) -> Dictionary:
	if worker.has("motivation"):
		var security := Motivation.value(worker,"Security")
		var family_value := Motivation.value(worker,"Family")
		var hunger := mini(2,worker.hunger)
		var savings := float(security) * 0.5 if worker.coins < worker.goal else 0.0
		var urgency := 1.0 + savings + hunger
		var pay: float = vacancy.wage * urgency
		var family := family_value if worker.kin == vacancy.owner else 0
		var interest := Motivation.interest(worker,vacancy.role)
		var pursuit: int = maxi(0,worker.ambition)
		var rest: int = 7 + maxi(0,-worker.ambition)
		return {"pay":pay,"urgency":urgency,"family":family,"interest":interest.score,
			"pursuit":pursuit,"rest":rest,"score":pay+family+interest.score+pursuit-rest,
			"security":security,"savings":savings,"hunger":hunger,"family_value":family_value,
			"interest_detail":interest}
	var urgency: int = 1 + int(worker.coins < worker.goal) + mini(2, worker.hunger)
	var pay: int = vacancy.wage * urgency
	var family := 3 if worker.kin == vacancy.owner else 0
	var interest: int = worker.skills[vacancy.role] - 2
	var pursuit: int = maxi(0, worker.ambition)
	var rest: int = 7 + maxi(0, -worker.ambition)
	return {"pay": pay, "urgency": urgency, "family": family, "interest": interest,
		"pursuit": pursuit, "rest": rest, "score": pay + family + interest + pursuit - rest}

static func assessment(owner: Dictionary, applicant: Dictionary, vacancy: Dictionary, evidence: Dictionary, neutral := false, social := {}, claim_trust := -1.0) -> Dictionary:
	# Only communicated or observed facts enter here. No applicant skills, honesty,
	# private motives or hunger are passed to this function.
	var expertise: int = owner.skills[vacancy.role]
	var belief: float = (0.88+0.025*owner.disposition) if claim_trust<0.0 else claim_trust
	var credibility := clampf(0.45 + 1.6*(belief-0.88) + 0.06 * (applicant.charisma - 3)
		+ 0.06 * (applicant.persuasion - 2) - 0.08 * (expertise - 2), 0.1, 0.9)
	var strength: int = strength_bonus(vacancy.role, applicant.strength)
	var estimate := lerpf(2.0, float(applicant.claim), credibility) + strength + float(vacancy.get("batch_bonus",0))
	var count: int = evidence.get("count", 0)
	if count:
		# Firsthand comparable output already includes strength. Blend rather than add.
		estimate = lerpf(estimate, float(evidence.total) / count, minf(0.9, count * 0.35))
	var expected := minf(estimate, vacancy.capacity)
	var risk_weight: float = 0.6 + 0.3 * int(vacancy.tight)
	var risk: float = risk_weight / (1 + count)
	var family := 1.5 if owner.kin == applicant.id else 0.0
	if owner.has("motivation"):
		family = 0.75 * Motivation.value(owner,"Family") if owner.kin == applicant.id else 0.0
	var reliability: float = social.get("reliability",clampf(0.88+0.025*owner.disposition,0.65,0.96))
	var personal: float = social.get("social",0.0)
	var practical := expected * reliability * float(vacancy.get("margin",3)) - risk
	var score := practical + family + personal
	if neutral:
		score = 0.0
	return {"credibility": credibility, "strength": strength, "estimate": estimate,
		"expected": expected, "risk": risk, "family": family, "count": count,
		"score": score, "neutral": neutral, "evidence": evidence.duplicate(true), "reliability":reliability,
		"social":personal,"practical":practical,"relationship":social.duplicate(true),"claim_trust":belief}

static func ranked(ids: Array, scores: Dictionary, day: int) -> Array:
	var ordered := ids.duplicate()
	ordered.sort()
	if ordered.size() > 1:
		var offset := posmod(day,ordered.size())
		ordered = ordered.slice(offset) + ordered.slice(0,offset)
	var priority := ordered.duplicate()
	ordered.sort_custom(func(a,b):
		if is_equal_approx(float(scores[a]),float(scores[b])):
			return priority.find(a) < priority.find(b)
		return scores[a] > scores[b])
	return ordered

static func match_shifts(employers: Array, rankings: Dictionary, preferences: Dictionary) -> Dictionary:
	# Employer-proposing deferred acceptance, limited to the current local vacancy pool.
	# Each employer tries each willing applicant at most once.
	var queue := employers.duplicate()
	queue.sort()
	var cursor := {}
	var by_worker := {}
	var by_job := {}
	var proposals := []
	var head := 0
	while head < queue.size():
		var job = queue[head]
		head += 1
		var index: int = cursor.get(job,0)
		if index >= rankings[job].size():
			continue
		var worker = rankings[job][index]
		cursor[job] = index + 1
		var prior: int = by_worker.get(worker,-1)
		var accepted: bool = prior == -1 or preferences[worker].find(job) < preferences[worker].find(prior)
		proposals.append({"job":job,"worker":worker,"prior":prior,"accepted":accepted})
		if accepted:
			if prior != -1:
				by_job.erase(prior)
				queue.append(prior)
			by_worker[worker] = job
			by_job[job] = worker
		else:
			queue.append(job)
	return {"by_job":by_job,"by_worker":by_worker,"proposals":proposals}
