extends BaseMove
class_name Defend

func start():
	owner.stance = "defensive"
	owner.action = "idle"
	owner.shield.show()

func finish():
	owner.stance = "neutral"
	
func can_interrupt() -> bool:
	return false
