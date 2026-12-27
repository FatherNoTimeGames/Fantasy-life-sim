extends "res://o2b1/refined_observer.gd"
const TradeWorld = preload("hamlet.gd")
const Settings = preload("economy.gd")
@export var economy: Settings = Settings.new()

func _ready():
	individual_motivations = true
	super._ready()

func create_world():
	return TradeWorld.new(current_seed,neutral_hiring,observation_days,history_days,economy)

func build():
	super.build()
	for i in 3:
		var b: Button = buttons[["decision","person","journal"][i]]
		b.position.x = 43+i*133
		b.size.x = 125
	button("market","Market",Rect2(442,222,125,50),open_tab.bind(3))
	button("visit","Next visit",Rect2(399,651,151,37),next_visit)
	labels.page.size.x = 340
	for id in ["market","visit"]:
		buttons[id].add_theme_font_size_override("font_size",text_pixels)

func next_visit():
	running = false
	elapsed = 0
	var target: int = world.route.next_day
	while not world.done() and world.route.next_day==target:
		world.advance()
		tick += 1
	open_tab(3)

func refresh():
	super.refresh()
	labels.title.text = world.village+" · O2b.1.2"
	if world.route.next_day>world.last_day and buttons.visit.has_focus():
		buttons.market.grab_focus()
	buttons.visit.disabled = world.route.next_day>world.last_day
	if tab==1:
		labels.page.text = "Observer · "+("Neutral rankings" if neutral_hiring else "Normal hiring")

func person_view():
	super.person_view()
	if selected<2:
		return
	var id: int = IDS[selected]
	var h: Dictionary = world.work_history[id]
	var lines := ["WORK · VISIBLE DAYS", "Paid %d · No openings %d" % [h.paid,h.no_offer],
		"Declined all %d · Lost out %d" % [h.declined,h.lost],
		"Longest unpaid stretch: %d days" % world.longest_jobless.get(id,0)]
	for i in lines.size():
		var l: Label = sheet_labels[2*SHEET_ROWS+11+i]
		l.text = lines[i]
		l.add_theme_color_override("font_color",GOLD if i==0 else PALE)

func decision_view():
	super.decision_view()
	if world.day==1 and world.phase==0:
		detail_lines[3] = "Local prices · loaf %dc, grain %dc. Wages are paid once at the end of work." % [economy.loaf_price,economy.grain_price]
		detail_lines.append("Open Market for stock targets and trade. Next visit runs to Linn’s next stop and pauses after sales.")
		detail_lines.append("Linn returns every %d days. The next visit is on %s." % [economy.interval,world.stamp(world.route.next_day)])
	elif world.phase==1:
		for good in ["grain","bread"]:
			detail_lines.append(plan_text(good))
	elif selected<2 and world.vacancies.has(JOBS[selected]):
		detail_lines.append("Each helper’s estimated and actual output includes a batch bonus of %d units, subject to capacity." % economy.shift_bonus)

func plan_text(good: String) -> String:
	var p: Dictionary = world.plan[good]
	if p.said<0:
		return "%s · target %d = reserve %d + local %d. No previous visit, so no extra stock planned yet." % [good.capitalize(),p.target,p.goal,p.local]
	var basis := "past orders %.1f, Linn said %d (%.0f%% weight)" % [p.orders,p.said,p.weight*100]
	return "%s · target %d = reserve %d + local %d + trade %d · expect %d · markets until visit %d · %s" % [
		good.capitalize(),p.target,p.goal,p.local,p.target-p.goal-p.local,p.estimate,p.days,basis]

func market_view():
	var r = world.route
	var c: Dictionary = r.cart
	labels.heading.text = "Linn’s route · "+("visits complete" if r.next_day>world.last_day else "next stop "+world.stamp(r.next_day))
	detail_lines.append("Cart · %d / %d units · %d grain · %d bread · %dc   |   Hamlet prices · grain %dc · bread %dc" %
		[economy.capacity-r.room(),economy.capacity,c.grain,c.bread,c.coins,economy.grain_price,economy.loaf_price])
	detail_lines.append("Linn hopes to buy about %d grain and %d bread next time. These quantities can change." %
		[r.intention.grain,r.intention.bread] if not r.intention.is_empty() else "First visit pending. Neither shopkeeper has heard a purchase estimate yet.")
	if world.plan.is_empty():
		detail_lines.append("Step through dawn to see each shopkeeper’s plan.")
	else:
		detail_lines.append("Plans at dawn · "+world.stamp(world.decision_day))
		for good in ["grain","bread"]:
			detail_lines.append(plan_text(good))
	if world.last_visit.is_empty():
		detail_lines.append("Next visit advances through all intervening phases, then pauses after the market.")
		return
	detail_lines.append("Last visit · "+world.stamp(world.last_visit.grain.day)+"   |   Previous intention → local forecast → affordable order → actual purchase")
	for good in ["grain","bread"]:
		var s: Dictionary = world.last_visit[good]
		detail_lines.append("%s · %s → %s → %d → %d   |   Sold locally %d · imported %d · owner kept %d · %s" %
			[good.capitalize(),str(s.said) if s.said>=0 else "—",str(s.estimate) if s.said>=0 else "—",s.wanted,s.out,s.home,s.imported,s.left,s.why])
	for good in ["grain","bread"]:
		var s: Dictionary = world.last_visit[good]
		var o: Dictionary = r.offers[good]
		var owner = world.people[11 if good=="grain" else 12]
		detail_lines.append("%s · %s   |   Away demand %d · Linn sold %d away · brought %d for local sale" %
			[good.capitalize(),owner.name,o.market,o.sold,s.incoming])
		var order := "Linn sought %d at %dc, could take %d after cart and cash limits." % [s.requested,s.bid,s.wanted] if s.requested else "No bid from Linn."
		detail_lines.append("Owner had %d · local requests %d · %s" % [s.available,s.local,order])
		detail_lines.append("Export incentive %.2f (premium, ambition, cash pressure) vs local priority %.2f (generosity, security). Protect %d from export." %
			[s.incentive,s.priority,s.keep] if s.wanted>0 else "No export competition. "+s.why.capitalize()+".")
	detail_lines.append("Hamlet trade since generation · net %dc · %d grain · %d bread. Includes prior days." %
		[world.net_cash,world.net_units.grain,world.net_units.bread])
	detail_lines.append("Journal records sales, external transfers and the announcements made at each departure.")
