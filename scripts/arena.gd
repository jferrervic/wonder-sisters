extends Area2D

# Arena del 4.1 (coliseo).
# Entran las dos -> se cierra la entrada. Para salir hay que acabar todas las oleadas.
# Oleadas: hijos Oleada1, Oleada2... con los enemigos puestos en el editor.
# Pociones: Caen en los hijos SitioPocion1, SitioPocion2...

@export var verja_entrada: Node2D   # Empieza abierta.
@export var verja_salida: Node2D    # Empieza cerrada.
@export var alto_verja := 72.0      # Lo que sube al abrirse (3 tiles).
@export var limite_izq := 0         # Límites de la cámara durante la pelea.
@export var limite_der := 640
@export var premio: PackedScene     # Escena de la poción.
@export var oleadas_premio: Array[int] = [1, 3]   # Rondas que dan poción.
@export var fuerza_temblor := 4.0   # Píxeles que tiembla la pantalla.

# Las variables permiten poder expandir el coliseo, en un futuro se podria crear un modo especial. 

var oleadas: Array[Node2D] = []
var sitios_pocion: Array[Node2D] = []
var pociones_soltadas := 0
var actual := -1          # Oleada en juego (-1 = ninguna).
var empezada := false
var terminada := false
var esperando := false    # Entre oleadas no se comprueba nada.
var limites_antes := Vector2.ZERO
var y_entrada_cerrada := 0.0   # Altura de cada verja cerrada.
var y_salida_cerrada := 0.0

@onready var cartel = $Cartel/Label

func _ready() -> void:
	##LOGICA PREPARAR OLEADAS##
	# Se guardan en orden y se esconden. DISABLED = no se mueven ni chocan.
	for hijo in get_children():
		if hijo.name.begins_with("Oleada"):
			oleadas.append(hijo)
			hijo.visible = false
			hijo.process_mode = Node.PROCESS_MODE_DISABLED
		elif hijo.name.begins_with("SitioPocion"):
			sitios_pocion.append(hijo)
	cartel.modulate.a = 0.0
	##LOGICA PREPARAR VERJAS##
	# Se guarda su altura cerrada y la entrada se sube.
	y_entrada_cerrada = verja_entrada.position.y
	y_salida_cerrada = verja_salida.position.y
	verja_entrada.position.y -= alto_verja

func _physics_process(_delta: float) -> void:
	##LOGICA ENTRAR##
	# Empieza solo con las dos dentro, para que ninguna se quede fuera.
	if not empezada:
		var nivel = get_parent()
		var dentro := get_overlapping_bodies()
		if nivel.laia in dentro and nivel.enara in dentro:
			empezar()
		return
	if terminada or esperando:
		return
	##LOGICA OLEADA ACABADA##
	# Sin enemigos -> siguiente oleada.
	if oleadas[actual].get_child_count() == 0:
		siguiente_oleada()

##LOGICA EMPEZAR##
# Se cierra la entrada y la cámara se queda en la arena.
func empezar() -> void:
	empezada = true
	esperando = true
	$FlechaEntrada.hide()   # Ya están dentro.
	mover_verja(verja_entrada, y_entrada_cerrada)   # Baja la entrada.
	$SonidoCerrar.play()
	temblar_pantalla()
	var nivel = get_parent()
	var camara = nivel.laia.get_node("Camera2D")
	limites_antes = Vector2(camara.limit_left, camara.limit_right)
	poner_limites(limite_izq, limite_der)
	await get_tree().create_timer(1.0, false).timeout   # false = se para con la pausa.
	siguiente_oleada()

##LOGICA SIGUIENTE OLEADA##
# Sale el cartel y los enemigos caen desde arriba.
func siguiente_oleada() -> void:
	esperando = true
	actual += 1
	if actual in oleadas_premio:   # actual = rondas acabadas.
		soltar_premio()
	if actual >= oleadas.size():
		ganar()
		return
	poner_cartel("OLEADA " + str(actual + 1) + "/" + str(oleadas.size()))
	$SonidoOleada.play()   # Trompetas.
	await get_tree().create_timer(1.2, false).timeout
	var oleada := oleadas[actual]
	oleada.visible = true
	oleada.position.y = -300
	var caer := create_tween()
	caer.tween_property(oleada, "position:y", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await caer.finished
	oleada.process_mode = Node.PROCESS_MODE_INHERIT
	esperando = false

##LOGICA GANAR##
# Se abren las verjas y la cámara vuelve a seguir a las niñas.
func ganar() -> void:
	terminada = true
	poner_cartel("¡ARENA SUPERADA!")
	mover_verja(verja_entrada, y_entrada_cerrada - alto_verja)   # Suben las dos.
	mover_verja(verja_salida, y_salida_cerrada - alto_verja)
	$SonidoAbrir.play()
	$FlechaSalida.mostrar()   # Ya se puede salir.
	temblar_pantalla()
	poner_limites(int(limites_antes.x), int(limites_antes.y))

##LOGICA PREMIO##
# Cada poción cae en su sitio, en orden configurable.
func soltar_premio() -> void:
	if premio == null or pociones_soltadas >= sitios_pocion.size():
		return
	var sitio: Vector2 = sitios_pocion[pociones_soltadas].global_position
	pociones_soltadas += 1
	var pocion := premio.instantiate()
	get_parent().add_child(pocion)
	pocion.global_position = sitio - Vector2(0, 300)
	var caer := create_tween()
	caer.tween_property(pocion, "global_position", sitio, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

##LOGICA VERJAS##
# Mueve la verja a la altura que se decida.
func mover_verja(verja: Node2D, destino: float) -> void:
	var mover := create_tween()
	mover.tween_property(verja, "position:y", destino, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

##LOGICA TEMBLOR##
# Espera a que bajen las verjas y sacude la camara de lado a lado.
func temblar_pantalla() -> void:
	await get_tree().create_timer(0.4, false).timeout
	var nivel = get_parent()
	for nina in [nivel.laia, nivel.enara]:
		var camara = nina.get_node("Camera2D")
		var temblor := create_tween()
		for i in 4:
			temblor.tween_property(camara, "offset:x", fuerza_temblor, 0.04)
			temblor.tween_property(camara, "offset:x", -fuerza_temblor, 0.04)
		temblor.tween_property(camara, "offset:x", 0.0, 0.04)

##LOGICA CAMARA##
# Cambia los límites de las cámaras de las dos.
func poner_limites(izq: int, der: int) -> void:
	var nivel = get_parent()
	for nina in [nivel.laia, nivel.enara]:
		nina.get_node("Camera2D").limit_left = izq
		nina.get_node("Camera2D").limit_right = der

##LOGICA CARTEL##
# Aparece grande, se queda un momento y se va.
func poner_cartel(texto: String) -> void:
	cartel.text = texto
	cartel.pivot_offset = cartel.size / 2
	var cartel_tween := create_tween()
	cartel_tween.tween_property(cartel, "modulate:a", 1.0, 0.15)
	cartel_tween.parallel().tween_property(cartel, "scale", Vector2(1.2, 1.2), 0.15).from(Vector2(0.6, 0.6))
	cartel_tween.tween_property(cartel, "scale", Vector2.ONE, 0.1)
	cartel_tween.tween_interval(1.0)
	cartel_tween.tween_property(cartel, "modulate:a", 0.0, 0.3)
