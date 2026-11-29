extends Area2D

@export var vidas_maximas := 3   # Hasta cuantos corazones cura, por si se implementa más corazones.

func _ready() -> void:
	body_entered.connect(al_tocar)

	##LOGICA FLOTAR##
	# Sube y baja un poquito como los items, para que se vea que se puede coger.
	var flotar := create_tween().set_loops()
	flotar.tween_property($Sprite2D, "position:y", -4.0, 0.6)
	flotar.tween_property($Sprite2D, "position:y", 0.0, 0.6)

##LOGICA POCION##
# Si una hermana la coge, se llenan todos los corazones y la pocion desaparece.
func al_tocar(cuerpo: Node2D) -> void:
	if not cuerpo is CharacterBody2D:
		return
	var nivel = get_parent()
	nivel.vidas = vidas_maximas
	nivel.get_node("HUD").poner_vidas(nivel.vidas)
	queue_free()
