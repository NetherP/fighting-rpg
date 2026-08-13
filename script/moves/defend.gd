extends BaseMove
class_name Defend

#func buffer():
	#owner.action = "defend"
#
#func start():
	#owner.reset_character_position()
	#owner.stance = "defensive"
	#owner.action = "idle"
	#owner.shield.show()
#
#func finish():
	#owner.stance = "neutral"
	#owner.shield.hide()
#
#func can_interrupt() -> bool:
	#return true

func execute():
	owner.character_state = Character.CharacterState.DEFENDING
	owner.reset_character_position()
