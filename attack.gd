extends BaseMove

class_name Attack

var winded_up = false

func buffer():
	owner.action = "attack"

func start():
	owner.action = "idle"
	
	if owner.counter:
		winded_up = true
	if !winded_up:
		owner.animate_windup()
		owner.readiness -= 5
		winded_up = true
	else:
		if owner.counter:
			owner.show_brief_alert("countered")
		owner.hit.emit(10, 5)
		owner.readiness -= 5
		owner.animate_attack()
		finish()

func finish():
	
	owner.alert_panel.hide()
	owner.counter = false
	owner.current_move = null
	print("finish attack")
