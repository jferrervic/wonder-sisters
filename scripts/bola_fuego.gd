extends Area2D

# Bola de fuego del dragón del 4.3. Avanza en línea recta,

@export var velocidad := 300.0

var direccion := Vector2.RIGHT   # El dragón la cambia si dispara subiendo o bajando. Siempre recto para disparar.

func _ready() -> void:
	rotation = direccion.angle()
	area_entered.connect(al_tocar)
	body_entered.connect(al_tocar)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

##LOGICA MOVIMIENTO##
func _physics_process(delta: float) -> void:
	position += direccion * velocidad * delta

##LOGICA CHOQUE##
# Si lo que toca puede morir (como las pelusas), muere. La bola se gasta siempre.
func al_tocar(otro: Node2D) -> void:
	if otro.has_method("morir"):
		otro.morir()
	queue_free()
