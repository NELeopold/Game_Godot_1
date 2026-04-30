extends CharacterBody2D
class_name Enemy

enum{
	IDLE,
	ATTACK,
	CHAICE,
	DAMAGE,
	DEATH,
	RECOVER
}
# GET SET
var state: int = 0:
	set(value):
		state = value
		match state:
			IDLE:
				Idle_state()
			ATTACK:
				Attack_state()
			DAMAGE:
				damage_state()
			DEATH:
				death_state()
			RECOVER:
				recover_state()


@onready var animPlayer = $AnimationPlayer
@onready var sprite = $AnimatedSprite2D
var player = Vector2.ZERO
var direction = Vector2.ZERO
var damage = 20
var move_speed = 150

func _ready() -> void:
	state = CHAICE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if state == CHAICE:
		chaice_state()
		
	move_and_slide()	

	player = Global.player_pos

func _on_attack_range_body_entered(_body: Node2D) -> void:
	state = ATTACK

func damage_state():
	velocity.x = 0
	damage_anim()
	animPlayer.play("Damage")
	await animPlayer.animation_finished
	state = IDLE

func death_state():
	velocity.x = 0
	animPlayer.play("Daeth")
	await animPlayer.animation_finished

	queue_free()

func recover_state():
	velocity.x = 0
	animPlayer.play("racover")
	await animPlayer.animation_finished
	if $AttackDirection/AttackRange.has_overlapping_bodies():
		state = ATTACK
	else:
		state = IDLE

func Idle_state():
	velocity.x = 0
	animPlayer.play("Idle")
	state = CHAICE

func Attack_state():
	velocity.x = 0
	animPlayer.play("Attack")
	await  animPlayer.animation_finished
	state = RECOVER

func chaice_state():
	animPlayer.play("Run")
	direction = (player - self.position).normalized()
	if direction.x < 0:
		sprite.flip_h = true
		$AttackDirection.rotation_degrees = 180
	else:
		sprite.flip_h = false
		$AttackDirection.rotation_degrees = 0
	velocity.x = direction.x * move_speed
	
func _on_hit_box_area_entered(_area: Area2D) -> void:
	Signals.emit_signal("enemy_attack", damage)
#Отскакивание от удара
func damage_anim():
	direction = (player - self.position).normalized()
	velocity.x = 0
	if direction.x < 0:
		velocity.x += 200
	elif direction.x > 0:
		velocity.x -= 200
	var tween = get_tree().create_tween()
	tween.tween_property(self, "velocity", Vector2.ZERO, 0.1)


func _on_run_timeout() -> void:
	move_speed = move_toward(move_speed,randi_range(120,160), 100)
