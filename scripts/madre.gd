extends CharacterBody2D

# Madre del 5.1. Va andando sola hacia la derecha por su camino
# Si encuentra algún tipo de obstaculo se detiene hasta quelas hermanas lo despejan.

@export var velocidad := 40.0
@export var gravedad := 900.0
@export var limite_caida := 260.0   # Más abajo de esto se ha caído de su camino. Por si acaso.

@onready var sprite := $AnimatedSprite2D
@onready var mira_delante := $MiraDelante
@onready var mira_suelo := $MiraSuelo

var inicio := Vector2.ZERO
var celebrando := false   # La pone el nivel a true cuando llega a la meta.
var miedo = null   # La pelusa que la ha asustado. Mientras exista, no anda.

func _ready() -> void:
	inicio = position

func _physics_process(delta: float) -> void:
	##LOGICA CELEBRAR##
	# Al llegar a la meta se queda quieta y contenta.
	if celebrando:
		velocity.x = 0
		sprite.play("celebrar")
		move_and_slide()
		return

	##LOGICA GRAVEDAD##
	if not is_on_floor():
		velocity.y += gravedad * delta

	##LOGICA ANDAR##
	# Anda si el camino está libre. Si no, se para.
	if puede_andar():
		velocity.x = velocidad
		sprite.play("andar")
	else:
		velocity.x = 0
		sprite.play("quieta")

	move_and_slide()

	##LOGICA CAIDA##
	if position.y > limite_caida:
		position = inicio
		velocity = Vector2.ZERO

##LOGICA CAMINO LIBRE##
# Mira con los dos rayos si puede seguir andando.
func puede_andar() -> bool:
	# Si una pelusa la ha asustado, espera hasta que desaparezca.
	if miedo != null and is_instance_valid(miedo):
		return false
	miedo = null
	if mira_delante.is_colliding():
		# Si lo que tiene delante es un enemigo, se lo apunta para no olvidarlo.
		if mira_delante.get_collider() is Area2D:
			miedo = mira_delante.get_collider()
		return false
	if not mira_suelo.is_colliding():
		return false
	return true
