extends Control

@export var character: Node
@onready var label = $Stat
@onready var healthBar = $HealthBar
@onready var actionBar = $ActionBar

func _ready() -> void:
	# using signal to only display change if the value changed
	character.health_changed.connect(update_health)
	character.action_changed.connect(update_stat)
	
	# call update for first time initialization
	update_health()
	update_stat()

func _process(delta: float) -> void:
	# use process because it update every ticks
	actionBar.value = character.readiness
	
func update_stat():
	label.text = "\n\n"
	label.text += "buffered action: " + str(character.action) + "\n"
	label.text += "Stance: " + str(character.stance)

func update_health():
	
	# testing using progressbar
	healthBar.value = character.health * 100 / character.max_health
	actionBar.value = character.readiness
	
