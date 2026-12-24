extends CanvasLayer

@export var lleno: Texture2D   # Dibujo del corazón lleno.
@export var vacio: Texture2D   # Dibujo del corazón vacío.
@export var marco_3: Texture2D   # Marco de 3 corazones.
@export var marco_5: Texture2D   # Marco de 5 corazones (modo fácil).

##LOGICA MODO GRABACION##
func _ready() -> void:
	visible = not Ajustes.modo_grabacion   # Oculta toda la capa, incluido el contador de items.

##LOGICA CORAZONES##
# Solo se ven tantos corazones como el máximo elegido en opciones.
# Los que quedan, llenos. El resto vacíos.
func poner_vidas(vidas: int) -> void:
	var corazones = [$corazon1, $corazon2, $corazon3, $corazon4, $corazon5]
	for i in corazones.size():
		corazones[i].visible = i < Ajustes.vidas_maximas
		if i < vidas:
			corazones[i].texture = lleno
		else:
			corazones[i].texture = vacio
	# El marco va a juego con el número de corazones.
	if Ajustes.vidas_maximas == 5:
		$hud_corazones.texture = marco_5
	else:
		$hud_corazones.texture = marco_3

##LOGICA HERMANA ACTIVA##
# La que no se usa más oscura. Igual que en el nivel.
func poner_activa(laia_activa: bool) -> void:
	if laia_activa:
		$retratoLaia.modulate = Color(1, 1, 1)
		$retratoEnara.modulate = Color(0.5, 0.5, 0.5)
	else:
		$retratoLaia.modulate = Color(0.5, 0.5, 0.5)
		$retratoEnara.modulate = Color(1, 1, 1)

##LOGICA CONTADOR ITEMS##
# Enseña el marcador y el número de items cogidos.
func poner_items(cogidos: int, total: int) -> void:
	$marcoItems.visible = true
	$iconoItems.visible = true
	$cuentaItems.visible = true
	$cuentaItems.text = str(cogidos) + "/" + str(total)
