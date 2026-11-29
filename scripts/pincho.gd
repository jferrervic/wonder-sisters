extends Area2D

@export var distancia := 48.0   # Cuanto la aparta del pincho.

func _ready() -> void:
	body_entered.connect(al_tocar)

##LOGICA PINCHO##
# Si una hermana lo toca, vuelve a un lado del pincho (por donde vino) y pierde un corazón como en los agujeros.
func al_tocar(cuerpo: Node2D) -> void:
	if not cuerpo.has_method("caida"):
		return
	var lado := -1.0
	if cuerpo.global_position.x > global_position.x:
		lado = 1.0
	cuerpo.sitio_seguro = Vector2(global_position.x + lado * distancia, cuerpo.global_position.y - 10)
	cuerpo.caida()
