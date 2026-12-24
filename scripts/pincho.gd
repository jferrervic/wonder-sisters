extends Area2D

# Pincho. Si una hermana lo toca se hace daño y vuelve al último suelo que pisó, nunca hacia delante.

@export var apartar := 20.0   # Lo que la separa del sitio seguro, alejándola del pincho.

func _ready() -> void:
	body_entered.connect(al_tocar)

##LOGICA PINCHO##
# El sitio seguro es el último suelo que pisó antes de tocar el pincho, por donde vino.
# La devuelve ahí y la aparta un poco más hacia ese lado para que no quede pegada al pincho.
func al_tocar(cuerpo: Node2D) -> void:
	if not cuerpo is CharacterBody2D:
		return
	var seguro: Vector2 = cuerpo.get_parent().to_global(cuerpo.sitio_seguro)
	var lado := signf(seguro.x - global_position.x)
	if lado == 0:
		lado = -1.0
	cuerpo.global_position = seguro + Vector2(lado * apartar, 0)
	cuerpo.velocity = Vector2.ZERO
	cuerpo.reset_physics_interpolation()   # Para que no se vea deslizar hasta el sitio nuevo.
	cuerpo.herida()
