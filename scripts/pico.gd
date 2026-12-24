extends Area2D

# Pico para romper el bloque de la mina. Igual que las notas,
# pero al cogerlo avisa al bloque para que pierda un trozo.
# El bloque está en el grupo "bloque_mina", así no hace falta saber dónde está.

var cogido := false

func _ready() -> void:
	body_entered.connect(al_tocar)

	##LOGICA FLOTAR##
	# Sube y baja un poquito para que se vea que se puede coger.
	var flotar := create_tween().set_loops()
	flotar.tween_property($Sprite2D, "position:y", -4.0, 0.6)
	flotar.tween_property($Sprite2D, "position:y", 0.0, 0.6)

##LOGICA COGER##
# Lo coge cualquiera de las dos. Avisa al bloque, se hace grande y desaparece.
func al_tocar(cuerpo: Node2D) -> void:
	if cogido or not cuerpo is CharacterBody2D:
		return
	cogido = true
	$SonidoItem.play()   # Sonido al recoger el objeto.
	get_tree().call_group("bloque_mina", "picazo")
	var irse := create_tween()
	irse.tween_property(self, "scale", Vector2(1.6, 1.6), 0.25)
	irse.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	irse.tween_callback(queue_free)
