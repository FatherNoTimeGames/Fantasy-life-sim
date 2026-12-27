extends SceneTree
const Old = preload("res://o2b12/hamlet.gd")
const New = preload("res://o2b13/hamlet.gd")
var examples := {}

func _init():
	var args := OS.get_cmdline_user_args()
	var count := int(args[0]) if args.size() else 500
	for updated in [true,false]:
		var totals := {7:{},30:{},90:{}}
		for seed_value in range(1,count+1):
			var w = New.new(seed_value,false,90) if updated else Old.new(seed_value,false,90)
			var cash := [w.people[11].coins,w.people[12].coins]
			var missed: int = w.missed
			var fresh := {}
			for owner in [11,12]:
				for id in [21,22]:
					fresh[[owner,id]] = true
			for prior in w.events:
				if prior.kind=="paid":
					fresh.erase(prior.actors)
			var metrics := {"unknown":fresh.size(),"new_pairs":0,"wages":0,"ended":0,"duration":0,
				"direct":0,"pauses":0,"unpaid":0,"repaid":0,"worked":0,"changes":0,"starts":0,"guaranteed idle":0,"variable idle":0}
			for d in range(1,91):
				var start: int = w.events.size()
				for i in 6:
					w.advance()
				for i in range(start,w.events.size()):
					var e: Dictionary = w.events[i]
					var f: Dictionary = e.facts
					match e.kind:
						"paid":
							metrics.worked += 1
							if fresh.erase(e.actors):
								metrics.new_pairs += 1
							if not updated:
								metrics.wages += f.wage
						"payroll":
							metrics.wages += f.paid
							metrics.pauses += int(f.result=="suspended")
							if f.result.ends_with("idle"):
								metrics[f.result] = metrics.get(f.result,0)+1
						"repayment":
							metrics.repaid += f.amount
							metrics.wages += f.amount
						"arrears": metrics.unpaid += f.short
						"agreement":
							var action: String = f.action
							if action=="started":
								metrics.starts += 1
								action = f.terms.mode
								metrics.direct += int(f.terms.targeted)
							if action in ["breach","mutual release","notice completed","agreed ending"]:
								metrics.changes += int(f.reason.begins_with("accepted "))
								metrics.ended += 1
								metrics.duration += f.days
							metrics[action] = metrics.get(action,0)+1
							if not examples.has(action):
								examples[action] = [seed_value,w.format_event(e)]
				if not totals.has(d):
					continue
				var row := metrics.duplicate()
				for key in ["lost","declined","no_offer","contested"]:
					row[key] = w.stats[key]
				row.paid = w.work_history[21].paid+w.work_history[22].paid
				assert(row.worked+row.lost+row.declined+row.no_offer+row["guaranteed idle"]+row["variable idle"]+row.pauses==d*2)
				row.missed = w.missed-missed
				row.excluded = int(w.last_job.size()<2)
				row.week_out = int(w.longest_jobless.get(21,0)>=7 or w.longest_jobless.get(22,0)>=7)
				row.farm_net = w.people[11].coins-cash[0]
				row.baker_net = w.people[12].coins-cash[1]
				row.losses = int(row.farm_net<0)+int(row.baker_net<0)
				if updated:
					row.owed = w.ledger.total()
					row.active = w.active.size()
					for c in w.active.values():
						row.age = row.get("age",0)+d+1-c.start
				for key in row:
					totals[d][key] = totals[d].get(key,0)+row[key]
		for d in totals:
			print("O2b.1.3" if updated else "O2b.1.2"," · ",count," seeds · ",d," days ",JSON.stringify(totals[d]))
	print(examples)
	quit()
