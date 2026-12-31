class_name ReputationComponent extends EntityComponent

signal became_enemy(Entity)
signal became_neutral(Entity)
signal became_ally(Entity)

var relationships: Dictionary[Entity, float]
var enemies: Array[Entity]
var allies: Array[Entity]

func _init(p_owner: Entity) -> void:
	super(p_owner)
	relationships = {}
	enemies = []
	allies = []

func add_relationship(entity: Entity) -> void:
	relationships.set(entity, 1)

func get_reputation(entity: Entity) -> float:
	var rep = relationships.get(entity)
	
	if rep == null:
		return -1
	return rep

func update_relationship(entity: Entity, value: float) -> void:
	var rep = relationships.get(entity)
	if rep == null:
		add_relationship(entity)
	
	var new_rep = rep + value
	# rep lowered and not enemy
	if new_rep < 0 and not enemies.has(entity):
		became_enemy.emit(entity)
		enemies.append(entity)
	# rep raised and is enemy
	if new_rep > 0 and enemies.has(entity):
		became_neutral.emit(entity)
		enemies.erase(entity)
	# rep lowered and is ally
	if new_rep < 2 and allies.has(entity):
		became_neutral.emit(entity)
		allies.erase(entity)
	# rep raised and not ally
	if new_rep > 2 and not allies.has(entity):
		became_ally.emit(entity)
		allies.append(entity)
	
	relationships.set(entity, rep + value)