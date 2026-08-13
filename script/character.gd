extends Node2D

class_name Character

signal hit(damage, flinch)
signal action_changed
signal stop_movement
signal health_changed()
signal action_ready

var moving := false
var move_speed = 300
var move_direction = Vector2(1, 1).normalized()

@export var max_health = 100
@export var health = max_health:
	set(value):
		health = value
		health_changed.emit()
@export var readiness = 90:
	set(value):
		readiness = value
		if value == 100:
			action_ready.emit()
@export var action := "idle":
	set(value):
		action = value
		# this is to clear attacking alert
		alert_panel.hide()
		action_changed.emit()
@export var stance := "neutral":
	set(value):
		if stance == "defensive":
			shield.hide()
		stance = value
		action_changed.emit()
@export var speed = 3.0
@export var sprite_path = ""
@export var location = "left"

@onready var alert_panel: Panel = $AlertPanel
@onready var timed_panel: PackedScene = preload("res://timed_alert.tscn")
@onready var character_sprite: Sprite2D = $CharacterSprite
@onready var shield: Sprite2D = $Shield
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attack_marker: Marker2D = $AttackMarker
@onready var windup_marker: Marker2D = $WindupMarker
@onready var windup_path_follow: PathFollow2D = $WindupPath/WindupPathFollow

var counter = false

var current_move = null
var buffer_move = null



# New architecture
var pending_action: BaseMove = null #should be an enum of moves
var current_attack: Attack = null
var counter_window: bool = false

enum CharacterState {
	IDLE,
	DEFENDING,
	DODGING,
	ATTACKING
}
var character_state: CharacterState = CharacterState.IDLE

func _ready() -> void:
	if sprite_path:
		var image = Image.load_from_file(sprite_path)
		var texture = ImageTexture.create_from_image(image)
		character_sprite.texture = texture
		
	# use location variable to determine direction its facing, basically mirroring the character
	if location != "left":
		scale.x = -scale.x

func _process(delta: float) -> void:
	_regenerate_readiness(delta)
	
	
	# for movement animation
	if moving:
		character_sprite.position = windup_path_follow.position
		# really need to implement a movement from point a to point b, probably should use path instead
		

func _regenerate_readiness(delta):
	readiness += speed * delta
	readiness = clamp(readiness, 0, 100)
	
func _switch_to_buffer_move() -> bool:
	if !buffer_move:
		return false
	
	current_move = buffer_move
	buffer_move = null
	current_move.buffer()
	return true

func use_move(move: BaseMove):
	#buffer_move = move
	#buffer_move.owner = self
	## spaggeti as fuck, probably will cause problem in the future, CHECK THIS
	#if !current_move:                 # if currently idle, slot the buffer move
		#_switch_to_buffer_move()
	#elif current_move.can_interrupt():
		#current_move.finish()
		#_switch_to_buffer_move()
		
	# new architecture
	move.owner = self
	pending_action = move	

func _on_action_ready() -> void:
	# spaggeti as fuck, probably will cause problem in the future, CHECK THIS
	#if !current_move:
		#if !buffer_move:
			#return
		#_switch_to_buffer_move()
	#elif buffer_move:
		#if buffer_move.can_interrupt():
			#current_move.finish()
			#_switch_to_buffer_move()
	#current_move.start()
	
	# trying new architecture
	print("you can act now")
	match character_state:
		CharacterState.IDLE:
			_act_on_idle()
		CharacterState.DEFENDING:
			_act_on_defending()
		CharacterState.DODGING:
			_act_on_dodging()
		CharacterState.ATTACKING:
			_act_on_attacking()
	counter_window = false
	
func _act_on_idle():
	if pending_action:
		pending_action.execute()
	pending_action = null
		
func _act_on_attacking():
	if pending_action is Attack or !pending_action:
		current_attack.hit()
	else:
		pending_action.execute()
		pending_action = null
			
func _act_on_defending():
	if pending_action is Attack:
		if counter_window:
			pending_action.execute_counter()
		else:
			pending_action.execute()
		pending_action = null
	else:
		if pending_action:
			pending_action.execute()
		pending_action = null

func _act_on_dodging():
	if pending_action is Attack:
		if counter_window:
			pending_action.execute_counter()
		else:
			pending_action.execute()
		pending_action = null
	else:
		if pending_action:
			pending_action.execute()
		pending_action = null

func on_hit(damage, flinch):
	match character_state:
		CharacterState.DEFENDING:
			damage /= 2
			flinch /= 2
			counter_window = true
			animate_blocked()
		CharacterState.DODGING:
			damage = 0
			flinch = 0
			counter_window = true
			#animate_missed()
		_:
			animate_hit()
	health -= damage
	readiness -= flinch

func damaged(damage, flinch):
	if stance == "defensive":
		damage /= 2
		#flinch /= 2
		stance = "neutral"
		counter = true
		#show_brief_alert("blocked")
		animate_blocked()
	else:
		animate_hit()
	health -= damage
	readiness -= flinch
	

func show_alert(text):
	alert_panel.get_child(0).text = text
	alert_panel.show()

func show_brief_alert(text):
	var panel = timed_panel.instantiate()
	add_child(panel)
	panel.global_position = alert_panel.global_position
	panel.show_alert(text)

func animate_hit():
	var tween = create_tween()
	tween.tween_property(character_sprite, "modulate", Color.RED, 0.1)
	tween.tween_property(character_sprite, "modulate", Color.WHITE, 0.1)
	tween.tween_property(character_sprite, "rotation", deg_to_rad(5), 0.05)
	tween.tween_property(character_sprite, "rotation", deg_to_rad(-5), 0.05)
	
func animate_blocked():
	shield.show()
	animation_player.play("shield_block_hit")
	await animation_player.animation_finished
	shield.hide()
	
func animate_windup():
	#start_moving(windup_marker.position, 1)
	windup_path_follow.progress_ratio = 0.0
	create_tween().tween_property(windup_path_follow, "progress_ratio", 1.0, 1)
	moving = true

func animate_attack():
	stop_movement.emit()
	var tween = create_tween()
	tween.tween_property(character_sprite, "position", attack_marker.position, 0.1)
	tween.tween_property(character_sprite, "position", Vector2.ZERO, 0.6)


# helper function for attack animation
# maybe delete this or refacttor from animation_windup()
func start_moving(target: Vector2, speed):
	moving = true
	print("direction at: ", (target - character_sprite.position).normalized())
	move_direction = (target - character_sprite.position).normalized()
	move_speed = speed
	
func stop_moving():
	moving = false

func reset_character_position():
	stop_movement.emit()
	create_tween().tween_property(character_sprite, "position", Vector2.ZERO, 0.1)
