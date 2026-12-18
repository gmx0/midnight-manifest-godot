extends Node2D
## Fictional courier permits. Rules and generated papers are public to the player.
const SEALS = ["LARK", "REED", "MOON"]
const CARGO = ["GLASS", "SPICE", "CLOCKS"]
const NAMES = ["Nera Voss", "Dima Hale", "Ivo Brink", "Meri Vale", "Tala Fen", "Rin Mar", "Aki Moss", "Oren Pike"]
const TOOLS = ["Registry Lens", "Appeal Slip", "Overtime Rate"]
const DARK = Color("#192327")
const PANEL = Color("#23363a")
const LIGHT = Color("#fff2d1")
const MUTED = Color("#a6bec0")
const GOLD = Color("#f6bd72")
const MINT = Color("#a3d6b4")
const RED = Color("#faa993")
const PAGE = Color("#ebd9ae")
const DEFAULT_SEED = 3107
var font := ThemeDB.fallback_font
var rng := RandomNumberGenerator.new()
var run_seed: int = DEFAULT_SEED
var shifts: Array[Dictionary] = []
var shift := 0
var cursor := 0
var phase := "desk"
var strikes := 0
var correct := 0
var pay := 0
var tool := -1
var lens_ready := false
var shield := false
var hint := ""
var note := ""
var feedback := MUTED

func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed=") and arg.substr(7).is_valid_int():
			run_seed=arg.substr(7).to_int()
	start(run_seed)

func start(value: int):
	run_seed=value
	rng.seed=value
	shifts.clear()
	shift=0; cursor=0; phase="desk"; strikes=0; correct=0; pay=0
	tool=-1; lens_ready=false; shield=false; hint=""
	note="Compare the manifest with all three rules. Three errors close the desk."
	feedback=MUTED
	for i in range(3):
		var rule := {"seal":rng.randi_range(0,2),"odd":rng.randi_range(0,1),"ban":rng.randi_range(0,2)}
		if i>0 and rule==shifts[i-1].rule: rule.ban=(int(rule.ban)+1)%3
		var faults := [0,1<<rng.randi_range(0,2),0,rng.randi_range(1,7)]
		for j in range(3,0,-1):
			var k := rng.randi_range(0,j)
			var temp: int=faults[j]
			faults[j]=faults[k]; faults[k]=temp
		var batch: Array[Dictionary]=[]
		for mask in faults:
			var allowed: Array[int]=[]
			for c in range(3):
				if c!=rule.ban: allowed.append(c)
			var cargo: int=rule.ban if mask&4 else allowed[rng.randi_range(0,1)]
			var seal: int=(int(rule.seal)+rng.randi_range(1,2))%3 if mask&1 else rule.seal
			var parity: int=1-int(rule.odd) if mask&2 else rule.odd
			batch.append({"name":NAMES[rng.randi_range(0,NAMES.size()-1)],"seal":seal,
				"serial":rng.randi_range(50,499)*2+parity,"cargo":cargo})
		shifts.append({"rule":rule,"batch":batch})
	queue_redraw()

func current_rule() -> Dictionary:
	return shifts[shift].rule

func permit() -> Dictionary:
	return shifts[shift].batch[cursor]

func violations(paper: Dictionary, rule: Dictionary) -> PackedStringArray:
	var results := PackedStringArray()
	if paper.seal!=rule.seal: results.append("wrong seal")
	if paper.serial%2!=rule.odd: results.append("wrong serial parity")
	if paper.cargo==rule.ban: results.append("banned cargo")
	return results

func inspect():
	if tool!=0 or not lens_ready:
		note="No Registry Lens credit available this shift."; feedback=MUTED
		return
	lens_ready=false
	var reasons:=violations(permit(),current_rule())
	hint="LENS: All three checks pass." if reasons.is_empty() else "LENS: "+", ".join(reasons)+"."

func stamp(let_pass: bool):
	var reasons:=violations(permit(),current_rule())
	var valid:=reasons.is_empty()
	var why:="all checks passed" if valid else ", ".join(reasons)
	hint=""
	if let_pass==valid:
		correct+=1
		pay+=2 if tool==2 else 1
		note="Correct stamp: "+why+"."
		feedback=MINT
	elif shield:
		shield=false
		note="Appeal Slip spent: "+why+". No strike."
		feedback=GOLD
	else:
		strikes+=1
		note="Wrong stamp: "+why+". Strike %d of 3." % strikes
		feedback=RED
	if strikes>=3:
		phase="loss"; return
	cursor+=1
	if cursor<4: return
	if shift==0:
		phase="break"; return
	if shift==1:
		shift=2; cursor=0; lens_ready=tool==0
		note+=" New bulletin posted."
	else:
		phase="win"

