extends "res://o2/hamlet.gd"
const Route = preload("route.gd")
const Economy = preload("economy.gd")
var cfg: Economy
var route: Route
var plan := {}
var history := {}
var last_visit := {}
var last_market := {}
var work_history := {}
var net_cash := 0
var net_units := {"grain":0,"bread":0}
var start_grain := 0
var baked := 0

func _init(seed_value: int, neutral := false, visible_days := 7, history_days := 2, settings = null):
	# Generate identical residents first. Play prehistory only after the route exists.
	super(seed_value,neutral,visible_days,true,0)
	cfg = settings if settings != null else Economy.new()
	prior_days = history_days
	day = 1-prior_days
	route = Route.new(seed_value,cfg,day)
	for id in WORKERS:
		work_history[id] = {"paid":0,"declined":0,"lost":0,"no_offer":0}
	for p in people.values():
		start_grain += p.grain
	for good in Route.GOODS:
		history[good] = {"local":4.0,"orders":0.0,"visits":0}
	while day < 1:
		advance()

func record(kind: String, actors: Array, message: String, facts := {}):
	note(kind,actors,[message],facts)

func format_event(event: Dictionary) -> String:
	if TEMPLATES.has(event.kind):
		return super.format_event(event)
	return "%s · %s   %s" % [stamp(event.day),PHASES[event.phase],event.args[0]]

func solo_output(job: int) -> int:
	var place: Dictionary = workplaces[job]
	var p: Dictionary = people[place.owner]
	return maxi(1,cfg.solo_batch + int(p.skills[place.role]>=2) - int(p.hunger>=2))

func forecast_weight(owner: Dictionary) -> float:
	return clampf(cfg.intention_weight + owner.disposition*0.1,0.0,1.0)

func forecast(owner: Dictionary, good: String) -> int:
	var h: Dictionary = history[good]
	if not route.intention.has(good):
		return 0
	var weight := forecast_weight(owner)
	return roundi(lerpf(h.orders,route.intention[good],weight))

func post_offers():
	clear_offers()
	plan = {}
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var p: Dictionary = people[place.owner]
		var good: String = place.good
		var stock: int = p[good]
		var base := solo_output(job)
		var full: int = 4+cfg.shift_bonus
		var capacity := full if job == FARM else clampi(p.grain-base,0,full)
		var local := roundi(history[good].local)
		var expected := forecast(p,good)
		var days := route.next_day-day+1
		var target: int = p.goal + local + ceili(float(expected)/days)
		var wage: int = cfg.base_wage + int(stock<=2) - int(p.coins<20)
		var supply := route.local_price("bread" if job==FARM else "grain")
		var reason := "%d in stock + %d solo vs target %d" % [stock,mini(base,p.grain) if job==BAKERY else base,target]
		var why := "hire for expected demand"
		var open := false
		var margin := cfg.grain_price if job==FARM else cfg.loaf_price-cfg.grain_price
		var solo := base if job==FARM else mini(base,p.grain)
		if stock+solo >= target:
			why = "enough without help"
		elif capacity == 0:
			why = "no spare grain"
		elif capacity*margin < wage and stock+solo >= local:
			why = "limited batch cannot cover wage"
		elif p.coins < wage+supply:
			why = "need %dc for pay and supplies, have %dc" % [wage+supply,p.coins]
		else:
			open = true
			vacancies[job] = {"id":job,"owner":p.id,"role":place.role,"wage":wage,"capacity":capacity,
				"tight":stock<=2 or p.coins<20,"base":base,"batch_bonus":cfg.shift_bonus}
		opening_reason[job] = reason+" · "+why
		plan[good] = {"job":job,"open":open,"wage":wage,"stock":stock,"goal":p.goal,"local":local,
			"target":target,"days":days,"estimate":expected,"said":route.intention.get(good,-1),
			"orders":history[good].orders,"weight":forecast_weight(p),"day":day,"why":why}
	publish_openings()

func publish_openings():
	for job in [FARM,BAKERY]:
		var place: Dictionary = workplaces[job]
		var p: Dictionary = people[place.owner]
		var good: String = place.good
		var wage: int = plan[good].wage
		var open: bool = plan[good].open
		p.intent = "Offering %dc" % wage if open else "Working alone"
		note("opening",[p.id],[p.name,"offers %dc" % wage if open else "passes",opening_reason[job]],plan[good].duplicate())
	if day>0:
		stats.vacancies[vacancies.size()] += 1

func work():
	var before: int = people[12].bread
	super.work()
	baked += people[12].bread-before
	finish_work()

func finish_work():
	if day>0:
		for id in WORKERS:
			var reason := "paid"
			if not paid_today.has(id):
				reason = "no_offer" if vacancies.is_empty() else ("declined" if preferences[id].is_empty() else "lost")
			work_history[id][reason] += 1

# Returns the seller's preferred split. A particularly attractive bid can
# displace local sales or draw down reserves, including when the seller is short of cash.
func allocation(p: Dictionary, good: String, local: int, wanted: int, bid: int) -> Dictionary:
	var price := route.local_price(good)
	var pressure := 1.0 if p.coins < cfg.base_wage+price else 0.0
	var incentive: float = bid-price + 0.35*p.ambition + pressure
	var priority: float = cfg.local_preference + 0.4*p.generosity + 0.25*Motivation.value(p,"Security")
	var first := incentive > priority
	var floor_stock := 1 if good=="bread" else 0
	var keep := floor_stock + clampi(roundi(p.goal*0.5+Motivation.value(p,"Security")-incentive),0,p.goal)
	var free := maxi(0,p[good]-floor_stock)
	var export_qty := mini(wanted,maxi(0,p[good]-keep-(0 if first else local)))
	var home := mini(local,free-export_qty)
	return {"home":home,"out":export_qty,"keep":keep,"priority":priority,
		"incentive":incentive,"first":first,"available":p[good],"local":local}

