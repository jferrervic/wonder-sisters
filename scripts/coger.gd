extends Area2D

@export var dibujo: Texture2D          # Para cambiar aspecto del item recoleccionable.

var cogido := false

func _ready() -> void:
	add_to_group("items")
	if dibujo != null:
		$Sprite2D.texture = dibujo
	body_entered.connect(al_tocar)
	
	##LOGICA FLOTAR##
	# Sube y baja un poquito para que se vea que se puede coger.
	var flotar := create_tween().set_loops()
	flotar.tween_property($Sprite2D, "position:y", -4.0, 0.6)
	flotar.tween_property($Sprite2D, "position:y", 0.0, 0.6)

##LOGICA COGER##
# Lo coge cualquiera de las dos. Se hace grande, desaparece y el nivel lo apunta.
func al_tocar(cuerpo: Node2D) -> void:
	var nivel = get_parent()
	if cogido or (cuerpo != nivel.laia and cuerpo != nivel.enara):
		return
	cogido = true
	$SonidoItem.play()   # Sonido al recoger el objeto.
	nivel.coger_item()
	var irse := create_tween()
	irse.tween_property(self, "scale", Vector2(1.6, 1.6), 0.25)
	irse.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	irse.tween_callback(queue_free)
