class_name Pot extends Node2D

func _ready() -> void:
	$HurtBox.hit_received.connect(on_hit)
	$HealthComponent.take_damage.connect(on_take_damage)
	$HealthComponent.on_death.connect(OnDeath)
	pass

func on_hit(_attack : Attack) -> void:
	#print("Pot ate a hit!")
	pass

func on_take_damage(_damage : float) -> void:
	#print("Pot took damage! ", damage)
	pass

func OnDeath() -> void:
	#print("Pot down!")
	pass
