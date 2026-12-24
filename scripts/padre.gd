extends CharacterBody2D

# Padre jefe del 5.2. Pasea por su plataforma de lado a lado.
# No hace daño al tocarlo. Las niñas le dan toques al intentar calmarlo, el no hace daño a ellas directamente.
# Al darle el toque las niñas salen volando a donde empezaron.
# Toque 1: Se transforma, salen las cadenas y aparecen notas. Cogerlas abre las cadenas para nuevo toque.
# Toque 2: Se cierran las cadenas, deja de tirar del cielo y salen pelusas por el nivel. 
# Toque 3: Queda derrotado.
# Tocarlo derrotado: Salen las viñetas finales y después los créditos.
# Cada vez que hay que saltar sobre él le sale una flecha encima para facilitar entender la mecánica de boss.

signal tocado
signal derrotado

@export var recorrido := 80.0
@export var velocidad := 40.0
@export var escena_pelusa: PackedScene
@export var segundos_entre_ataques := 6.0
@export var pelusas_por_ataque := 4
@export var ancho_nivel := 1080.0
@export var frames_pelusa: SpriteFrames
@export var cadenas: TileMapLayer  # Capa de cadenas, empieza apagada.
@export var subida_cadenas := 150.0   # Cuántos píxeles suben y bajan las cadenas.
@export var segundos_cadenas := 1.0   # Lo que tardan en subir o bajar, igual que las de los botones.
@export var fuerza_temblor := 2.0   # Lo que se mueve la pantalla mientras se mueven las cadenas.
@export var laia: CharacterBody2D
@export var enara: CharacterBody2D
@export var notas: Node2D    # Contenedor con las notas.
@export var pelusas: Node2D  # Contenedor con las pelusas rojas.
@export var segundos_vuelo := 0.8
@export var invencible_vuelo := 0.5  # Lo que parpadean al aterrizar sin poder recibir daño -> Evitamos daño por cruzarnos con algo.
@export_file("*.tscn") var viñeta_final := "res://escenas/viñetas/viñeta_final.tscn"
@export var altura_flecha_humano := -80.0    # Altura de la flecha según el dibujo que tenga.
@export var altura_flecha_pelusa := -105.0   # Transformado es más alto.
@export var altura_flecha_final := -58.0     # De rodillas es más bajo.

var inicio_x := 0.0
var lado := 1
var atacando := false
var dolorido := false
var fase := 0  # 0 humano, 1 notas, 2 pelusas, 3 derrotado.
var listo_para_final := false  # Ya está de rodillas y se le puede tocar.
var inicio_laia := Vector2.ZERO   # Dónde empieza Laia.
var inicio_enara := Vector2.ZERO  # Dónde empieza Enara.
var y_cadenas := 0.0  # Altura de las cadenas en el editor, es donde se quedan cerradas.
var mover_cadenas: Tween  # El movimiento de las cadenas que está en marcha.

func _ready() -> void:
	inicio_x = position.x
	inicio_laia = laia.position
	inicio_enara = enara.position
	y_cadenas = cadenas.position.y
	$AnimatedSprite2D.play("andar")
	$Toque.body_entered.connect(al_tocar)
	_apagar(notas)
	_apagar(pelusas)
	notas.child_exiting_tree.connect(_al_irse_nota)
	pelusas.child_exiting_tree.connect(_al_irse_pelusa)
	poner_flecha(altura_flecha_humano)   # Al empezar hay que ir a tocarle.
	_bucle_ataques()

func _physics_process(_delta: float) -> void:
	##LOGICA ANDAR##
	# Anda de un lado a otro de su plataforma y se da la vuelta al llegar al borde. -> Modificable para extension plataforma.
	if atacando or dolorido or fase == 3:
		velocity.x = 0
	else:
		if position.x > inicio_x + recorrido:
			lado = -1
		elif position.x < inicio_x - recorrido:
			lado = 1
		velocity.x = velocidad * lado
		$AnimatedSprite2D.flip_h = lado == -1
	move_and_slide()

