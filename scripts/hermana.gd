extends CharacterBody2D

const SONIDO_CAIDA := preload("res://escenas/sonido_caida.tscn")

@export var activa := false
@export var velocidad := 150.0
@export var salto := -300.0
@export var color_flecha := Color("83c5ef")
@export var puede_empujar := false
@export var puede_agacharse := false
@export var alto_bola := 28.0
@export var ropa: SpriteFrames
@export var altura_subsuelo := 0.0   # Mas abajo de esta y esta en el subsuelo (0 = nivel sin subsuelo).
@export var tiempo_coyote := 0.1     # Segundos que aún puede saltar después de salir de un borde.
@export var tiempo_buffer := 0.12    # Segundos que se recuerda el salto si se pulsa antes de tocar el suelo.
@export var duracion_golpe := 0.35   # Segundos que se ve el dibujo de herida.
@export var congelado_golpe := 0.06  # Segundos que se congela el juego al recibir el golpe (impact frame).

@onready var forma = $CollisionShape2D
@onready var sprite = $AnimatedSprite2D

var tiempo := 0.0
var agachada := false
var alto_normal := 0.0
var y_normal := 0.0
var en_el_aire := false
var tiempo_aterrizar := 0.0
var tiempo_empujar := 0.0
var lado_empujar := 0.0
var empujando := false
var caja_agarrada = null  # Se utiliza =, si ponemos : intenta adiviar el tipo dando error compilación. 
var distancia_caja := 0.0   # A qué distancia estaba la caja al engancharse.
var celebrando := false
var sombra_x := 0.0
var sitio_seguro := Vector2.ZERO
var sono_caida := false   # Una sola vez por caída.
var invencible := 0.0
var en_baba := false   # La pone la baba a true al entrar y a false al salir.
var coyote := 0.0      # Tiempo que le queda para poder saltar sin suelo.
var buffer := 0.0      # Tiempo que le queda al salto pulsado antes de tiempo.
var tiempo_herida := 0.0   # Tiempo que le queda al dibujo de herida.
var ayuda := ""   # Ayuda que toca enseñar encima de la cabeza ("" = ninguna). La pone script zona_ayuda.

