extends BaseMove

class_name Attack

var winded_up = false
var ATTACK_DAMAGE = 10
var READINESS_DAMAGE = 5
var ATTACK_COST = 5
var WINDUP_COST = 5

#func buffer():
	#owner.action = "attack"
#
#func start():
	#owner.action = "idle"
	#
	#if owner.counter:
		#winded_up = true
	#if !winded_up:
		#owner.animate_windup()
		#owner.readiness -= WINDUP_COST
		#winded_up = true
	#else:
		#if owner.counter:
			#owner.show_brief_alert("countered")
		#owner.hit.emit(ATTACK_DAMAGE, READINESS_DAMAGE)
		#owner.readiness -= ATTACK_COST
		#owner.animate_attack()
		#finish()
#
#func finish():
	#
	#owner.alert_panel.hide()
	#owner.counter = false
	#owner.current_move = null
	
func execute():
	
	owner.character_state = Character.CharacterState.ATTACKING
	owner.animate_windup()
	owner.readiness -= WINDUP_COST
	owner.current_attack = self
	
func hit():
	owner.hit.emit(ATTACK_DAMAGE, READINESS_DAMAGE)
	owner.readiness -= ATTACK_COST
	owner.animate_attack() 
	owner.character_state = Character.CharacterState.IDLE
	owner.current_attack = null

func execute_counter():
	hit()
