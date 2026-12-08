extends CharacterBody2D

@export var skill_scene: PackedScene      # 拖入你的 Skill.tscn
@export var attack_cooldown: float = 0.3  # 冷却时间

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var _cooldown: float = 0.0

@export var energy_chain: EnergyChain

func _physics_process(delta: float) -> void:
	# 重力
	if not is_on_floor():
		velocity += get_gravity() * delta

	# 跳跃
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 左右移动
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# 冷却计时
	_cooldown = maxf(_cooldown - delta, 0.0)

	# 攻击：按一下生成一个 skill
	if Input.is_action_just_pressed("attack") and _cooldown == 0.0:
		_spawn_skill()
		_print_energy_chain()
		_cooldown = attack_cooldown

func _spawn_skill() -> void:
	if skill_scene == null:
		push_warning("skill_scene 未赋值！")
		return

	if energy_chain == null:
		push_warning("energy_chain 未配置！")
		return

	var skill: Skill2D = skill_scene.instantiate()

	# 朝向
	var dir := 1.0
	if velocity.x < 0.0:
		dir = -1.0
	elif velocity.x == 0.0:
		dir = 1.0 if sprite_facing_right() else -1.0

	# 生成位置
	skill.global_position = global_position + Vector2(28.0 * dir, 0.0)

	# 加入场景
	get_tree().current_scene.add_child(skill)

	# 初始化 Skill
	skill.set_direction(dir)
	skill.start(energy_chain)

# 简单朝向判断，如果你用 Sprite2D.flip_h 管理朝向的话
func sprite_facing_right() -> bool:
	var s := get_node_or_null("Sprite2D") as Sprite2D
	return s == null or not s.flip_h

func _print_energy_chain() -> void:
	if energy_chain == null:
		push_warning("未配置灵气链！")
		return

	print("执行法术链：", energy_chain.chain_name)

	for i in range(energy_chain.steps.size()):
		var step := energy_chain.steps[i]
		print("节点 ", i, " | 元素：", EnergyItem.Element.keys()[step.element],
			" | 能量：", step.amount)
