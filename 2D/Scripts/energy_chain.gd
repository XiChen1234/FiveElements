extends Resource
class_name EnergyChain

@export var chain_name: String = "默认法术链"

@export var steps: Array[EnergyItem] = []

func get_steps() -> Array[EnergyItem]:
	return steps
