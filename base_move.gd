class_name BaseMove
extends Resource

var owner

func buffer():
	pass

func start():
	pass

func update(readiness):
	pass

func finish():
	pass

func can_interrupt() -> bool:
	return false
