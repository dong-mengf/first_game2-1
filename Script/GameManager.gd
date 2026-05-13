extends Node2D

# 史莱姆预制场景，用于动态生成敌人
@export var slime_scene: PackedScene
# 玩家得分
var score: int = 0
# 城墙生命值
var HP: int = 3
# UI标签引用：分数显示
@export var score_label: Label
# UI标签引用：游戏结束提示
@export var game_over_label: Label
# UI标签引用：城墙生命值显示
@export var HP_label: Label
# 背景音乐播放器
@export var BGM_node: AudioStreamPlayer
# 敌人死亡音效播放器
@export var die_node: AudioStreamPlayer
# 射击音效播放器
@export var shot_node: AudioStreamPlayer
# 跑步音效播放器
@export var run_node: AudioStreamPlayer
# 游戏结束音效播放器
@export var game_over_node: AudioStreamPlayer

# 节点首次进入场景树时调用
func _ready() -> void:
	Engine.max_fps = 60
	# 游戏开始时播放背景音乐
	get_tree().current_scene.BGM_node.play()

# 每帧调用，更新UI显示
func _process(delta: float) -> void:
	score_label.text = "score:" + str(score)
	HP_label.text = "WallHP:" + str(HP)

# 生成一只新的史莱姆
func _spawn_slime() -> void:
	print("new_slime")
	var slime_node = slime_scene.instantiate()
	get_tree().current_scene.add_child(slime_node)

# 显示游戏结束文字
func show_game_over():
	game_over_label.visible = true

# 播放背景音乐
func play_BGM():
	BGM_node.play()

# 播放敌人死亡音效
func play_die():
	die_node.play()

# 播放射击音效
func play_shot():
	shot_node.play()

# 播放跑步音效
func play_run():
	run_node.play()

# 停止跑步音效
func stop_run():
	run_node.stop()

# 播放游戏结束音效
func play_game_over():
	game_over_node.play()
