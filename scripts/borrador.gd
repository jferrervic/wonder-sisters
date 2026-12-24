extends StaticBody2D

# Plataforma que hace rebotar. Si una hermana cae encima, sale disparada hacia arriba.

@export var fuerza := -420.0   # Lo fuerte que rebota (más negativo = más alto).

func _ready() -> void:
	$Rebote.body_entered.connect(al_tocar)

##LOGICA REBOTE##
# Al aterrizar encima, la hermana sale para arriba y el borrador hace su animación.
func al_tocar(cuerpo: Node2D) -> void:
	var nivel = get_parent()
	if cuerpo != nivel.laia and cuerpo != nivel.enara:
		return
	cuerpo.velocity.y = fuerza
	$SonidoRebote.play()   # Sonido al rebotar en el borrador.
	# Se para antes por si todavía estaba rebotando, así empieza otra vez desde el principio.
	$AnimatedSprite2D.stop()
	$AnimatedSprite2D.play("rebotar")
