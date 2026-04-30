extends Node2D

enum{
	MORNING,
	DAY,
	EVENINC,
	NIGHT
}
@onready var light = $DirectionalLight2D
@onready var pointLight = $PointLight2D
@onready var pointLight1 = $PointLight2D2
@onready var dayText = $CanvasLayer/day
@onready var animPlayer = $CanvasLayer/AnimationPlayer
@onready var player = $Player/Player
#@onready var stats = $CanvasLayer


var state: int = MORNING

var day_count: int

func _ready() -> void:
	Global.gold = 0
	light.enabled = true
	day_count = 1# пеменять на 0
	set_dayText()
	day_text_tade()

func morning_state():
	var tween = get_tree().create_tween()
	tween.tween_property(light,"energy", 0.2, 28)
	var tween1 = get_tree().create_tween()
	tween1.tween_property(pointLight,"energy", 0, 20)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(pointLight1,"energy", 0, 20)
	
func evening_state():
	var tween = get_tree().create_tween()
	tween.tween_property(light,"energy", 0.95, 20)
	var tween1 = get_tree().create_tween()
	tween1.tween_property(pointLight,"energy", 1.5, 20)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(pointLight1,"energy", 1.5, 20)
	
	
func _on_day_o_rnight_timeout() -> void:
	match state:
		MORNING:
			morning_state()
		EVENINC:
			evening_state()
	if state < 3:
		state += 1 
	else:
		state = MORNING
		day_count +=1
		set_dayText()
		day_text_tade()
	
	Signals.emit_signal("day_time",state, day_count)
	
func day_text_tade():
	animPlayer.play("day_tade_in")
	await get_tree().create_timer(3).timeout
	animPlayer.play("day_tade_out")		

func set_dayText():
	dayText.text = "Day " + str(day_count)
