extends Area2D

# Botón del suelo que sube unas cadenas o activa plataformas.
# Rojo -> Solo lo aprieta Enara y se queda pulsado para siempre.
# Verde -> Lo aprieta cualquiera de las dos o una caja y hay que mantelero pulsado.

@export var dibujo_pulsado: Texture2D   # Dibujo del botón ya apretado.
@export var cadenas: Node2D             # Lo que sube al pulsar.
@export var subida := 72.0              # Cuántos píxeles suben las cadenas, se puede modificar en inspector.
@export var verde := false              # Activado = botón verde.

var pulsado := false
var dibujo_normal: Texture2D
var y_cadenas := 0.0
var mover: Tween

func _ready() -> void:
	# Se apunta cómo era todo al empezar, para poder volver.
	dibujo_normal = $Sprite2D.texture
	y_cadenas = cadenas.position.y
	body_entered.connect(al_pisar)
	body_exited.connect(al_quitar)
	add_to_group("botones")   # Para que los botones puedan hacer lo mismo a la vez y no cree conflicto.

##LOGICA QUIEN PULSA##
# Rojo -> solo Enara. Verde -> Enara, Laia o una caja.
func puede_pulsar(cuerpo: Node2D) -> bool:
	var nivel = get_parent()
	if cuerpo == nivel.enara:
		return true
	if verde and (cuerpo == nivel.laia or cuerpo is RigidBody2D):
		return true
	return false

##LOGICA PULSAR##
func al_pisar(cuerpo: Node2D) -> void:
	if pulsado or not puede_pulsar(cuerpo):
		return
	pulsado = true
	$Sprite2D.texture = dibujo_pulsado
	mover_cadenas(y_cadenas - subida)

##LOGICA SOLTAR##
# Solo el verde se suelta. y solo si ya no queda nada encima.
func al_quitar(cuerpo: Node2D) -> void:
	if not verde or not pulsado:
		return
	for otro in get_overlapping_bodies():
		if otro != cuerpo and puede_pulsar(otro):
			return
	pulsado = false
	$Sprite2D.texture = dibujo_normal
	# Si otro boton de las mismas cadenas sigue pisado no se bajan, antes se bajaban igual.
	for otro_boton in get_tree().get_nodes_in_group("botones"):
		if otro_boton != self and otro_boton.cadenas == cadenas and otro_boton.pulsado:
			return
	mover_cadenas(y_cadenas)

##LOGICA MOVER CADENAS##
# Las cadenas van poco a poco a la altura que se le diga (en 1 segundo).
func mover_cadenas(altura: float) -> void:
	if mover != null:
		mover.kill()
	mover = create_tween()
	mover.tween_property(cadenas, "position:y", altura, 1.0)
