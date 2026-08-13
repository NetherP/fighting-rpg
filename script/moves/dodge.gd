extends BaseMove
class_name Dodge

var DODGE_COST = 10

func execute():
	owner.character_state = Character.CharacterState.DODGING
	owner.reset_character_position()
	owner.readiness -= DODGE_COST
	# animate dodging here