func transfer(seller: Dictionary,buyer: Dictionary,good: String,qty: int,price: int):
	if qty<=0:
		return
	var cost := qty*price
	assert(seller[good]>=qty and buyer.coins>=cost and buyer.id!=seller.id)
	buyer.coins -= cost
	seller.coins += cost
	buyer[good] += qty
	seller[good] -= qty
	var flow := int(seller.id==Route.ID)-int(buyer.id==Route.ID)
	net_units[good] += flow*qty
	net_cash -= flow*cost
	record("sale",[seller.id,buyer.id],"%s bought %d %s from %s for %dc (%dc each)." %
		[buyer.name,qty,good,seller.name,cost,price],
		{"good":good,"quantity":qty,"price":price,"flow":flow,"seller":seller.id,"buyer":buyer.id})

func trade():
	var visiting: bool = day==route.next_day
	if visiting:
		route.arrive(self)
	last_market = {}
	for good in Route.GOODS:
		sell(good,visiting)
	if visiting:
		last_visit = last_market.duplicate(true)
		route.depart(self)
	for p in people.values():
		p.intent = "Ready for supper" if p.bread else "Needs a meal"

func sell(good: String,visiting: bool):
	var grain := good=="grain"
	var p: Dictionary = people[11 if grain else 12]
	var price := route.local_price(good)
	# A cheaper import gets first refusal. Each household buys at most one loaf.
	var incoming: int = route.imports[good] if visiting else 0
	var import_price := maxi(1,price-1)
	var imported := 0
	var customers := []
	var local := 0
	if grain:
		var baker: Dictionary = people[12]
		imported = mini(incoming,mini(maxi(0,cfg.grain_bin-baker.grain),baker.coins/import_price))
		transfer(route.cart,baker,good,imported,import_price)
		local = mini(maxi(0,cfg.grain_bin-baker.grain),baker.coins/price)
		customers.append(baker)
		if baker.grain+local<cfg.grain_bin:
			record("shortfall",[12],"%s can afford %d more grain, short of the %d-unit bin target." % [baker.name,local,cfg.grain_bin])
	else:
		var ids := [11,21,22]
		for i in ids.size():
			var buyer: Dictionary = people[ids[posmod(day+i,ids.size())]]
			if buyer.bread==0 and imported<incoming and buyer.coins>=import_price:
				transfer(route.cart,buyer,good,1,import_price)
				imported += 1
			elif buyer.bread==0 and buyer.coins>=price:
				customers.append(buyer)
			elif buyer.bread==0:
				record("shortfall",[buyer.id],"%s has %dc, below the cheapest available loaf at %dc." %
					[buyer.name,buyer.coins,import_price if imported<incoming else price])
		local = customers.size()
	var bid := price
	var wanted := 0
	var requested := 0
	if visiting:
		var offer: Dictionary = route.offers[good]
		bid = offer.bid
		requested = offer.wanted
		wanted = mini(requested,mini(route.room(),route.cart.coins/bid))
	var split := allocation(p,good,local,wanted,bid)
	var remaining: int = split.home
	for buyer in customers:
		var need := local if grain else 1
		var qty := mini(remaining,need)
		transfer(p,buyer,good,qty,price)
		if qty<need:
			var reason := "Linn took priority" if split.first and split.out>0 else "stock ran short"
			record("shortfall",[buyer.id,p.id],"%s wanted %d %s from %s and got %d · %s." % [buyer.name,need,good,p.name,qty,reason])
		remaining -= qty
	transfer(p,route.cart,good,split.out,bid)
	var h: Dictionary = history[good]
	# The baker also consumes one loaf. Grain requests can include bin refill.
	h.local = lerpf(h.local,float(mini(local,6) if grain else local+1),0.3)
	var why := "local orders only"
	if visiting:
		h.orders = lerpf(h.orders,float(wanted),1.0 if h.visits==0 else 0.5)
		h.visits += 1
		if incoming>0:
			why = "cheaper imports first"
		elif requested==0:
			why = "no outside order"
		elif wanted==0:
			why = "cart or funds exhausted"
		else:
			why = "merchant first" if split.first else "local buyers first"
			if split.out<wanted:
				why += ", reserve" if p[good]>0 else ", sold out"
		split.merge({"day":day,"good":good,"bid":bid,"wanted":wanted,"requested":requested,"incoming":incoming,
			"imported":imported,"estimate":plan[good].estimate,"said":plan[good].said,"why":why,"left":p[good]})
		var terms := "%d at %dc" % [wanted,bid] if wanted else "none"
		var estimate := str(split.estimate) if split.said>=0 else "unknown"
		record("allocation",[p.id,Route.ID],"%s · %s forecast %s, order %s. Sold %d away, %d locally, kept %d. %s." %
			[p.name,good,estimate,terms,split.out,split.home,p[good],why],split.duplicate())
	else:
		split.merge({"day":day,"good":good,"imported":0,"left":p[good],"why":why})
	last_market[good] = split

func check_balance():
	check_local_balance(cash_total+net_cash,initial_food+reaped-eaten+net_units.grain+net_units.bread)
	assert(route.cart.coins>=0 and route.room()>=0)
	assert(route.cart.coins+net_cash==route.initial_purse+route.outside_cash)
	for good in Route.GOODS:
		assert(route.cart[good]>=0 and route.cart[good]+net_units[good]==route.outside_units[good])
	var grain := 0
	for p in people.values():
		grain += p.grain
	assert(grain==start_grain+reaped-baked+net_units.grain)
