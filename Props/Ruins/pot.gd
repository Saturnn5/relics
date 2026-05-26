class_name Pot extends Node2D

func _ready() -> void:
	$HitBox.HitReceived.connect(OnHit)
	$HealthComponent.TakeDamage.connect(OnTakeDamage)
	$HealthComponent.OnDeath.connect(OnDeath)
	pass

func OnHit(attack : Attack) -> void:
	#print("Pot ate a hit!")
	pass

func OnTakeDamage(damage : float) -> void:
	#print("Pot took damage! ", damage)
	pass

func OnDeath() -> void:
	#print("Pot down!")
	pass
