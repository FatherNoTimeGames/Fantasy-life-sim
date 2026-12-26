extends RefCounted
## One hamlet. No reference to the display, wall clock or user input.
const ROLES = ["Farmer", "Baker", "Laborer"]
const PHASES = ["Dawn", "Offers", "At work", "Market", "Supper"]
const BREAD = 6
const GRAIN = 3
const LAST_DAY = 7

var people = []
var day = -1
var phase = 0
var village: String
var journal = []
var offers = [0, 0]
var explanations = ["", ""]
var kin: int
var craft: int
var hired = -1
var gratitude: int
var favor = -1
var favor_day = -99
var cash_total = 0
var initial_food = 0
var reaped = 0
var eaten = 0
var missed = 0
var choice = {}
var omit_day = -99
var settled = 0
var rng = RandomNumberGenerator.new()

func _init(world_seed: int, favor_weight := 4, omit_on := -99):
	omit_day = omit_on
	rng.seed = world_seed
	gratitude = favor_weight
	village = ["Alder","Fern","Moss","Willow","Ash"][roll(4)] + ["wick","ford","mere","holt"][roll(3)]
	kin = roll(1)
	craft = roll(1)
	var names = [["Tobin","Oren","Fen"],["Iven","Nell","Alys"],["Mara","Edra","Kit"]]
	for i in 3:
		var p = {
			"name": names[i][roll(2)], "coins": 26 + roll(9) if i < 2 else roll(4),
			"bread": roll(1) if i != 1 else 1 + roll(2),
			"grain": 3 + roll(3) if i < 2 else 0, "hunger": 0,
			"skill": 1 + roll(3), "trait_level": 1 + roll(2),
			"goal": 4 + roll(2) if i < 2 else 8 + roll(5),
			"intent": "Preparing for the day"
		}
		people.append(p)
		cash_total += p.coins
		initial_food += p.grain + p.bread
	while day < 1:
		advance()

func roll(high: int) -> int:
	return rng.randi_range(0, high)

func stamp(d: int) -> String:
	return "Day %d" % d if d > 0 else "Prior %d" % (d + 2)

func note(message: String):
	journal.push_front("%s   ·   %s    %s" % [stamp(day), PHASES[phase], message])

func done() -> bool:
	return day > LAST_DAY

func advance():
	if done():
		return
	match phase:
		0: post_offers()
		1: choose()
		2: work()
		3: trade()
		4: supper()
	phase = (phase + 1) % 5
	if phase == 0:
		day += 1
		hired = -1
		for p in people:
			p.intent = "Week complete" if done() else "Getting ready for work"
		if done():
			note("Week complete. %d missed meals." % missed)
	check_balance()

func post_offers():
	choice = {}
	for i in 2:
		var p = people[i]
		var stock = p.grain if i == 0 else p.bread
		var wage = 5 + int(p.coins >= 27) + int(stock <= 1)
		var reason = "wants more stock"
		if stock >= p.goal:
			reason = "reserve met"
		elif i == 1 and p.grain < 3:
			reason = "too little grain for help"
		elif p.coins < wage + (BREAD if i == 0 else GRAIN):
			reason = "saving for supplies"
		offers[i] = wage if reason == "wants more stock" else 0
		p.intent = "Offers %d coins" % wage if offers[i] else "Working alone"
		explanations[i] = "%s %s · %s" % [p.name, str(wage)+"c" if offers[i] else "passes",reason]
	people[2].intent = "Considering today's work"
	note("   /   ".join(explanations))

func evaluate(remember: bool) -> Dictionary:
	var w = people[2]
	var best = -1
	var scores = [0,0]
	var lines = []
	for i in 2:
		if offers[i] == 0:
			lines.append("%s · no shift" % people[i].name)
			continue
		var urgency = 1 + int(w.coins < w.goal) + w.hunger * 2
		var score = offers[i] * urgency
		var why = "%dc × %d" % [offers[i], urgency]
		if kin == i:
			score += w.trait_level
			why += "  kin +%d" % w.trait_level
		if craft == i:
			score += 1
			why += "  craft +1"
		if remember and favor == i:
			score += gratitude
			why += "  gift +%d" % gratitude
		scores[i] = score
		lines.append("%s   %s  = %d" % [people[i].name, why, score])
		if best < 0 or score > scores[best] or (score == scores[best] and i == posmod(day,2)):
			best = i
	return {"best":best,"lines":lines,"scores":scores}

