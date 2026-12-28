class_name HurtboxArea extends Area2D

var hurtbox_component: HurtboxComponent

func initialize(p_hurtbox_component: HurtboxComponent) -> void:
	hurtbox_component = p_hurtbox_component

func apply_attack(attack: Attack) -> void:
	if hurtbox_component == null: return
	
	hurtbox_component.apply_attack(attack)