extends Area2D

func _ready() -> void:
	body_entered.connect(al_tocar)

	##LOGICA FLOTAR##
	# Sube y baja un poquito como los items, para que se vea que se puede coger.
	var flotar := create_tween().set_loops()
	flotar.tween_property($Sprite2D, "position:y", -4.0, 0.6)
	flotar.tween_property($Sprite2D, "position:y", 0.0, 0.6)

##LOGICA POCION##
# Si una hermana la coge, se llenan todos los corazones (3 o 5 según opciones) y la pocion desaparece.
# Con todos los corazones llenos no se coge, se queda ahí para cuando haga falta.
func al_tocar(cuerpo: Node2D) -> void:
	if not cuerpo is CharacterBody2D or not visible:
		return
	var nivel = get_parent()
	if nivel.vidas >= Ajustes.vidas_maximas:
		return   # Ya tiene todos los corazones, no se gasta.
	nivel.vidas = Ajustes.vidas_maximas   # Antes usaba su propio vidas_maximas.
	nivel.get_node("HUD").poner_vidas(nivel.vidas)
	hide()
	$CollisionShape2D.set_deferred("disabled", true)
	$SonidoPocion.play()   # Sonido de curación.
	await $SonidoPocion.finished
	queue_free()
	
	
