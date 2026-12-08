extends Resource
class_name SkillData

## 技能名称（用于调试或UI显示）
@export var skill_name: String = "New Skill"
## 对应球的材质（直接拖入你的 earth_ball.tres 等）
@export var ball_material: Material
## 该技能的重力加速度
@export var ball_gravity: float = 9.8
## 发射初速度
@export var ball_speed: float = 15.0
