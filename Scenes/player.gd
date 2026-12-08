extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var mouse_sensitivity: float = 0.002

# --- 武器摇摆参数 ---
@export var bob_frequency: float = 5.0
@export var bob_amplitude: float = 0.05

# --- 新增：挥砍参数（可在检查器里调手感） ---
@export var attack_swing_rotation: Vector3 = Vector3(
	deg_to_rad(-55),   # X：向下劈
	deg_to_rad(15),    # Y：轻微侧甩
	deg_to_rad(-25)    # Z：斜砍
)
@export var attack_swing_time: float = 0.12    # 挥出去用时
@export var attack_recover_time: float = 0.28  # 收回用时

@onready var camera: Camera3D = $Camera3D
# 新增：武器插座引用（注意路径是 Camera3D 的直接子节点）
@onready var weapon_holder: Node3D = $Camera3D/WeaponHolder

# --- 新增：技能相关 ---
@export_group("技能系统")
@export var ball_scene: PackedScene          # 在检查器里拖入 Ball.tscn
@export var ball_speed: float = 15.0
@export var spawn_offset: Vector3 = Vector3(1, 0.5, -1.5)  # 相对相机的生成偏移
## 在检查器里把五个 .tres 配置文件按顺序拖进来
@export var skill_datas: Array[SkillData] = [] 

var _current_skill_index: int = 0

var _bob_time: float = 0.0
var _weapon_rest_position: Vector3

# --- 新增：挥砍状态 ---
var _weapon_rest_rotation: Vector3
var _is_attacking: bool = false
var _attack_tween: Tween


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.current = true
	# 记录武器插座初始位置，摇摆后要回到这里
	_weapon_rest_position = weapon_holder.position


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		# 保持你原来的写法：直接旋转相机
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(
			camera.rotation.x,
			deg_to_rad(-89.0),
			deg_to_rad(89.0)
		)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# --- 新增：技能切换 (数字键 1~5) ---
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_5:
			_current_skill_index = event.keycode - KEY_1
			print("切换技能: ", skill_datas[_current_skill_index].skill_name)
	# --- 新增：左键攻击（必须在“重新捕获鼠标”分支之前） ---
	elif event.is_action_pressed("attack") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_try_attack()
		_cast_skill()
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector(
		"move_left", "move_right", "move_toward", "move_backend"
	)
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

	# 新增：更新武器摇摆
	_update_weapon_bob(delta)


func _update_weapon_bob(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()

	if horizontal_speed > 0.1 and is_on_floor():
		_bob_time += delta
		var offset := Vector3.ZERO
		# 上下 + 左右的 8 字形摆动
		offset.y = sin(_bob_time * bob_frequency * 2.0) * bob_amplitude
		offset.x = cos(_bob_time * bob_frequency) * bob_amplitude * 0.5
		weapon_holder.position = _weapon_rest_position + offset
	else:
		_bob_time = 0.0
		# 静止时平滑回位
		weapon_holder.position = weapon_holder.position.lerp(
			_weapon_rest_position, delta * 10.0
		)


# 新增：挥砍逻辑
func _try_attack() -> void:
	if _is_attacking:
		return
	_is_attacking = true

	if _attack_tween and _attack_tween.is_valid():
		_attack_tween.kill()

	_attack_tween = create_tween()
	# 1) 快速挥出去
	_attack_tween.tween_property(
		weapon_holder, "rotation",
		_weapon_rest_rotation + attack_swing_rotation,
		attack_swing_time
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# 2) 平滑收回到静止姿态
	_attack_tween.tween_property(
		weapon_holder, "rotation",
		_weapon_rest_rotation,
		attack_recover_time
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	# 3) 恢复后可再次攻击
	_attack_tween.tween_callback(func() -> void: _is_attacking = false)



func _cast_skill() -> void:
	if ball_scene == null or skill_datas.is_empty():
		return
		
	# 获取当前选中的技能数据
	var current_data := skill_datas[_current_skill_index]
	
	var ball := ball_scene.instantiate()
	get_tree().current_scene.add_child(ball)

	# 使用 SkillData 里的偏移量生成
	ball.global_position = camera.global_transform * spawn_offset
	
	# 发射方向
	var direction := -camera.global_transform.basis.z
	
	# 将数据传递给 Ball 并发射
	ball.setup(current_data, direction)
