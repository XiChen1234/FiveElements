extends Area3D

@export var sphere_radius: float = 0.2
@export_flags_3d_physics var ground_mask: int = 1

# 这些变量由外部传入的 SkillData 覆盖
var ball_gravity: float = 9.8
var velocity: Vector3 = Vector3.ZERO
var _stuck: bool = false

@onready var mesh: MeshInstance3D = $MeshInstance3D

## 供 Player 调用的初始化方法
func setup(data: SkillData, direction: Vector3) -> void:
	# 1. 替换材质
	if data.ball_material:
		mesh.material_override = data.ball_material
		
	# 2. 设置物理参数
	ball_gravity = data.ball_gravity
	velocity = direction.normalized() * data.ball_speed

func _physics_process(delta: float) -> void:
	if _stuck:
		return

	velocity.y -= ball_gravity * delta
	var motion := velocity * delta
	var space_state := get_world_3d().direct_space_state

	var from := global_position
	var to := from + motion
	if motion.length() > 0.001:
		to += motion.normalized() * sphere_radius

	var query := PhysicsRayQueryParameters3D.create(from, to, ground_mask)
	query.exclude = [self]
	var result := space_state.intersect_ray(query)

	if result.is_empty():
		global_position += motion
	else:
		global_position = result.position + result.normal * sphere_radius
		_stick(result.normal)

func _stick(normal: Vector3) -> void:
	_stuck = true
	velocity = Vector3.ZERO
	if normal.dot(Vector3.UP) < 0.99:
		var axis := Vector3.UP.cross(normal).normalized()
		var angle := Vector3.UP.angle_to(normal)
		rotate(axis, angle)
