extends Resource
## Offer and retention policy. Duration values are simulation days.
const Motivation = preload("res://o2/motivations.gd")
const Hiring = preload("res://o2/hiring.gd")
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
	var confidence: float = assessment.estimate - assessment.risk + 0.2*owner.ambition + 0.15*owner.disposition
	var why := "occasional demand"
	if frequency>=recurring_need:
		why = "limited funds or uncertain output"
		var weak_record: bool = assessment.count>=poor_shifts and float(assessment.evidence.total)/assessment.count<v.batch_bonus+2
		if weak_record:
			why = "low observed output, one shift only"
		elif reserve>=2 and confidence>=variable_confidence:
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

func value(worker: Dictionary, terms: Dictionary, frequency: float) -> Dictionary:
	var a := Hiring.worker_score(worker,terms)
	var guarantee: bool = terms.mode=="Guaranteed"
	var casual: bool = terms.mode=="Casual"
	var load_factor := 1.0 if casual else frequency
	var income: float = terms.wage * (1.0 if guarantee else load_factor)
	var stability: float = 0.0 if casual else a.security*(0.65 if guarantee else 0.15)
	var appeal: float = a.interest+a.pursuit+a.family-a.rest
	# A casual offer is valued for today. A continuing offer uses daily equivalents.
	var flexibility := 0.0
	var score: float = income*a.urgency+appeal*load_factor+stability
	if not casual and not guarantee:
		flexibility = maxf(0.0,terms.wage*0.25)*(1.0-load_factor)
	return {"score":score+flexibility,"flexibility":flexibility,"load":load_factor,"income":income,"security":stability,"urgency":a.urgency,
		"family":a.family,"interest":a.interest,"rest":a.rest,"ambition":a.pursuit}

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
