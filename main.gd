extends Node

@export var player: Character
@export var enemy: Character

@onready var player_stat: Label = $HUD/PlayerStat
@onready var enemy_stat: Label = $HUD/EnemyStat
@onready var player_panel: Control = $HUD/PlayerPanel
@onready var enemy_panel: Control = $HUD/EnemyPanel

var player_max_health

const SPEED = 10.0

func _ready() -> void:
	$GameOver.hide()
	player_max_health = player.health

func _process(delta: float) -> void:
	# update stat
	_update_hud(player_stat, player_panel, player)
	_update_hud(enemy_stat, enemy_panel, enemy)

	
	# Check game over
	if player.health <= 0 or enemy.health <= 0:
		var winner
		if player.health > enemy.health:
			winner = "player"
		else:
			winner = "enemy"
		game_over(winner)
	
	# AI for enemy
	if enemy.action == "idle":
		enemy.action = "attack"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		player.action = "attack"
	if event.is_action_pressed("defend"):
		player.action = "defend"

func _update_hud(label: Label, panel, actor):
	#label.text = "Health: " + str(int(actor.health)) + "\n"
	#label.text += "Readiness: " + str(int(actor.readiness)) + "\n"
	label.text = "\n\n"
	label.text += "buffered action: " + str(actor.action) + "\n"
	label.text += "Stance: " + str(actor.stance)
	
	# testing using progressbar
	var healthBar = panel.get_child(0)
	var actionBar = panel.get_child(1)
	healthBar.value = actor.health * 100 / player_max_health 
	actionBar.value = actor.readiness
	



#func _check_action(actor, acted):
	#if actor.readiness >= 100:
		#match actor.action:	
			#"attack":
				#actor.readiness -= 10
				#var damage = 10
				#var flinch = 5
				#if acted.stance == "defensive":
					#damage /= 2
					#flinch /= 2
					#acted.stance = "neutral"
				#acted.health -= damage
				#acted.readiness -= flinch
				#actor.action = "idle"
				#actor.stance = "neutral"
			#"defend":
				#if actor.stance == "defensive":
					#pass
				#else:
					#actor.readiness -= 3
					#actor.stance = "defensive"
					#actor.action = "idle"


func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func game_over(winner):
	$GameOver.show()
	get_tree().paused = true
	%Message.text = winner + " wins"
	


func _on_player_hit(damage: Variant, flinch: Variant) -> void:
	$Enemy.damaged(damage, flinch)


func _on_enemy_hit(damage: Variant, flinch: Variant) -> void:
	$Player.damaged(damage, flinch)
