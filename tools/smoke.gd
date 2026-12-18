extends SceneTree
var desk
var errors:=0

func _initialize():
	call_deferred("run")

func key(code: Key):
	var e := InputEventKey.new()
	e.keycode=code; e.physical_keycode=code; e.pressed=true
	root.push_input(e)

func check(ok: bool, msg: String):
	if not ok:
		errors+=1
		push_error(msg)

func legitimate(p: Dictionary,r: Dictionary) -> bool:
	return p.seal==r.seal and p.serial%2==r.odd and p.cargo!=r.ban

func answer(right := true):
	key(KEY_A if legitimate(desk.permit(),desk.current_rule())==right else KEY_D)

func run():
	desk=load("res://main.tscn").instantiate()
	root.add_child(desk)
	var original: Array=desk.shifts.duplicate(true)
	for value in range(128):
		desk.start(value)
		for s in desk.shifts:
			var legal:=0
			for p in s.batch:
				if legitimate(p,s.rule): legal+=1
			check(legal==2,"Expected balanced 2/2 each shift, seed %d" % value)
		check(desk.shifts[0].rule!=desk.shifts[1].rule and desk.shifts[1].rule!=desk.shifts[2].rule,"Adjacent bulletins must change")
	desk.start(3107)
	for i in range(4): answer()
	check(desk.phase=="break","First shift ends at upgrade choice")
	key(KEY_I); key(KEY_A)
	check(desk.phase=="break" and desk.correct==4,"Unrelated inputs cannot stamp a case during the break")
	key(KEY_1); key(KEY_I)
	check(not desk.lens_ready and desk.hint.begins_with("LENS"),"Lens reveals the current case once")
	var clue: String=desk.hint
	key(KEY_I)
	check(desk.hint==clue and not desk.lens_ready,"Lens cannot refresh until next shift")
	for i in range(4): answer()
	check(desk.shift==2 and desk.lens_ready and desk.hint=="","Next shift renews lens and clears previous clue")
	for i in range(4): answer()
	check(desk.phase=="win" and desk.pay==12,"Perfect run is a win")
	key(KEY_R)
	check(desk.shifts==original and desk.phase=="desk" and desk.pay==0 and desk.tool==-1,"Replay resets exact seed")
	for i in range(3): answer(false)
	check(desk.phase=="loss" and desk.strikes==3,"Third error closes the desk")
	key(KEY_N)
	check(desk.run_seed!=3107 and desk.shifts!=original and desk.strikes==0,"New seed changes paperwork and resets penalties")
	desk.start(7021)
	for i in range(4): answer()
	key(KEY_2); answer(false)
	check(desk.strikes==0 and not desk.shield,"Appeal shields exactly one wrong stamp")
	answer(false)
	check(desk.strikes==1,"Second error is not shielded")
	desk.start(7021)
	for i in range(4): answer()
	key(KEY_3)
	for i in range(8): answer()
	check(desk.phase=="win" and desk.pay==20,"Overtime doubles pay after the break")
	if errors==0: print("MIDNIGHT MANIFEST PASSED: balanced seeds, all upgrades, win/loss/replay")
	quit(0 if errors==0 else 1)