##LOGICA ENCENDER Y APAGAR##
# Apagado no se ve, no se mueve y no choca con nada.
func _apagar(grupo: Node2D) -> void:
	grupo.visible = false
	grupo.process_mode = Node.PROCESS_MODE_DISABLED

func _encender(grupo: Node2D) -> void:
	grupo.visible = true
	grupo.process_mode = Node.PROCESS_MODE_INHERIT

##LOGICA ATAQUES##
# Cada cierto tiempo tira pelusas del cielo. Desde el toque 2 ya no para evitar mucho ruido visual en pantalla.
func _bucle_ataques() -> void:
	while fase < 2:
		# Con false el temporizador se detiene en pausa. Al pausar generaba bug de poder llenar de pelusas todo.
		await get_tree().create_timer(segundos_entre_ataques, false).timeout
		if not dolorido and fase < 2:
			await _atacar()

##LOGICA LANZAR PELUSAS##
# Grita y suelta las pelusas. Divide el nivel en trozos iguales y cae una en cada trozo.
func _atacar() -> void:
	atacando = true
	$AnimatedSprite2D.play("gritar")
	if fase == 0:
		$SonidoRedoble.play()
	else:
		$SonidoRedoblePelusa.play()
	await get_tree().create_timer(0.6, false).timeout
	$SonidoLluvia.play()   # Una vez por tanda de pelusas.
	var trozo := ancho_nivel / pelusas_por_ataque
	for i in pelusas_por_ataque:
		var pelusa := escena_pelusa.instantiate()
		pelusa.position = Vector2(randf_range(i * trozo + 20, (i + 1) * trozo - 20), -20)
		get_parent().add_child(pelusa)
	await $AnimatedSprite2D.animation_finished
	atacando = false
	if not dolorido:
		$AnimatedSprite2D.play("andar")

##LOGICA TOCAR HERMANA##
# Solo cuenta la hermana que se está usando. Cada toque pasa a la siguiente fase.
func al_tocar(cuerpo: Node2D) -> void:
	if dolorido or not cuerpo is CharacterBody2D or not cuerpo.activa:
		return
	if fase == 3:
		if listo_para_final:
			_final()
		return
	$Flecha.hide()   # Ya le han dado. Vuelve cuando se pueda saltar otra vez sobre él.
	$SonidoRedoble.stop() 
	$SonidoRedoblePelusa.stop()
	tocado.emit()   # Suenan el golpe y el vuelo de las dos hermanas.
	_salir_volando(laia, inicio_laia)
	_salir_volando(enara, inicio_enara)
	if fase == 0:
		_transformarse()
	elif fase == 1:
		_segundo_toque()
	else:
		_derrota()
	$Marcador/Barra.frame = fase   # Una imagen por fase, de la barra llena a la vacía.

##LOGICA SALIR VOLANDO##
# La niña vuelve volando en línea recta a donde empezó.
# Mientras vuela se le apaga la física y al llegar se le vuelve a encender.
# Es invencible todo el vuelo (con la física apagada) y un ratito al aterrizar, 
# para que no le hagan daño las pelusas del camino.
func _salir_volando(hermana: CharacterBody2D, hasta: Vector2) -> void:
	hermana.invencible = invencible_vuelo
	hermana.set_physics_process(false)
	hermana.velocity = Vector2.ZERO
	var vuelo := create_tween()
	vuelo.tween_property(hermana, "position", hasta, segundos_vuelo)
	await vuelo.finished
	hermana.set_physics_process(true)

##LOGICA TOQUE 1: TRANSFORMACION##
# Cambia a los dibujos del padre pelusa, bajan las cadenas y aparecen las notas.
func _transformarse() -> void:
	dolorido = true
	fase = 1
	$AnimatedSprite2D.sprite_frames = frames_pelusa
	$AnimatedSprite2D.offset = Vector2(0, -240)
	$AnimatedSprite2D.play("transformacion")
	$SonidoTransformacion.play()   # Gruñido al transformarse.
	await $AnimatedSprite2D.animation_finished
	_cerrar_cadenas()
	_encender(notas)
	velocidad *= 1.5
	segundos_entre_ataques = 4.0
	pelusas_por_ataque += 1
	$AnimatedSprite2D.play("andar")
	dolorido = false

