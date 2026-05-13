extends Area2D

# 子弹飞行速度（像素/秒）
@export var bullet_speed: float = 150

# 节点首次进入场景树时调用
func _ready() -> void:
	Engine.max_fps = 60
	# 3秒后自动销毁子弹，防止无限飞出屏幕
	await get_tree().create_timer(3).timeout
	queue_free()

# 每帧调用，delta 为上一帧到当前帧的时间间隔（秒）
func _process(delta: float) -> void:
	# 子弹向右匀速移动
	position += Vector2(bullet_speed, 0) * delta
	
