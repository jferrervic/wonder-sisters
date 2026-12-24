extends Area2D

# Botón morado. Van por parejas, dos botones morados con las mismas cadenas.
# Cada uno lo aprieta Laia o Enara, simultaneo para que funcione.
# Cuando los dos están pulsados a la vez, se quedan apretados para siempre
# y las cadenas suben y ya no bajan.

signal activado   # Avisa cuando se abren las cadenas.

@export var dibujo_pulsado: Texture2D   # Dibujo del botón ya apretado.
@export var cadenas: Node2D             # Lo que sube. Pon las mismas en los dos botones.
@export var subida := 72.0              # Cuántos píxeles suben las cadenas.

var pulsado := false
var abierto := false   # Ya se pulsaron los dos a la vez. Se quedan fijas.
var dibujo_normal: Texture2D
var y_cadenas := 0.0

func _ready() -> void:
	dibujo_normal = $Sprite2D.texture
	y_cadenas = cadenas.position.y
	body_entered.connect(al_pisar)
	body_exited.connect(al_quitar)
	add_to_group("botones_morados")   # Para que cada morado pueda mirar a su pareja.

##LOGICA QUIEN PULSA##
# Solo las hermanas, las cajas no valen.
func puede_pulsar(cuerpo: Node2D) -> bool:
	var nivel = get_parent()
	return cuerpo == nivel.laia or cuerpo == nivel.enara

##LOGICA PULSAR##
func al_pisar(cuerpo: Node2D) -> void:
	if pulsado or not puede_pulsar(cuerpo):
		return
	pulsado = true
	$SonidoBoton.play()   # Sonido al pisar el botón morado.
	$Sprite2D.texture = dibujo_pulsado
	if todos_pulsados():
		abrir()

##LOGICA SOLTAR##
# Mientras no se hayan pulsado los dos a la vez, al bajarse se suelta.
func al_quitar(cuerpo: Node2D) -> void:
	if abierto or not pulsado:
		return
	for otro in get_overlapping_bodies():
		if otro != cuerpo and puede_pulsar(otro):
			return
	pulsado = false
	$Sprite2D.texture = dibujo_normal

##LOGICA PAREJA##
# Mira si todos los morados que mueven estas cadenas están pulsados.
func todos_pulsados() -> bool:
	for boton in get_tree().get_nodes_in_group("botones_morados"):
		if boton.cadenas == cadenas and not boton.pulsado:
			return false
	return true

##LOGICA ABRIR##
# Los dos botones se quedan apretados y las cadenas suben para siempre.
func abrir() -> void:
	for boton in get_tree().get_nodes_in_group("botones_morados"):
		if boton.cadenas == cadenas:
			boton.abierto = true
			boton.get_node("Flecha").hide()   # Ya se quedan apretados, la flecha sobra.
	var mover = create_tween()
	mover.tween_property(cadenas, "position:y", y_cadenas - subida, 1.0)
	activado.emit()
