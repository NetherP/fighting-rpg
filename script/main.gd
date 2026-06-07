extends Node

@export var player: Character
@export var enemy: Character

var player_max_health

const SPEED = 10.0

func _ready() -> void:
	$GameOver.hide()
	player_max_health = player.health

func _process(delta: float) -> void:
	# Check game over
	if player.health <= 0 or enemy.health <= 0:
		var winner
		if player.health > enemy.health:
			winner = "player"
		else:
			winner = "enemy"
		game_over(winner)
	
	# AI for enemy
	if !enemy.current_move:
		enemy.use_move(Attack.new())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		player.use_move(Attack.new())
		player.action = "attack"
	if event.is_action_pressed("Heavy Attack"):
		player.use_move(HeavyAttack.new())
		player.action = "Heavy Attack"
	if event.is_action_pressed("Medium Attack"):
		player.use_move(MediumAttack.new())
		player.action = "Medium Attack"
	if event.is_action_pressed("Light Attack"):
		player.use_move(LightAttack.new())
		player.action = "Light Attack"
	if event.is_action_pressed("defend"):
		player.use_move(Defend.new())
		player.action = "defend"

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