func job(i: int) -> String:
	return ["Farm","Bakery","No shift"][i if i >= 0 else 2]

func choose():
	choice = evaluate(day != omit_day)
	choice.without = evaluate(false)
	choice.favor = favor
	choice.when = day
	choice.given = favor_day
	hired = choice.best
	var w = people[2]
	choice.reason = "Savings goal met" if w.coins >= w.goal else "Below savings goal"
	choice.reason += " · hunger %d" % w.hunger
	if hired >= 0 and choice.scores[0] == choice.scores[1]:
		choice.reason += " · rotating tie"
	w.intent = "Helping "+people[hired].name if hired >= 0 else "Waiting for work"
	for i in 2:
		people[i].intent = ("Harvesting" if i == 0 else "Baking") + (" with "+w.name if hired == i else " alone")
	note("%s chose %s. %s. %s" % [w.name,job(hired),choice.reason," / ".join(choice.lines)])
	if hired == favor or day - favor_day >= 3:
		favor = -1

# The work phase has exclusive use of the wage and inputs until settlement.
func work():
	var farmer = people[0]
	var baker = people[1]
	var w = people[2]
	var made = []
	for i in 2:
		var p = people[i]
		var units = 2 + int(roll(5) < p.skill) - int(p.hunger >= 2)
		if hired == i:
			units += maxi(0,1 + int(craft == i or w.skill == 3) - int(w.hunger >= 2))
			p.coins -= offers[i]
			w.coins += offers[i]
			settled += 1
		made.append(units)
	var loaves = mini(baker.grain,made[1])
	baker.grain -= loaves
	baker.bread += loaves
	farmer.grain += made[0]
	reaped += made[0]
	for p in people:
		p.intent = "Heading to market"
	var paid = "%s earned %dc at %s." % [w.name,offers[hired],job(hired)] if hired >= 0 else "Both worked alone."
	note("%s %s harvested %d grain. %s baked %d loaves from %d grain." % [paid,farmer.name,made[0],baker.name,loaves,loaves])

func trade():
	var f = people[0]
	var b = people[1]
	var qty = mini(f.grain,mini(maxi(0,5-b.grain),floori(float(b.coins)/GRAIN)))
	b.grain += qty
	f.grain -= qty
	b.coins -= qty * GRAIN
	f.coins += qty * GRAIN
	var sales = []
	for i in ([0,2] if day % 2 == 0 else [2,0]):
		var customer = people[i]
		var target = 2 if i == 0 and customer.coins >= 24 and b.bread >= 4 else 1
		while customer.bread < target and b.bread > 1 and customer.coins >= BREAD:
			customer.coins -= BREAD
			b.coins += BREAD
			customer.bread += 1
			b.bread -= 1
			sales.append(customer.name)
	note("%s bought %d grain for %dc. Bread buyers at %dc each · %s." % [b.name,qty,qty*GRAIN,BREAD,", ".join(sales) if sales else "none"])
	for p in people:
		p.intent = "Ready for supper" if p.bread else "Needs a meal"

func supper():
	var hungry = []
	for i in 3:
		var p = people[i]
		if p.bread == 0:
			for j in 2:
				var donor = people[j]
				if donor.bread > 1 and roll(4) < donor.trait_level + p.hunger + int(i == 2 and j == kin):
					donor.bread -= 1
					p.bread += 1
					if i == 2:
						favor = j
						favor_day = day
					note("%s shared a spare loaf with %s." % [donor.name,p.name])
					break
	# Settle all meals after everyone has had the opportunity to give.
	for p in people:
		if p.bread:
			p.bread -= 1
			p.hunger = 0
			eaten += 1
		else:
			p.hunger += 1
			missed += 1
			hungry.append(p.name)
	note("Everyone ate." if hungry.is_empty() else "Missed supper · "+", ".join(hungry))

func check_balance():
	var coins = 0
	var food = 0
	for p in people:
		assert(p.coins >= 0 and p.grain >= 0 and p.bread >= 0)
		coins += p.coins
		food += p.grain + p.bread
	assert(coins == cash_total)
	assert(food == initial_food + reaped - eaten)