func _ready() -> void:
	
	##LOGICA ROPA##
	# Si el nivel va con otra ropa, se cambian los dibujos
	if ropa != null:
		sprite.sprite_frames = ropa
	alto_normal = forma.shape.size.y
	y_normal = forma.position.y
	# La x que tiene la sombra en el editor (mirando a la derecha) para las coletas. :D
	sombra_x = $Sombra.position.x
	# Al empezar, el sitio seguro es donde aparece.
	sitio_seguro = position
	sprite.play("quieta")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	##LOGICA COYOTE TIME Y BUFFER##
	# Coyote: Al salir de un borde todavía puede saltar un momento, aunque ya no pise suelo.
	# Buffer: Si pulsa saltar un poco antes de aterrizar, salta en cuanto toca el suelo.
	if is_on_floor():
		coyote = tiempo_coyote
	else:
		coyote -= delta
	buffer -= delta

	var direccion := 0.0
	if activa and not celebrando:
		if Input.is_action_just_pressed("saltar"):
			buffer = tiempo_buffer
		if buffer > 0 and coyote > 0 and not agachada:
			velocity.y = salto
			$SonidoSalto.play()
			$Polvo.restart()   # Polvo al despegar.
			buffer = 0     # Gastados, para que no salte dos veces.
			coyote = 0
		direccion = Input.get_axis("izquierda", "derecha")
	if direccion:
		velocity.x = direccion * velocidad
	else:
		velocity.x = move_toward(velocity.x, 0, velocidad)

	var velocidad_caida := velocity.y
	move_and_slide()

	##LOGICA SITIO SEGURO##
	# Cada vez que pisa suelo, se apunta. Si se cae vuelve al sitio guardado.
	# Encima de una plataforma que se mueve no se considera sitio seguro (cuando se caiga, la plataforma ya no estará ahí). (!!!)
	if is_on_floor():
		var en_plataforma := false
		for i in get_slide_collision_count():
			if get_slide_collision(i).get_collider() is AnimatableBody2D:
				en_plataforma = true
		if not en_plataforma:
			sitio_seguro = position

	##LOGICA ATERRIZAR## (!!!)
	# Al tocar el suelo despues de una caida se agacha un momento
	if is_on_floor() and en_el_aire and velocidad_caida > 130:
		tiempo_aterrizar = 0.15
		reset_physics_interpolation()   # Coloca el dibujo donde está de verdad, para que el polvo salga en el suelo.
		$Polvo.restart()   # Polvo al caer.
		$SonidoAterrizaje.play()   # Toque suave al caer al suelo.
	en_el_aire = not is_on_floor()
	tiempo_aterrizar -= delta
	tiempo_herida -= delta

	##LOGICA AGARRAR CAJA##
	# Laia pulsa la E pegada a una caja y se engancha a ella.
	# Enganchada, la caja va a donde vaya Laia (empujando o tirando).
	# Se suelta pulsando otra vez la E o saltando.
	# Mientras la lleva, la caja y Enara no chocan, para que no la arrastre ni se quede bloqueada en ella.
	# Y se dibuja delante de Enara pero detrás de Laia, para que al cruzarse no se vea por detrás.
	if puede_empujar and activa and Input.is_action_just_pressed("Agarrar"):
		if caja_agarrada != null:
			soltar_caja()
		else:
			for lado in [-1, 1]:
				var toca := KinematicCollision2D.new()
				if test_move(global_transform, Vector2(lado * 10, 0), toca) and toca.get_collider() is RigidBody2D:
					caja_agarrada = toca.get_collider()
					distancia_caja = caja_agarrada.global_position.x - global_position.x
			if caja_agarrada != null:
				get_parent().enara.add_collision_exception_with(caja_agarrada)   # Ya no choca con Enara.
				caja_agarrada.z_index = 1   # Delante de Enara (que tiene 0).
	var arrastrando := false
	if caja_agarrada != null:
		# Se suelta al saltar, al cambiar de hermana o si la caja se ha caído lejos. -> Arregla dinámica dejar caer cajas que me arrastraba o manejaba con telequinesis.
		# Se suelta al saltar, al cambiar de hermana, si la caja se aleja o si se cae.
		if not activa or Input.is_action_just_pressed("saltar") or absf(caja_agarrada.global_position.x - global_position.x) > 40 or caja_agarrada.linear_velocity.y > 50:
			soltar_caja()
		else:
			# Medimos el movimiento antes de darle velocidad para que una caja bloqueada no suene.
			arrastrando = direccion != 0 and is_on_floor() and absf(caja_agarrada.linear_velocity.x) > 5.0
			# Va a la velocidad de Laia y si se ha separado un poco se corrige. -> Mejora, pero sigue ocurriendo.
			var hueco: float = global_position.x + distancia_caja - caja_agarrada.global_position.x
			caja_agarrada.linear_velocity.x = direccion * velocidad + hueco * 10
	empujando = caja_agarrada != null
	if puede_empujar and $SonidoArrastre.playing != arrastrando:
		$SonidoArrastre.playing = arrastrando

	##LOGICA AGACHARSE EN BOLA##
	if puede_agacharse:
		if activa and Input.is_action_pressed("agachar") and is_on_floor():
			agachada = true
		elif agachada and not test_move(global_transform, Vector2(0, -(alto_normal - alto_bola))):
			agachada = false

		if agachada:
			forma.shape.size.y = alto_bola
			forma.position.y = y_normal + (alto_normal - alto_bola) / 2
		else:
			forma.shape.size.y = alto_normal
			forma.position.y = y_normal

	##LOGICA ANIMACION##
	if direccion != 0 and caja_agarrada == null:
		sprite.flip_h = direccion < 0
		# Al mirar a la izquierda, la sombra pasa al otro lado
		if sprite.flip_h:
			$Sombra.position.x = -sombra_x
		else:
			$Sombra.position.x = sombra_x
	var nueva := "quieta"
	if celebrando:
		nueva = "celebrar"
	elif tiempo_herida > 0:
		nueva = "herida"   # El golpe se ve por encima de todo lo demás.
	elif agachada:
		nueva = "bola"
	elif not is_on_floor():
		if velocity.y < -90:
			nueva = "saltar"
		elif velocity.y < 70:
			nueva = "arriba"
		else:
			nueva = "caer"
	elif tiempo_aterrizar > 0:
		nueva = "aterrizar"
	elif empujando:
		nueva = "empujar"
	elif velocity.x != 0:
		nueva = "andar"
	# Solo se cambia cuando es otra. Si se llama a play() en cada fotograma, saltar y caer vuelven a su primer dibujo y parpadean.
	if sprite.animation != nueva:
		sprite.play(nueva)
	# Enganchada a la caja pero parada -> se queda quieta en la postura de empujar.
	if sprite.animation == "empujar":
		if direccion == 0:
			sprite.frame = 0
			sprite.pause()
		else:
			sprite.play("empujar")
	# La bola solo gira si Enara se mueve. Si no agachada y parada verticalmente.
	if agachada:
		if velocity.x == 0:
			sprite.frame = 0
			sprite.pause()
		else:
			sprite.play("bola")
	var rodando := agachada and velocity.x != 0
	if puede_agacharse and $SonidoBola.playing != rodando:
		$SonidoBola.playing = rodando   # Sonido de Enara al rodar.

	##LOGICA POLVO PASOS##
	# Solo suelta polvillo mientras corre por el suelo.
	$PolvoPasos.emitting = is_on_floor() and velocity.x != 0 and not agachada

	##LOGICA SOMBRA##
	# La sombra solo se ve cuando estan en el suelo.
	$Sombra.visible = is_on_floor()

	##LOGICA PARPADEO##
	# Tras un golpe parpadea un rato. Mientras no le hacen daño.
	invencible -= delta
	if invencible > 0:
		sprite.visible = int(invencible * 10) % 2 == 0
	else:
		sprite.visible = true
	
	##LOGICA CAMARA##
	if activa:
		$Camera2D.make_current()
	# Arriba la camara se queda fija en la parte de arriba, abajo en el subsuelo. -> Para nivel 3.1.
	if altura_subsuelo > 0:
		if position.y > altura_subsuelo:
			$Camera2D.limit_top = 240      # 600 - 360 de pantalla.
			$Camera2D.limit_bottom = 600
		else:
			$Camera2D.limit_top = 0
			$Camera2D.limit_bottom = 360

	##LOGICA INDICADOR HERMANA EN USO## (!!!)
	if activa:
		modulate = Color(1, 1, 1)
	else:
		modulate = Color(0.6, 0.6, 0.6)
	# La que se maneja se dibuja delante de la otra.
	#z_index = 1 if activa else 0
	# NOTA: Al arreglar que la hermana que se maneja pase siempre por delante, esta linea
	# ponia el z_index en cada fotograma y borraba el -1 que pone la baba (la hermana ya no
	# se veia dentro de la baba).
	# ****!!!! -> Está mecanica ha generado bugs en otras cosas y animaciones que funcionaban bien por capas.
	if en_baba:
		z_index = -1   # Dentro de la baba va por detras, para que se vea metida.
	elif caja_agarrada != null:
		z_index = 2    # Con la caja agarrada, Laia delante de la caja (que tiene 1).
	elif activa:
		z_index = 1    # La que se maneja, delante.
	else:
		z_index = 0
	tiempo += delta
	queue_redraw()

	##LOGICA AYUDAS##
	# Enseña encima de la cabeza la ayuda de la zona en la que está.
	# Solo en la hermana que manejas-
	# Se puede ocultar con interfaz oculta.
	$Ayuda.visible = ayuda != "" and activa and not celebrando and not Ajustes.modo_grabacion
	if $Ayuda.visible and $Ayuda.animation != ayuda:
		$Ayuda.play(ayuda)

