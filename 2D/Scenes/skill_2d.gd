extends Area2D
class_name Skill2D

var direction: float = 1.0
@export var speed: float = 0

@onready var skill_2d: Area2D = $"."
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var sprite_2d: Sprite2D = $Sprite2D

var energy_chain: EnergyChain
var current_index: int = 0
var energy_amount = 0


func _physics_process(delta: float) -> void:
	position.x += speed * direction * delta


func set_direction(dir: float) -> void:
	direction = dir


func start(chain: EnergyChain) -> void:
	energy_chain = chain
	current_index = 0
	energy_amount = chain.get_steps()[0]
	if energy_chain == null:
		push_warning("Skill2D 未收到 EnergyChain！")
		queue_free()
		return
	
	print("Skill 启动：", energy_chain.chain_name)
	next()

func next() -> void:
	if current_index >= energy_chain.steps.size():
		finish()
		return
	
	var item := energy_chain.steps[current_index]
	
	print("执行节点：", EnergyItem.Element.keys()[item.element],
		" | 能量：", item.amount)
	await execute_item(item)
	current_index += 1
	next()

func execute_item(item: EnergyItem) -> void:
	print("节点开始：", current_index)
	# 暂时模拟节点执行过程
	#await get_tree().create_timer(0.5).timeout
	if item.effect == EnergyItem.Effect.NONE:
		await execute_element_item(item)
	else:
		await execute_abstrct_item(item)
	print("节点结束：", current_index)

## 执行抽象节点效果
func execute_abstrct_item(item: EnergyItem) -> void:
	match item.effect:
		EnergyItem.Effect.MOVE:
			speed = item.param_float
			await get_tree().create_timer(item.duration).timeout
			speed = 0

## 执行元素节点效果
func execute_element_item(item: EnergyItem) -> void:
	match item.element:
		EnergyItem.Element.FIRE:
			pass

func finish() -> void:
	print("法术链执行完毕")
	queue_free()
