extends SceneTree
const Old = preload("res://o2/hamlet.gd")
const New = preload("res://o2b12/hamlet.gd")

func _init():
	var args := OS.get_cmdline_user_args()
	var count := int(args[0]) if args.size() else 500
	for updated in [false,true]:
		var results := {}
		for days in [7,30,90]:
			results[days] = {}
		for seed_value in range(1,count+1):
			# No decision depends on the end date. Sample the same run at all three horizons.
			var w = New.new(seed_value,false,90) if updated else Old.new(seed_value,false,90,true)
			var starting := [w.people[11].coins,w.people[12].coins]
			var missed: int = w.missed
			var t := {"local":0,"grain_out":0,"bread_out":0,"grain_in":0,"bread_in":0,
				"away_units":0,"away_cash":0,"error":0,"forecasts":0,"below":0,"displaced":0}
			for d in range(1,91):
				var start: int = w.events.size()
				for i in 6:
					w.advance()
				for i in range(start,w.events.size()):
					var event: Dictionary = w.events[i]
					var f: Dictionary = event.facts
					match event.kind:
						"grain": t.local += f.quantity
						"bread": t.local += 1
						"sale":
							if f.flow==0:
								t.local += f.quantity
							else:
								t[f.good+("_in" if f.flow>0 else "_out")] += f.quantity
						"external":
							t.away_cash += f.coins
							t.away_units -= f.units
						"allocation":
							if f.said>=0:
								t.error += absi(f.estimate-f.wanted)
								t.forecasts += 1
							t.displaced += int(f.out>0 and f.home<f.local and f.first)
				t.below += int(w.people[11].grain<w.people[11].goal)+int(w.people[12].bread<w.people[12].goal)
				if results.has(d):
					var sums: Dictionary = results[d]
					var row := t.duplicate()
					for k in ["paid","lost","declined","no_offer","contested","employed_hungry"]:
						row[k] = w.stats[k]
					assert(row.paid+row.lost+row.declined+row.no_offer==2*d)
					row.missed = w.missed-missed
					row.jobless = int(w.last_job.size()<2)
					row.week_out = int(w.longest_jobless.get(21,0)>=7 or w.longest_jobless.get(22,0)>=7)
					row.farm_net = w.people[11].coins-starting[0]
					row.baker_net = w.people[12].coins-starting[1]
					row.farm_stock = w.people[11].grain
					row.baker_stock = w.people[12].bread
					row.broke = int(w.people[12].coins<3)
					for k in row:
						sums[k] = sums.get(k,0)+row[k]
		for days in results:
			print("O2b.1.2" if updated else "O2b.1.1"," · ",count," seeds · ",days," days ",JSON.stringify(results[days]))
	quit()
