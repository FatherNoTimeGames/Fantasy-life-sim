extends "res://o2/observer.gd"
## Compact read-only presentation of the O2b.1 model.
@export_range(10, 14) var text_pixels := 14
const SHEET_ROWS := 16
const SHEET_X := [52, 423, 794]
const SHEET_WIDTH := 350
const SHEET_Y := 281
const SHEET_ROW_HEIGHT := 23
const INTEREST_NAMES := ["Strong aversion","Aversion","Dislikes","Neutral","Likes","Enjoys","Passionate"]
var sheet_labels: Array[Label] = []
var sheet_rows: Array = []

func build():
	super.build()
	theme = Theme.new()
	theme.default_font_size = text_pixels
	for l in labels.values():
		l.add_theme_font_size_override("font_size",text_pixels)
	for b in buttons.values():
		b.add_theme_font_size_override("font_size",text_pixels)
	for col in 3:
		for row in SHEET_ROWS:
			var id := "sheet_%d_%d" % [col,row]
			label(id,Rect2(SHEET_X[col],SHEET_Y+row*SHEET_ROW_HEIGHT,SHEET_WIDTH,SHEET_ROW_HEIGHT),text_pixels)
			sheet_labels.append(labels[id])
			labels[id].hide()

func refresh():
	super.refresh()
	labels.title.text = world.village + " · O2b.1.1"
	var viewing_sheet := tab == 1
	for l in sheet_labels:
		l.visible = viewing_sheet
	for i in 8:
		labels["line"+str(i)].visible = not viewing_sheet
	for id in ["prev","next"]:
		if viewing_sheet and buttons[id].has_focus():
			buttons.person.grab_focus()
		buttons[id].visible = not viewing_sheet
	if viewing_sheet:
		labels.page.text = "Observer knowledge · "+("Neutral employer rankings" if neutral_hiring else "Normal hiring")
		buttons.prev.disabled = true
		buttons.next.disabled = true
	else:
		clear_sheet()

func clear_sheet():
	for l in sheet_labels:
		l.text = ""

# The row arrays are used only for presentation; no fields are written to world data.
func section(rows: Array, name_text: String):
	rows.append({"text":name_text.to_upper(),"section":true})

func entry(rows: Array, line: String):
	rows.append({"text":line,"section":false})

func person_view():
	var w = world
	var p: Dictionary = w.people[IDS[selected]]
	labels.heading.text = "Character sheet · "+p.name
	var left := []
	section(left,"Identity")
	entry(left,"%s · %s · ID %d" % [p.name,p.role,p.id])
	entry(left,"Intent: "+p.intent)
	entry(left,"Family: "+("Sibling of "+w.people[p.kin].name if p.kin != -1 else "No relatives here"))
	entry(left,"Goal: "+("Save %dc" % p.goal if selected >= 2 else "Keep %d %s in reserve" % [p.goal,"grain" if selected == 0 else "bread"]))
	section(left,"Needs and possessions")
	entry(left,"Coins: %d · Grain: %d · Bread: %d" % [p.coins,p.grain,p.bread])
	entry(left,"Consecutive missed meals: %d" % p.hunger)
	section(left,"Attributes")
	entry(left,"Strength: %d · Charisma: %d" % [p.strength,p.charisma])
	section(left,"Skills")
	entry(left,"Farming: %d · Baking: %d" % [p.skills.Farm,p.skills.Bakery])
	entry(left,"Persuasion: %d" % p.persuasion)

	var middle := []
	section(middle,"Traits")
	entry(middle,"Trust toward strangers: "+descriptor(p.disposition,"Suspicious","Trusting"))
	entry(middle,"Generosity: "+descriptor(p.generosity,"Selfish","Generous"))
	entry(middle,"Honesty: "+descriptor(p.honesty,"Dishonest","Honest"))
	entry(middle,"Ambition: "+descriptor(p.ambition,"Content","Ambitious"))
	section(middle,"Values · 2/4 is ordinary")
	for name_text in Motivation.VALUES:
		entry(middle,"%s: %d/4" % [name_text,Motivation.value(p,name_text)])
	section(middle,"General activity preferences")
	var nonzero := 0
	for feature in Motivation.FEATURES:
		var amount: int = p.motivation.preferences.get(feature,0)
		if amount != 0:
			entry(middle,"%s: %+d" % [feature,amount])
			nonzero += 1
	if nonzero < Motivation.FEATURES.size():
		entry(middle,"All other preferences neutral." if nonzero else "All preferences neutral.")

	var right := []
	section(right,"Overall activity interests")
	for role in ["Farm","Bakery"]:
		var interest := Motivation.interest(p,role)
		var score: int = interest.score
		entry(right,"%s: %s%s" % [role,INTEREST_NAMES[score+3]," (%+d)" % score if score != 0 else ""])
		entry(right,"  "+interest_basis(interest).replace("limited to","cap"))
	section(right,"Firsthand employment evidence")
	if selected < 2:
		for worker in w.WORKERS:
			var e: Dictionary = w.evidence.get(p.id,{}).get(worker,{})
			entry(right,w.people[worker].name+":")
			entry(right,"  No firsthand comparable work yet" if e.is_empty() else
				"  %d shifts · avg output %.2f · event #%d" % [e.count,float(e.total)/e.count,e.last_event+1])
	else:
		entry(right,"No employer role in this experiment.")
	section(right,"Observer access")
	entry(right,"Private traits and actual skills are")
	entry(right,"visible here; NPCs have limited knowledge.")
	sheet_rows = [left,middle,right]
	for col in 3:
		var rows: Array = sheet_rows[col]
		assert(rows.size() <= SHEET_ROWS)
		for row in SHEET_ROWS:
			var l: Label = sheet_labels[col*SHEET_ROWS+row]
			l.text = rows[row].text if row < rows.size() else ""
			l.add_theme_color_override("font_color",GOLD if row < rows.size() and rows[row].section else PALE)

