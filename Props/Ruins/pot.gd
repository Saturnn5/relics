class_name Pot extends Node2D

func _ready() -> void:
	$HitBox.Damaged.connect(TakeDamage)
	pass

func _process(_delta: float) -> void:
	pass

func TakeDamage(_damage : float):
	# queues the node to be destroyed
	# i.e. pot is obliterated upon taking any damage
	queue_free()
