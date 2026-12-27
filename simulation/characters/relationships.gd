extends Resource
## Directional observations. These records contain personal evidence, not money or craft skill.
@export_range(1,14) var impression_days := 3
@export_range(1.0,40.0,1.0) var familiarity_threshold := 16.0
@export_range(0.0,1.0,0.05) var prior_contact_chance := 0.35
@export_range(0.0,12.0,0.25) var affection_weight := 6.0
@export_range(0.5,8.0,0.5) var trust_prior_weight := 3.0
const AFFECTION_CAP := {"sale":12.0,"application":5.0,"attendance":22.0,"payment":12.0,
	"gift":55.0,"shared":30.0,"promise":18.0,"breach":25.0,"repayment":8.0}
const FAMILIARITY_GAIN := {"sale":6.0,"application":20.0,"attendance":12.0,"payment":4.0,
	"gift":22.0,"shared":25.0,"promise":12.0,"breach":10.0,"repayment":8.0}
const TRUST_KIND := {"attendance":"attendance","payment":"payment","promise":"general",
	"breach":"commitment","repayment":"repayment"}
const RECENT_LIMIT := 6
var ties := {} # observer -> subject -> record
var impressions := {} # observer -> subject -> temporary evidence
var entered := 0

func relation(observer: int, subject: int) -> Dictionary:
	return ties.get(observer,{}).get(subject,{})

func impression(observer: int, subject: int, day: int) -> Dictionary:
	var i: Dictionary = impressions.get(observer,{}).get(subject,{})
	return i if not i.is_empty() and i.expires>day else {}

func expire(day: int):
	for observer in impressions.keys():
		for subject in impressions[observer].keys():
			if impressions[observer][subject].expires<=day:
				impressions[observer].erase(subject)
		if impressions[observer].is_empty():
			impressions.erase(observer)

func affection(r: Dictionary) -> float:
	var result := 0.0
	for amount in r.get("affection_parts",{}).values():
		result += amount
	return clampf(result,-100.0,100.0)

func counts(r: Dictionary, exclude := "") -> Vector2:
	var result := Vector2.ZERO
	for kind in r.get("evidence",{}):
		if kind!=exclude and not (exclude=="claim" and kind=="attendance"):
			var e: Dictionary = r.evidence[kind]
			result += Vector2(e.good,e.bad)
	return result

func trust(r: Dictionary) -> float:
	var all := counts(r)
	return 100.0*(all.x-all.y)/(all.x+all.y+trust_prior_weight)

func probability(person: Dictionary, subject: int, context: String) -> float:
	# General evidence excludes the evidence already used for this question.
	var r := relation(person.id,subject)
	var other := counts(r,context)
	var prior := clampf(0.88+0.025*person.disposition,0.65,0.96)
	var background := (prior*trust_prior_weight+other.x)/(trust_prior_weight+other.x+other.y)
	var e: Dictionary = r.get("evidence",{}).get(context,{})
	var good: float = e.get("good",0.0)
	var bad: float = e.get("bad",0.0)
	# An unrelated impression supplies a weak prior. Direct evidence can overpower it.
	return clampf((background*trust_prior_weight+good)/(trust_prior_weight+good+bad),0.02,0.995)

func view(person: Dictionary, subject: int, context: String) -> Dictionary:
	var r := relation(person.id,subject)
	var like := affection(r)
	var weight: float = affection_weight*(1.0+0.12*person.generosity)
	return {"affection":like,"social":weight*like/100.0,"trust":trust(r),
		"reliability":probability(person,subject,context),"baseline":clampf(0.88+0.025*person.disposition,0.65,0.96),
		"familiarity":r.get("familiarity",0.0),"known":not r.is_empty(),"last_event":r.get("last_event",-1)}

func observe(person: Dictionary, subject: Dictionary, kind: String, event: int, day: int,
		quality := 1.0, meaningful := false, name_known := false, description := "", context := "") -> Dictionary:
	assert(person.id!=subject.id and AFFECTION_CAP.has(kind))
	var r := relation(person.id,subject.id)
	if r.is_empty():
		var i := impression(person.id,subject.id,day)
		var previous: float = i.get("familiarity",0.0)
		var fam: float = previous+FAMILIARITY_GAIN[kind]*(1.0-previous/100.0)
		var threshold: float = familiarity_threshold*(1.0-0.10*person.disposition)
		if not meaningful and fam<threshold:
			if not impressions.has(person.id):
				impressions[person.id] = {}
			impressions[person.id][subject.id] = {"familiarity":fam,"description":description if description!="" else "Familiar face",
				"expires":day+impression_days,"last_event":event}
			return {}
		r = {"familiarity":previous,"affection_parts":{},"evidence":{},"name_known":false,
			"description":description if description!="" else "Acquaintance","recent":[],"last_event":event}
		if not ties.has(person.id):
			ties[person.id] = {}
		ties[person.id][subject.id] = r
		if impressions.has(person.id):
			impressions[person.id].erase(subject.id)
		entered += 1
	var before := Vector3(affection(r),trust(r),r.familiarity)
	var old: float = r.affection_parts.get(kind,0.0)
	var cap: float = AFFECTION_CAP[kind]
	var response := clampf(quality,-1.0,1.0)
	var openness: float = 1.0+0.12*person.generosity
	var urgency := 1.0+0.35*mini(person.hunger,2) if kind=="gift" else 1.0
	var delta: float = 0.26*cap*openness*urgency*response
	# Diminish toward a category ceiling, allowing later contrary experiences to revise it.
	var space := cap-old if response>=0 else cap+old
	r.affection_parts[kind] = clampf(old+delta*space/cap,-cap,cap)
	r.familiarity += FAMILIARITY_GAIN[kind]*(1.0-r.familiarity/100.0)*0.55
	r.name_known = r.name_known or name_known
	if TRUST_KIND.has(kind):
		var key: String = context if context!="" else TRUST_KIND[kind]
		if not r.evidence.has(key):
			r.evidence[key] = {"good":0.0,"bad":0.0,"count":0}
		var e: Dictionary = r.evidence[key]
		# Bound effective evidence so decades of ordinary success do not prevent revision.
		if e.good+e.bad>=12.0:
			e.good *= 11.0/12.0
			e.bad *= 11.0/12.0
		var fraction := (response+1.0)/2.0
		e.good += fraction
		e.bad += 1.0-fraction
		e.count += 1
	r.last_event = event
	var after := Vector3(affection(r),trust(r),r.familiarity)
	var change := {"event":event,"kind":kind,"delta":after-before}
	r.recent.append(change)
	if r.recent.size()>RECENT_LIMIT:
		r.recent.pop_front()
	return change

func descriptor(r: Dictionary, subject: Dictionary) -> String:
	return subject.name if r.get("name_known",false) else r.get("description","Acquaintance")
