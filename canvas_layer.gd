extends CanvasLayer

signal no_stamina()
@onready var health_bar = $health_bar
@onready var stamina_bar = $Stamina
#@onready var health_text = $Health_text
#@onready var health_anim = $Health_anim
@onready var health_anim: AnimationPlayer = $"../Health_anim"
@onready var health_text: Label = $"../Health_text"

var max_health = 120
var stamina_cost
var attack_cost = 10
var block_cost = 0.5
var slide_cost = 20
var run_cost = 0.3
var old_health = max_health

# ✅ Инициализируем health прямо при объявлении!
var health = max_health:
	set(value):
		health = clamp(value, 0, max_health)
		health_bar.value = health
		if health_text != null:
			var difference = health - old_health
			health_text.text = str(difference)
			old_health = health
			if difference < 0:
				health_anim.play("damage_recived")
			elif difference > 0:
				health_anim.play("health_recived")
		else:
			old_health = health

var stamina = 50:
	set(value):
		stamina = value
		if stamina < 1:
			emit_signal("no_stamina")

func _ready() -> void:
	if health_text == null:
		push_error("Не найден узел Health_text! Проверь имя и расположение.")
	if health_anim == null:
		push_error("Не найден узел Health_anim! Проверь имя и расположение.")
	######## ГПТ редактировал(если что убарть if)
	if health_text != null:
		health_text.modulate.a = 0
	if health_bar != null:
		# Убираем дублирование — health уже инициализирован
		health_bar.max_value = max_health
		health_bar.value = max_health

func _process(delta: float) -> void:
	stamina_bar.value = stamina
	if stamina < 100:
		stamina += 10 * delta

func stamina_consuption():
	stamina -= stamina_cost

func _on_health_regen_timeout() -> void:
	health += 1  # ✅ Теперь безопасно — health точно не null!
