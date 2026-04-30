extends CharacterBody2D

enum{
	MOVE,
	ATTACK,
	CRICATTACK,
	BLOCK,
	SLIDE,
	DAMAGE,
	DEATH
}

var gravivty = ProjectSettings.get_setting("physics/2d/default_gravity")
const SPEED = 150.0
const JUMP_VELOCITY = -300.0
var gold = 0
var redgold = 0
@onready var stats = $stats

@onready var anim = $AnimatedSprite2D
@onready var animPlayer = $AnimationPlayer
@onready var leafs: GPUParticles2D = $Leafs
@onready var smack: AudioStreamPlayer = $Sounds/smack
var state = MOVE
var run_Speed = 1
var combo = false
var attack_cooldawn = false

var is_dead = false
var damage_basic = 10
var damage_multiplane = 1
var damage_current
var recovery = false

func _ready():
	Signals.connect("enemy_attack", Callable(self,"_on_damage_recived"))

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	match state:
		MOVE:
			move_state()
		ATTACK:
			Attack_state()
		CRICATTACK:
			CritAttack_state()
		BLOCK:
			Block_state()
		SLIDE:
			Slide_state()
		DAMAGE:
			damage_state()
		DEATH:
			death_state()
	
	Global.player_damage = damage_basic * damage_multiplane
	# ГРАВИТАЦИЯ.
	if not is_on_floor():
		velocity.y += gravivty * delta
	if velocity.y > 0:
		animPlayer.play("fall")	
	
	move_and_slide()
	
	Global.player_pos = self.position
	
func death_state():
	is_dead = true
	velocity = Vector2.ZERO
	anim.play("death")
	await get_tree().create_timer(0.8).timeout 
	queue_free()
	get_tree().change_scene_to_file("res://menu.tscn")
	
func move_state():
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED * run_Speed
		if velocity.y == 0:
			if run_Speed == 1:
				animPlayer.play("Walk")
			else:
				animPlayer.play("Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if velocity.y == 0:
			animPlayer.play("Idle")
			
	if direction == -1:
		anim.flip_h = true
		$Attackdirection.rotation_degrees = 200
	elif direction == 1:
		anim.flip_h = false
		$Attackdirection.rotation_degrees = 0
	if Input.is_action_pressed("Run") and not recovery:
		run_Speed = 1.5
		stats.stamina -= stats.run_cost
	else:
		run_Speed = 1
		
	#БЛОК
	if Input.is_action_pressed("block"):
		state = BLOCK
	#Скользить
	if Input.is_action_just_pressed("slide") and velocity.x != 0:
		if not recovery:
			stats.stamina_cost = stats.slide_cost
			if stats.stamina > stats.stamina_cost:
				state = SLIDE
	#атакa
	if Input.is_action_just_pressed("attack"):
		if not recovery:
			stats.stamina_cost = stats.attack_cost
			if attack_cooldawn == false and stats.stamina > stats.stamina_cost:
				state = ATTACK

func Block_state():
	if not recovery:
		stats.stamina -= stats.block_cost
		velocity.x = 0
		animPlayer.play("Block")
		if Input.is_action_just_released("block") or recovery:
			state = MOVE

func Slide_state():
	
	animPlayer.play("Slide")
	await animPlayer.animation_finished
	state = MOVE

func Attack_state():
	stats.stamina_cost = stats.attack_cost
	damage_multiplane = 1
	if Input.is_action_just_pressed("attack") and combo == true and stats.stamina > stats.stamina_cost:
		state = CRICATTACK
	velocity.x = 0
	animPlayer.play("Attack")
	await animPlayer.animation_finished
	Attack_freeze()
	state = MOVE

func CritAttack_state():
	damage_multiplane = 2
	animPlayer.play("CritAttack")
	await  animPlayer.animation_finished
	state = MOVE

func Combo():
	combo = true
	await animPlayer.animation_finished
	combo = false

func Attack_freeze():
	attack_cooldawn = true
	await  get_tree().create_timer(0,7).timeout
	attack_cooldawn = false

func damage_state():
	anim.play("damage")
	await anim.animation_finished
	state = MOVE

func _on_damage_recived(enemy_damage):
	smack.play()
	if state == BLOCK:
		enemy_damage /= 2
	elif state == SLIDE:
		enemy_damage = 0
	else:
		state = DAMAGE
		damage_anim()
	if is_dead:
		return
	stats.health -= enemy_damage
	if stats.health <= 0:
		stats.health = 0
		state = DEATH

func _on_stats_no_stamina() -> void:
	recovery = true
	await get_tree().create_timer(2).timeout
	recovery = false
#Отскакивание от удара
func damage_anim():
	velocity.x = 0
	anim.modulate = Color(1,0,0,1)
	if anim.flip_h == true:
		velocity.x += 200
	else:
		velocity.x -= 200
	var tween = get_tree().create_tween()
	#tween.parallel().tween_property(anim, "velocity", Vector2.ZERO, 0.1)
	## GPT изменение (вернуть закоменченный)
	tween.parallel().tween_property(self, "velocity:x", 0, 0.3)
	tween.parallel().tween_property(anim, "modulate", Color(1,1,1,1), 0.15)

func steps():
	leafs.emitting = true
	leafs.one_shot = true
