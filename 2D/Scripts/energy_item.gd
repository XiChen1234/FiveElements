extends Resource
class_name EnergyItem

enum Element {
	QI, WOOD, FIRE, WATER, EARTH, METAL
}

enum Effect {
	NONE, 
	PENETRATE, # 金：穿透层数n
	REGENERATE, # 木：再生
	SPLIT,  # 木：分裂
	MOVE, # 水：移动
	EXPLODE, # 火：爆炸
	SOLIDIFY # 土：固化
}

@export_group("基础属性")
@export var element: Element = Element.QI
@export var effect: Effect = Effect.NONE
@export var amount: float = 0.0

@export_group("效果参数")
@export var param_int: int = 0 # 金：穿透层数/木：分裂数量
@export var param_float: float = 0.0 # 水：移动速度/火：爆炸半径
@export var duration: float = 0.0 # 水：移动持续时间/土：固化时间