##LOGICA HERIDA##
# Golpe de enemigo. Pierde un corazón y se queda donde está.
func herida() -> void:
	# La que no estás manejando no recibe daño (igual que en el boss, mejor aplicar en general después de pruebas con usuarios).
	if invencible > 0 or not activa or celebrando:
		return
	invencible = 1.0
	if get_parent().vidas == 1:
		sprite.play("herida")
		$SonidoHerida.process_mode = Node.PROCESS_MODE_ALWAYS   # Suena aunque la estrella pare el nivel.
	$SonidoHerida.play()   # Sonido de daño de cada hermana.
	velocity.y = -150   # Saltito del susto.
	tiempo_herida = duracion_golpe   # Se ve el dibujo de herida.
	congelar()                       # Impact frame.
	get_parent().quitar_vida()

##LOGICA SOLTAR CAJA##
# Al soltarla, la caja vuelve a chocar con Enara como siempre.
func soltar_caja() -> void:
	get_parent().enara.remove_collision_exception_with(caja_agarrada)
	caja_agarrada.z_index = 0   # Vuelve a su sitio de siempre.
	caja_agarrada = null

##LOGICA IMPACT FRAME##
# Golpe -> el juego casi se para un instante para que se note.
# time_scale 0.05 -> todo va al 5 % de velocidad.
# Último true -> el temporizador va en tiempo real (si no, con el juego lento no acabaría).
func congelar() -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(congelado_golpe, true, false, true).timeout
	Engine.time_scale = 1.0

##LOGICA SONIDO CAIDA##
# El sonido va fuera del nivel -> al reiniciar no se borra y no se corta.
func sonar_caida() -> void:
	if sono_caida:
		return
	sono_caida = true
	var sonido := SONIDO_CAIDA.instantiate()
	sonido.process_mode = Node.PROCESS_MODE_ALWAYS   # Termina la caída aunque se cierre la estrella.
	get_tree().root.add_child(sonido)
	sonido.play()
	sonido.finished.connect(sonido.queue_free)   # Se borra al terminar.

##LOGICA CAIDA AL VACIO##
## Se ha caído. Vuelve al último suelo que pisó y pierde un corazón.
#func caida() -> void:
	#position = sitio_seguro
	#velocity = Vector2.ZERO
	#invencible = 1.0
	#get_parent().quitar_vida()

func caida() -> void:
	get_parent().quitar_vida()
	if get_parent().vidas == 0:
		return   # La estrella se cierra sobre el agujero.
	sono_caida = false
	position = sitio_seguro
	# Un poco hacia atrás, lejos del agujero y hacia donde no mira, para solucionar error de aparecer encima del agujero sobre un pixel de suelo.
	if sprite.flip_h:
		position.x += 20
	else:
		position.x -= 20
	velocity = Vector2.ZERO
	invencible = 1.0

func _draw() -> void:
	if activa:
		var y := roundf(-30 + sin(tiempo * 5.0) * 2.0)
		var a := Vector2(-5, y - 6)
		var b := Vector2(5, y - 6)
		var c := Vector2(0, y)
		draw_colored_polygon(PackedVector2Array([a, b, c]), color_flecha)
		draw_polyline(PackedVector2Array([a, b, c, a]), Color("03103a"), 1.0)
