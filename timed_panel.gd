extends Panel

@onready var timer: Timer = $Timer

func show_alert(text):
	$Label.text = text
	self.show()
	$Timer.start()
	

func _on_timer_timeout() -> void:
	queue_free()