##LOGICA TOQUE 2##
# Bajan las cadenas, deja de tirar del cielo y salen las pelusas que andan.
func _segundo_toque() -> void:
	dolorido = true
	fase = 2
	_cerrar_cadenas()
	_encender(pelusas)
	$AnimatedSprite2D.play("dolor")
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("andar")
	dolorido = false

##LOGICA TOQUE 3: DERROTA##
# Hace la animación de morir y se queda de rodillas.
func _derrota() -> void:
	fase = 3
	$AnimatedSprite2D.play("morir")
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("derrotado")
	derrotado.emit()
	listo_para_final = true
	poner_flecha(altura_flecha_final)   # Hay que tocarle para acabar.

##LOGICA FINAL##
#Viñetas finales. Ellas ya llevan a los créditos.
func _final() -> void:
	listo_para_final = false
	get_tree().call_deferred("change_scene_to_file", viñeta_final)

##LOGICA CADENAS##
# Cuando se va la última nota o la última pelusa se abren las cadenas.
# Se compara con 1 porque la que se está yendo todavía cuenta.
func _al_irse_nota(_nodo: Node) -> void:
	if fase == 1 and notas.get_child_count() <= 1:
		_abrir_cadenas()
		poner_flecha(altura_flecha_pelusa)   # Ya se puede ir a por él.

func _al_irse_pelusa(_nodo: Node) -> void:
	if fase == 2 and pelusas.get_child_count() <= 1:
		_abrir_cadenas()
		poner_flecha(altura_flecha_pelusa)   # Ya se puede ir a por él.

##LOGICA FLECHA##
# Pone la flecha a la altura que toca y la enseña.
func poner_flecha(altura: float) -> void:
	$Flecha.position.y = altura
	$Flecha.mostrar()

##LOGICA MOVER CADENAS##
# Cerrar: Se encienden arriba y bajan hasta su sitio.
# Abrir: Suben y al llegar arriba se apagan.
# Mientras se mueven, la pantalla tiembla un poco.

func _cerrar_cadenas() -> void:
	if mover_cadenas:
		mover_cadenas.kill()
	cadenas.position.y = y_cadenas - subida_cadenas
	cadenas.enabled = true
	cadenas.get_node("SonidoSubir").stop()  # Ya no es tan necesario al modificar logica del nivel. 
	cadenas.get_node("SonidoBajar").play()
	mover_cadenas = create_tween()
	mover_cadenas.tween_property(cadenas, "position:y", y_cadenas, segundos_cadenas)
	_temblar()

func _abrir_cadenas() -> void:
	if mover_cadenas:
		mover_cadenas.kill()
	cadenas.get_node("SonidoBajar").stop()
	cadenas.get_node("SonidoSubir").play()
	mover_cadenas = create_tween()
	mover_cadenas.tween_property(cadenas, "position:y", y_cadenas - subida_cadenas, segundos_cadenas)
	mover_cadenas.tween_callback(_apagar_cadenas)
	_temblar()

func _apagar_cadenas() -> void:
	cadenas.enabled = false
	cadenas.position.y = y_cadenas

##LOGICA TEMBLOR##
# Igual que el bloque de la mina, mueve la cámara que se está usando de lado a lado
# y la deja en su sitio. Dura lo mismo que tardan las cadenas en moverse.
func _temblar() -> void:
	var camara := get_viewport().get_camera_2d()
	if camara == null:
		return
	var veces := int(segundos_cadenas / 0.04)
	var tiembla := create_tween()
	for i in veces:
		var lado_temblor := -1 if i % 2 == 0 else 1
		tiembla.tween_property(camara, "offset:x", lado_temblor * fuerza_temblor, 0.04)
	tiembla.tween_property(camara, "offset:x", 0.0, 0.04)
