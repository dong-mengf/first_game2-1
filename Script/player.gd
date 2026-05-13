extends CharacterBody2D

# 玩家移动速度
@export var move_speed: float = 100
# 玩家基础速度（用于翻滚后恢复）
@export var speed: float = 100
# 动画控制器引用
@export var animator: AnimatedSprite2D
# 子弹预制场景，用于射击
@export var bullet_scene: PackedScene

# 翻滚时的速度
var roll_speed: float = 200.0
# 翻滚冷却时间（秒）
var roll_cooldown: float = 1.5
# 翻滚持续时间（秒）
var roll_time: float = 0.5
# 当前是否可以翻滚
var can_roll: bool = true
# 当前是否正在翻滚中
var is_rolling: bool = false

# 游戏是否已结束
var is_over: bool = false

# 节点首次进入场景树时调用
func _ready() -> void:
	Engine.max_fps = 60
	print('hello')

# 每物理帧调用，处理玩家移动、动画和输入
func _physics_process(delta: float) -> void:
	if not is_over:
		# 根据输入方向计算速度向量
		velocity = Input.get_vector("left", "right", "up", "down") * move_speed

		# 按下翻滚键且可以翻滚时，开始翻滚
		if Input.is_action_just_pressed("rolling") and can_roll:
			start_rolling()

		# 根据移动状态播放对应动画
		if velocity == Vector2(0, 0) and not is_rolling:
			# 静止时播放待机动画
			animator.play("idle")
			get_tree().current_scene.stop_run()
		elif not is_rolling:
			# 移动时播放跑步动画
			animator.play("run")
			if not get_tree().current_scene.run_node.is_playing():
				get_tree().current_scene.play_run()

		# 执行移动（考虑碰撞）
		move_and_slide()

		# 城墙生命值归零时，触发游戏结束
		if get_tree().current_scene.HP <= 0:
			game_over()

# 游戏结束处理
func game_over():
	if not is_over:
		print("die")
		# 播放死亡动画和游戏结束音效
		animator.play("die")
		is_over = 1
		get_tree().current_scene.play_game_over()
		get_tree().current_scene.show_game_over()
		# 等待3秒后重新加载当前场景
		await get_tree().create_timer(3).timeout
		get_tree().reload_current_scene()

# 发射子弹（由信号触发）
func _on_fire() -> void:
	if not is_over:
		# 实例化子弹，设置位置在玩家前方
		var bullet_node = bullet_scene.instantiate()
		bullet_node.position = position + Vector2(16, 7)
		get_tree().current_scene.play_shot()
		get_tree().current_scene.add_child(bullet_node)
		print("fire")
		# 2秒后清理子弹（防止跑出屏幕的子弹占用资源）
		await get_tree().create_timer(2).timeout
		if bullet_node:
			bullet_node.queue_free()

# 开始翻滚：短暂加速，然后进入冷却
func start_rolling():
	can_roll = false
	is_rolling = true
	print("rolling")
	# 切换到翻滚速度并播放翻滚动画
	move_speed = roll_speed
	animator.play("rolling")
	# 翻滚持续 roll_time 秒后恢复速度
	await get_tree().create_timer(roll_time).timeout
	is_rolling = false
	move_speed = speed
	# 翻滚冷却 roll_cooldown 秒后才能再次使用
	await get_tree().create_timer(roll_cooldown).timeout
	can_roll = true