# Filter only zero-valued contributions. A neutral sum can still have nonzero causes.
func interest_basis(interest: Dictionary) -> String:
	var parts := []
	for component in interest.features.split(", "):
		if not component.ends_with(" +0"):
			parts.append(component)
	if interest.specific != 0:
		parts.append("Specific %+d" % interest.specific)
	var summary := " · ".join(parts) if not parts.is_empty() else "No preference modifiers"
	if interest.general + interest.specific != interest.score:
		summary += " (limited to ±3)"
	return summary

func signed_part(parts: Array, key: String, number: float):
	if not is_zero_approx(number):
		parts.append("%s %s%.1f" % [key,"+" if number > 0 else "−",absf(number)])

func describe_worker(p: Dictionary, role: String, a: Dictionary):
	var factors := []
	signed_part(factors,"Family",a.family)
	signed_part(factors,"Interest",a.interest)
	signed_part(factors,"Ambition",a.pursuit)
	signed_part(factors,"Rest",-a.rest)
	detail_lines.append("%s: %s · score %.1f = pay %.1f%s" % [role,"willing" if a.willing else "declined",a.score,a.pay," · "+" · ".join(factors) if not factors.is_empty() else ""])
	var urgency := ["1"]
	if not is_zero_approx(a.savings):
		urgency.append("savings %.1f" % a.savings)
	if a.hunger:
		urgency.append("hunger %d" % a.hunger)
	detail_lines.append("Pay ×%.1f = %s · Security %d/4 · Family value %d/4" % [a.urgency," + ".join(urgency),a.security,a.family_value])
	detail_lines.append("Interest: %s%s · %s" % [INTEREST_NAMES[a.interest+3]," (%+d)" % a.interest if a.interest else "",interest_basis(a.interest_detail)])
	detail_lines.append("Claimed %s skill %d (actual %d; observer only)." % [role,a.claim,p.skills[role]])

func describe_employer(owner: Dictionary, applicant: Dictionary, v: Dictionary, rank: int, a: Dictionary, option: Dictionary):
	if a.neutral:
		detail_lines.append("%s · rank %d · neutral score (rotating tie)" % [applicant.name,rank])
	else:
		var kin := " + kin %.2f" % a.family if not is_zero_approx(a.family) else ""
		detail_lines.append("%s · rank %d · score %.2f = expected %.2f × 3 − uncertainty %.2f%s" %
			[applicant.name,rank,a.score,a.expected,a.risk,kin])
	if not is_zero_approx(a.family):
		detail_lines.append("Family value %d/4 · kin preference %.2f" % [Motivation.value(owner,"Family"),a.family])
	var lifting := " · lifting bonus %d" % a.strength if a.strength else ""
	detail_lines.append("Claim %d · credibility %.0f%%%s · uncapped estimate %.2f · capacity %d" %
		[option.claim,a.credibility*100,lifting,a.estimate,v.capacity])
	detail_lines.append("%d comparable past shifts%s" % [a.count,
		" · observed average %.2f · latest event #%d" % [float(a.evidence.total)/a.count,a.evidence.last_event+1] if a.count else " · no firsthand output evidence"])

func show_seed_entry():
	super.show_seed_entry()
	for child in get_children():
		if child is ConfirmationDialog:
			child.theme = theme
