extends Node2D

const ESCENA_SIN_VIDAS := preload("res://escenas/sinVidas.tscn")

@export var musica: AudioStream
@export_file("*.tscn") var siguiente := "res://escenas/creditos.tscn"
@export var caida_maxima := 0.0
@export var limite_caida := 1000.0   # Más abajo de esta se ha caído por un hueco.
@export var distancia_sonido := 400.0   # Píxeles antes del límite a los que suena la caída.
@export var con_madre := false   # Solo en el 5.1: La meta se enciende cuando llega la madre.

@onready var laia = $laia
@onready var enara = $enara

var terminado := false
var vidas := 3
var items_total := 0      # Items que hay que coger (0 = ninguna).
var items_cogidos := 0
var madre_llego := false   # En el 5.1, si la madre ya ha llegado a la meta.

func _ready() -> void:
	Musica.poner(musica)
	# Si hemos perdido las vidas, la estrella que está en root ya se encarga de abrir.
	if not get_tree().root.has_node("sinVidas"):
		var cortinilla = ESCENA_SIN_VIDAS.instantiate()
		cortinilla.solo_abrir = true
		add_child(cortinilla)

	laia.activa = true
	# Al empezar Laia activa y todos los corazones llenos (3 o 5 según opciones dificultad).
	vidas = Ajustes.vidas_maximas
	$HUD.poner_activa(true)
	$HUD.poner_vidas(vidas)
	##LOGICA ITEMS##
	# Cuenta los items del nivel. Si hay alguno enseña el contador.
	items_total = get_tree().get_nodes_in_group("items").size()
	if items_total > 0:
		$HUD.poner_items(0, items_total)
		## META VIEJA ##
		#$Meta.modulate.a = 0.4   # Meta medio transparente hasta coger todo.
	## META NUEVA ##
	# La meta empieza apagada sola por el autoplay.
	# Si el nivel no tiene items ya esta disponible desde el principio.
	# En el 5.1 se queda apagada hasta que llegue la madre.
	if items_total == 0 and not con_madre:
		$Meta/AnimatedSprite2D.play("disponible")

##LOGICA CAMBIO DE HERMANA##
# Con el nivel terminado (celebrando o sin vidas) ya no se puede cambiar.
func _unhandled_input(event: InputEvent) -> void:
	if terminado:
		return
	if event.is_action_pressed("cambiar"):
		laia.activa = not laia.activa
		enara.activa = not enara.activa
		var hermana = laia if laia.activa else enara
		hermana.get_node("SonidoCambio").play()   # Suena la hermana que se activa.
		# El HUD oscurece la que no se usa.
		$HUD.poner_activa(laia.activa)

func _physics_process(_delta: float) -> void: # "Utilizamos _ para obviar el valor delta"
	caida_suave()
	caer_al_vacio()
	llegada_madre()
	comprobar_meta()

##LOGICA CAIDA SUAVE##
# en el sueño se cae despacito, como flotando (0 = caida normal)
func caida_suave() -> void:
	if caida_maxima > 0:
		if laia.velocity.y > caida_maxima:
			laia.velocity.y = caida_maxima
		if enara.velocity.y > caida_maxima:
			enara.velocity.y = caida_maxima

##LOGICA VIDAS##
# Quita un corazón. Sin corazones, el subnivel empieza de nuevo.
func quitar_vida() -> void:
	if terminado:
		return
	vidas -= 1
	$HUD.poner_vidas(vidas)
	if vidas == 0:
		terminado = true
		$Pausa.process_mode = Node.PROCESS_MODE_DISABLED   # Mientras se cierra la pantalla no se puede pausar.
		# La estrella se encarga de reiniciar cuando la pantalla ya está negra.
		get_tree().root.add_child(ESCENA_SIN_VIDAS.instantiate())

##LOGICA CAER AL VACIO##
# El sonido avisa antes de que la hermana vuelva al sitio seguro.
func caer_al_vacio() -> void:
	var aviso := limite_caida - distancia_sonido
	if laia.position.y > aviso:
		laia.sonar_caida()
	if enara.position.y > aviso:
		enara.sonar_caida()

	if laia.position.y > limite_caida:
		laia.caida()
	if enara.position.y > limite_caida:
		enara.caida()

##LOGICA LLEGADA MADRE##
# Solo en el 5.1: Cuando la madre llega al lado de la meta, celebra y la meta se enciende.
# 90 = se para junto al escalón de la meta, antes de subirlo.
func llegada_madre() -> void:
	if not con_madre or madre_llego:
		return
	if $Madre.position.x > $Meta.position.x - 90:
		madre_llego = true
		$Madre.celebrando = true
		$Meta/AnimatedSprite2D.play("disponible")
		$Meta/SonidoDisponible.play()   # Sonido para la madre desbloquea la meta.

##LOGICA FIN DEL NIVEL##
# Con las dos en la meta se celebra y se pasa al siguiente nivel.
# Mientras se celebra no se puede pausar. (ERROR ARREGLADO)
func comprobar_meta() -> void:
	if terminado:
		return
	# Si faltan items por coger la meta todavía no funciona.
	if items_cogidos < items_total:
		return
	# En el 5.1 la meta no funciona hasta que llegue la madre.
	if con_madre and not madre_llego:
		return
	var dentro = $Meta.get_overlapping_bodies()
	if laia in dentro and enara in dentro:
		## META NUEVA ##
		# Estan las dos, la meta se ilumina.
		$Meta/AnimatedSprite2D.play("finalizada")
		$Meta/SonidoDisponible.stop()
		completar()

##LOGICA NIVEL COMPLETADO##
# Suena la victoria, celebran, sale el cartel y se cierra la estrella.
# La usa la meta y también el mini dragón del 4.2, que acaba el nivel sin pasar por la meta.
func completar() -> void:
	terminado = true
	$Pausa.process_mode = Node.PROCESS_MODE_DISABLED   # Ya no se puede abrir la pausa.
	Musica.quitar()   # Deja sonar la música de la meta.
	$Meta/SonidoVictoria.play()   # Música al completar el nivel.
	laia.celebrando = true
	enara.celebrando = true
	$Completado.visible = true
	# Dejamos que se lea el cartel y cerramos la estrella con la música de la meta.
	await get_tree().create_timer(0.7, false).timeout
	var cortinilla = ESCENA_SIN_VIDAS.instantiate()
	cortinilla.solo_cerrar = true
	add_child(cortinilla)
	create_tween().tween_property($Completado/Label, "modulate:a", 0.0, 0.2)
	await cortinilla.estrella.animation_finished
	get_tree().change_scene_to_file(siguiente)

##LOGICA ITEMS##
# Contador items cogidos.
func coger_item() -> void:
	items_cogidos += 1
	$HUD.poner_items(items_cogidos, items_total)
	# Ya están todos -> la meta se enciende.
	if items_cogidos == items_total and not con_madre:
		## META VIEJA ##
		#$Meta.modulate.a = 1.0
		## META NUEVA ##
		# Sale el cartel de salida.
		$Meta/AnimatedSprite2D.play("disponible")
		await get_tree().create_timer(0.2, false).timeout   # Deja sonar el último ítem.
		if not terminado:
			$Meta/SonidoDisponible.play()
