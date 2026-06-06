extends BaseMove

class_name Attack

func start():
	owner.action = "idle"
	
	if !owner.counter:
		owner.animate_windup()
		owner.readiness -= 5
	else:
		owner.show_brief_alert("countered")

func update(readiness):	
	if readiness == 100:
		owner.hit.emit(10, 5)
		owner.readiness -= 5
		owner.animate_attack()
		
		finish()

func finish():
	
	owner.alert_panel.hide()
	owner.current_move = null
