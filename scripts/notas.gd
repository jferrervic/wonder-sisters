extends Area2D

# Nota de la pelea del padre. Igual que los items pero no cuenta para la meta.
# El padre sabe cuántas quedan mirando el nodo Notas.

@export var dibujo: Texture2D  # Para cambiar el dibujo de la nota.

var cogida := false

func _ready() -> void:
	if dibujo != null:
		$Sprite2D.texture = dibujo
	body_entered.connect(al_tocar)

	##LOGICA FLOTAR##
	# Sube y baja un poquito para que se vea que se puede coger.
	var flotar := create_tween().set_loops()
	flotar.tween_property($Sprite2D, "position:y", -4.0, 0.6)
	flotar.tween_property($Sprite2D, "position:y", 0.0, 0.6)

##LOGICA COGER##
# La coge cualquiera de las dos. Se hace grande, desaparece y se borra.
func al_tocar(cuerpo: Node2D) -> void:
	if cogida or not cuerpo is CharacterBody2D:
		return
	cogida = true
	$SonidoItem.play()   # Sonido al recoger el objeto.
	var irse := create_tween()
	irse.tween_property(self, "scale", Vector2(1.6, 1.6), 0.25)
	irse.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	irse.tween_callback(queue_free)
