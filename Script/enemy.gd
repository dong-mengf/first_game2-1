extends Area2D

# 史莱姆移动速度（向左移动）
@export var slime_speed = Vector2(-150, 0)
# 动画控制器引用
@export var animator = Area2D
# 史莱姆是否存活
var slime_life: bool = true
# 随机初始Y坐标，让史莱姆出现在不同高度
var A = randi_range(-125, 130)

# 节点首次进入场景树时调用
func _ready() -> void:
	Engine.max_fps = 60
	# 设置史莱姆的初始位置（X固定240，Y随机）
	position = Vector2(240, A)

# 每物理帧调用，delta 为上一帧到当前帧的时间间隔（秒）
func _physics_process(delta: float) -> void:
	if slime_life:
		# 存活状态下向左移动
		position += slime_speed * delta
	# 如果史莱姆飞出屏幕左侧，扣除城墙生命值并销毁
	if position < Vector2(-235, 0):
		get_tree().current_scene.HP -= 1
		queue_free()

# 与其他物体碰撞时调用
func _on_body_entered(body: Node2D) -> void:
	# 碰到玩家角色且史莱姆存活时，触发玩家死亡
	if body is CharacterBody2D and slime_life:
		print("hit")
		body.game_over()

# 被其他区域（如子弹）进入时调用
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("bullet"):
		# 击中史莱姆，增加分数
		get_tree().current_scene.score += 1
		# 史莱姆标记为死亡，停止移动
		slime_life = false
		print("SlimerDeath")
		# 播放死亡动画和音效
		animator.play("SlimerDeath")
		get_tree().current_scene.play_die()
		# 销毁子弹，等待动画结束后销毁自身
		area.queue_free()
		await get_tree().create_timer(0.5).timeout
		queue_free()