func choose(index: int):
	tool=index; shield=tool==1; lens_ready=tool==0
	phase="desk"; shift=1; cursor=0
	note=TOOLS[index]+" installed. New bulletin posted."; feedback=GOLD

func _unhandled_key_input(event):
	if not event.pressed or event.echo: return
	match event.physical_keycode:
		KEY_R: start(run_seed)
		KEY_N: start(1+posmod(run_seed+104728,2147483646))
		_:
			if phase=="desk":
				match event.physical_keycode:
					KEY_A: stamp(true)
					KEY_D: stamp(false)
					KEY_I: inspect()
			elif phase=="break":
				match event.physical_keycode:
					KEY_1: choose(0)
					KEY_2: choose(1)
					KEY_3: choose(2)
	queue_redraw()

func rect(x: float,y: float,w: float,h: float,c: Color):
	draw_rect(Rect2(x,y,w,h),c)
func ink(s: String,x: float,y: float,size: int=18,c: Color=LIGHT):
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func rule_line(key: String,value: String,y: float):
	ink(key,65,y,14,MUTED); ink(value,65,y+30,25,LIGHT)
func detail(key: String,value: String,y: float):
	ink(key,550,y,14,Color("#395056")); ink(value,699,y,24,DARK)
func stamp_key(key: String,meaning: String,x: float,c: Color):
	rect(x,490,188,42,c)
	ink(key,x+15,518,18,DARK); ink(meaning,x+46,518,19,DARK)

func _draw():
	rect(0,0,1000,660,DARK)
	rect(25,23,950,3,GOLD)
	ink("NIGHT DESK  /  COURIER UNION",32,56,15,MUTED)
	ink("Midnight Manifest",30,104,43)
	ink("SEED  %d" % run_seed,790,57,17,GOLD)
	ink("STRIKES %d / 3   PAY %02d" % [strikes,pay],732,102,18,RED if strikes else LIGHT)
	if phase=="desk":
		var rule:=current_rule()
		var paper:=permit()
		rect(32,137,414,340,PANEL)
		rect(486,148,466,329,Color("#111c1c"))
		rect(476,137,466,329,PAGE)
		ink("BULLETIN  /  SHIFT %d OF 3" % (shift+1),59,177,21,GOLD)
		rect(59,193,360,1,MUTED)
		rule_line("REQUIRED SEAL",SEALS[rule.seal],222)
		rule_line("SERIAL MUST BE","ODD" if rule.odd else "EVEN",298)
		rule_line("BANNED CARGO",CARGO[rule.ban],374)
		ink("All three checks must pass.",65,450,16,MUTED)
		ink("COURIER MANIFEST  /  %d OF 4" % (cursor+1),513,177,19,DARK)
		rect(513,192,390,1,Color("#819080"))
		ink(paper.name,512,236,31,DARK)
		detail("SEAL",SEALS[paper.seal],293)
		detail("SERIAL",str(paper.serial),351)
		detail("CARGO",CARGO[paper.cargo],409)
		ink(hint,513,448,15,Color("#223c34"))
		stamp_key("A","Approve",32,MINT)
		stamp_key("D","Reject",236,RED)
		if tool==0: ink("I: Lens "+("ready" if lens_ready else "spent"),484,518,17,GOLD)
		elif tool==1: ink("Appeal Slip: "+("ready" if shield else "spent"),484,518,17,GOLD)
		elif tool==2: ink("Overtime: double pay",484,518,17,GOLD)
	elif phase=="break":
		rect(32,137,936,397,PANEL)
		ink("BREAK  /  PICK ONE UPGRADE",56,185,27,GOLD)
		ink("1   REGISTRY LENS",56,242,23,MINT)
		ink("Press I to check one manifest in each remaining shift.",56,273,18)
		ink("2   APPEAL SLIP",56,335,23,MINT)
		ink("Absorb the next wrong stamp without taking a strike.",56,366,18)
		ink("3   OVERTIME RATE",56,428,23,MINT)
		ink("Earn double pay on correct stamps; no extra protection.",56,459,18)
	else:
		rect(32,137,936,397,PANEL)
		ink("DESK CLOSED" if phase=="loss" else "SHIFT COMPLETE",56,241,47,RED if phase=="loss" else MINT)
		ink("%d correct stamps   |   %d pay   |   %d strikes" % [correct,pay,strikes],58,306,24)
		ink("R: replay these papers     N: draw a new seed",58,367,21,GOLD)
	rect(32,551,936,57,PANEL)
	ink(note,50,586,18,feedback)
	ink("R  REPLAY SEED      N  NEW SEED",34,637,15,MUTED)
