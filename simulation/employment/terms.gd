extends Resource
## Offer and retention policy. Duration values are simulation days.
const Motivation = preload("../characters/motivations.gd")
const Hiring = preload("hiring.gd")
@export_range(1,14) var review_days := 5
@export_range(1,10) var quiet_days := 4
@export_range(0,5) var max_notice := 2
@export_range(0,5) var wait_days := 2
@export_range(1,5) var pause_days := 2
@export_range(0.2,1.0,0.05) var recurring_need := 0.55
@export_range(0.2,1.0,0.05) var steady_need := 0.75
@export_range(1,12) var payroll_days := 4
@export_range(0.0,5.0,0.25) var switching_cost := 1.5
@export_range(1,6) var poor_shifts := 3

@export_range(0.0,7.0,0.25) var variable_confidence := 3.25
@export_range(0.0,7.0,0.25) var guarantee_confidence := 3.75
@export_range(0.0,7.0,0.25) var premium_output := 4.5

func offer(owner: Dictionary, v: Dictionary, assessment: Dictionary, frequency: float, targeted: bool) -> Dictionary:
	var mode := "Casual"
	var rate: int = v.wage
	var reserve: int = owner.coins / rate
	var confidence: float = assessment.estimate*assessment.reliability - assessment.risk + 0.2*owner.ambition + (assessment.social+assessment.family)*0.12
	var why := "occasional demand"
	if frequency>=recurring_need:
		why = "limited funds or uncertain output"
		if reserve>=2 and confidence>=variable_confidence:
			mode = "Variable"
			why = "recurring work, pay per shift"
			if frequency>=steady_need and reserve>=payroll_days and confidence>=guarantee_confidence:
				mode = "Guaranteed"
				why = "steady need and funded payroll"
				rate -= 1
			if assessment.estimate>=premium_output and reserve>=payroll_days:
				rate += 1
				why += ", skill premium"
			if targeted and reserve>=payroll_days:
				rate += 1
				why += ", recruitment premium"
	var notice := 0 if mode=="Casual" else mini(max_notice,1+int(mode=="Guaranteed"))
	return {"job":v.id,"owner":v.owner,"role":v.role,"mode":mode,"wage":rate,"notice":notice,
		"frequency":frequency,"targeted":targeted,"why":why,"wait":wait_days if not v.tight else 0}

func value(worker: Dictionary, terms: Dictionary, frequency: float, social := {}) -> Dictionary:
	var a := Hiring.worker_score(worker,terms)
	var guarantee: bool = terms.mode=="Guaranteed"
	var casual: bool = terms.mode=="Casual"
	var load_factor := 1.0 if casual else frequency
	var promised: float = terms.wage * (1.0 if guarantee else load_factor)
	var reliability: float = social.get("reliability",clampf(0.88+0.025*worker.disposition,0.65,0.96))
	var income := promised*reliability
	var personal: float = social.get("social",0.0)
	var stability: float = 0.0 if casual else a.security*(0.65 if guarantee else 0.15)*reliability
	var appeal: float = a.interest+a.pursuit+a.family+personal-a.rest
	# A casual offer is valued for today. A continuing offer uses daily equivalents.
	var flexibility := 0.0
	var score: float = income*a.urgency+appeal*load_factor+stability
	if not casual and not guarantee:
		flexibility = maxf(0.0,terms.wage*0.25)*(1.0-load_factor)
	return {"score":score+flexibility,"flexibility":flexibility,"load":load_factor,"income":income,"security":stability,"urgency":a.urgency,
		"family":a.family,"interest":a.interest,"rest":a.rest,"ambition":a.pursuit,
		"promised":promised,"reliability":reliability,"social":personal,"relationship":social.duplicate(true),
		"practical":score+flexibility-(a.family+personal)*load_factor}

func departure(c: Dictionary, worker: Dictionary, owner: Dictionary, busy: bool, wait: int, owed: int) -> String:
	if c.notice==0:
		return "agreed ending"
	if not busy or owner.generosity>=2 or owed>0:
		return "mutual release"
	if c.notice<=wait:
		return "notice"
	if worker.honesty<0 and (worker.hunger>0 or worker.ambition>=2):
		return "breach"
	return "cannot start in time"

func employer_value(owner: Dictionary, terms: Dictionary, assessment: Dictionary, frequency: float, margin: int) -> Dictionary:
	var load_factor := 1.0 if terms.mode=="Casual" else frequency
	var wage: float = terms.wage*(1.0 if terms.mode=="Guaranteed" else load_factor)
	var output: float = assessment.expected*assessment.reliability*load_factor
	var benefit := output*margin
	var pressure := 1.0+clampf((terms.wage*payroll_days-owner.coins)/float(terms.wage*payroll_days),0.0,1.0)
	var practical: float = (benefit-wage)*(pressure if benefit<wage else 1.0)-assessment.risk*load_factor
	var personal: float = (assessment.family+assessment.social)*maxf(0.25,load_factor)
	return {"score":practical+personal,"practical":practical,"benefit":benefit,"cost":wage,
		"output":output,"family":assessment.family,"social":assessment.social,"personal":personal,
		"social_load":maxf(0.25,load_factor),"pressure":pressure,"reliability":assessment.reliability,"relationship":assessment.relationship,
		"risk":assessment.risk*load_factor}
