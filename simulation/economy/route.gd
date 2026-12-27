extends RefCounted
## A single short circuit. Only the merchant sees the destination market.
const GOODS = ["grain","bread"]
const ID = 31
const Settings = preload("settings.gd")
var cfg: Settings
var random := RandomNumberGenerator.new()
var cart := {"id":ID,"name":"Linn","coins":0,"grain":0,"bread":0}
var next_day: int
var intention := {}
var offers := {}
var imports := {}
var sold := {}
var outside_cash := 0
var outside_units := {"grain":0,"bread":0}
var initial_purse: int

func _init(seed_value: int, settings, start: int):
	cfg = settings
	random.seed = seed_value * 7919 + 37
	initial_purse = cfg.purse
	cart.coins = initial_purse
	next_day = start + cfg.interval - 1

func room() -> int:
	return cfg.capacity - cart.grain - cart.bread

func local_price(good: String) -> int:
	return cfg.grain_price if good == "grain" else cfg.loaf_price

func arrive(world):
	# Settle last trip's cargo. The destination has a bounded number of buyers.
	offers = {}
	imports = {}
	sold = {}
	for good in GOODS:
		var normal: int = cfg.grain_demand if good == "grain" else cfg.bread_demand
		var demand := random.randi_range(0,2*normal)
		var price := local_price(good)
		var resale := price + (3 if demand > normal else 1)
		var qty := mini(cart[good],demand)
		sold[good] = qty
		external(world,good,-qty,resale)
		# On a glut, acquire a small lot for sale in the hamlet. No round-tripping.
		var supply := random.randi_range(1,4)
		var cheap := maxi(1,price-2)
		var inbound := random.randi_range(1,100) <= cfg.import_chance and demand <= normal
		if inbound:
			external(world,good,mini(supply,mini(room(),cart.coins/cheap)),cheap)
		imports[good] = cart[good] if inbound else 0
		var bid := maxi(1,price + (2 if demand > normal else -1))
		var wanted := 0 if inbound else maxi(0,demand-cart[good])
		offers[good] = {"wanted":wanted,"bid":bid,"market":demand,"sold":qty}
		world.record("route",[ID],"Linn saw demand for %d %s away, sold %d and returned with %d. %s" %
			[demand,good,qty,cart[good],"Selling locally." if inbound else "Seeking up to %d at %dc." % [wanted,bid]],offers[good].duplicate())

func external(world,good: String,change: int,price: int):
	if change == 0:
		return
	var cash := -change*price
	cart[good] += change
	cart.coins += cash
	outside_cash += cash
	outside_units[good] += change
	world.record("external",[ID],"Away market · Linn %s %d %s for %dc." %
		["bought" if change>0 else "sold",absi(change),good,absi(cash)],
		{"good":good,"units":change,"coins":cash,"price":price})

func depart(world):
	next_day += cfg.interval
	# A rough next-trip intention, made before the next market is sampled.
	var space: int = cfg.capacity
	var budget: int = cart.coins
	for good in GOODS:
		var o: Dictionary = offers[good]
		var forecast := roundi((o.market+o.sold)*0.5)
		intention[good] = mini(forecast,mini(space,budget/local_price(good)))
		space -= intention[good]
		budget -= intention[good]*local_price(good)
	world.record("visit",[ID],"Linn left with %d grain, %d bread and %dc. Hopes to buy about %d grain and %d bread on %s." %
		[cart.grain,cart.bread,cart.coins,intention.grain,intention.bread,world.stamp(next_day)],
		{"intention":intention.duplicate(),"next":next_day,"cart":cart.duplicate()})
