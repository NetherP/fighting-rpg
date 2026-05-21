extends Node2D

class_name Character

signal hit(damage, flinch)
signal action_changed
signal stop_movement
signal health_changed()

var moving := false
var move_speed = 300
var move_direction = Vector2(1, 1).normalized()

@export var max_health = 100
@export var health = max_health:
	set(value):
		health = value
		health_changed.emit()
@export var readiness = 100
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

var wind_up = false
var counter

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
	
	#  do something
	if readiness == 100:
		act()
		if counter == true:
			counter = false
			wind_up = false
	
	# for movement animation
	if moving:
		character_sprite.position = windup_path_follow.position
		# really need to implement a movement from point a to point b, probably should use path instead
		

func _regenerate_readiness(delta):
	readiness += speed * delta
	readiness = clamp(readiness, 0, 100)

func act():
	match action:
		"attack":
			if !wind_up:
				# clearing defend action:
				stance = "neutral"
				
				readiness -= 5
				wind_up = true
				#show_alert("attacking")
				animate_windup()
			else:
				hit.emit(10, 5)
				readiness -= 5
				wind_up = false
				stop_movement.emit()
				animate_attack()
				action = "idle"
				alert_panel.hide()
				if counter:
					show_brief_alert("countered")
		"defend":
			stance = "defensive"
			action = "idle"
			#show_brief_alert("block")
			shield.show()
			# cancel wind up if blocked while attacking, also hide alert
			wind_up = false
			stop_movement.emit()
			# reset the character position
			create_tween().tween_property(character_sprite, "position", Vector2.ZERO, 0.1)
			alert_panel.hide()

func damaged(damage, flinch):
	if stance == "defensive":
		damage /= 2
		#flinch /= 2
		stance = "neutral"
		wind_up = true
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
