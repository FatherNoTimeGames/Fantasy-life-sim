extends SceneTree
const World = preload("res://simulation/hamlet.gd")
const Settings = preload("res://simulation/economy/settings.gd")

func _init():
	var w := World.new(2,false,7,0)
	var f: Dictionary = w.people[11]
	f.grain = 10
	f.ambition = 3
	f.generosity = -3
	f.motivation.values.Security = 0
	var away := w.allocation(f,"grain",8,10,5)
	f.ambition = -3
	f.generosity = 3
	f.motivation.values.Security = 4
	var local := w.allocation(f,"grain",8,10,5)
	assert(away.first and not local.first and away.home<local.home and local.home==8)
	# Holding stock, market and buyer constant, only change the message.
	w.route.next_day = 1
	w.history.grain.orders = 0.0
	f.grain = f.goal+4
	f.disposition = 3
	w.route.intention.grain = 0
	w.post_offers()
	assert(not w.vacancies.has(101))
	w.route.intention.grain = 10
	w.post_offers()
	assert(w.vacancies.has(101) and f.grain>f.goal)
	var estimate := w.forecast(f,"grain")
	f.disposition = -3
	assert(w.forecast(f,"grain")<estimate)
	# Same reports, different hidden market. No knowledge of the future.
	var a := World.new(2,false,7,0)
	var b := World.new(2,false,7,0)
	b.cfg.bread_demand = 0
	b.cfg.grain_demand = 0
	for i in 16:
		a.advance()
		b.advance()
	assert(a.events==b.events)
	a.advance()
	b.advance()
	assert(a.events!=b.events)
	var flows := {}
	for config in ["ordinary","no cash","small cart","poor demand","adverse prices"]:
		var cfg := Settings.new()
		match config:
			"no cash": cfg.purse = 0
			"small cart": cfg.capacity = 1
			"poor demand":
				cfg.bread_demand = 0
				cfg.grain_demand = 0
			"adverse prices":
				cfg.grain_price = 5
				cfg.loaf_price = 4
				cfg.interval = 2
				cfg.base_wage = 14
		for history in [0,2,14]:
			var m := World.new(2,false,90,history,cfg)
			var n := World.new(2,false,90,history,cfg)
			while not m.done():
				var count := m.advance_to_significant()
				assert(count>0)
				for i in count:
					n.advance()
			assert(m.people==n.people and m.events==n.events and m.route.cart==n.route.cart)
			var units := {"grain":0,"bread":0}
			var cash := 0
			var visits := 0
			for e in m.events:
				var facts: Dictionary = e.facts
				if e.kind=="visit":
					visits += 1
					assert(facts.cart.grain+facts.cart.bread<=cfg.capacity)
				elif e.kind=="sale":
					assert(facts.quantity>0 and facts.price>0)
					if facts.flow!=0:
						assert(cfg.purse>0)
						units[facts.good] += facts.quantity*facts.flow
						cash -= facts.quantity*facts.flow*facts.price
						if config=="ordinary":
							flows[[facts.good,facts.flow]] = true
				elif e.kind=="allocation":
					assert(facts.home+facts.out+facts.left==facts.available)
					assert(facts.out<=facts.wanted and facts.wanted<=facts.requested)
					assert(facts.imported<=facts.incoming)
			assert(visits==(90+history)/cfg.interval)
			assert(units==m.net_units and cash==m.net_cash)
			assert(m.eaten+m.missed==4*(90+history))
			# Continuing agreements count paid days separately from worked shifts.
			for k in ["no_offer","declined","lost"]:
				assert(m.work_history[21][k]+m.work_history[22][k]==m.stats[k])
			if history==2:
				print(config," · seed 2 over 90 days · paid ",m.stats.paid,", missed incl prior ",m.missed)
	assert(flows.size()==4)
	print("Forecast isolation, allocation, jumps, trade limits and reconciliation passed.")
	quit()
