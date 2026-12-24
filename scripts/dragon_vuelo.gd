extends CharacterBody2D

# Dragón del 4.3 con Laia y Enara montadas.
# La pantalla avanza sola y el dragón se mueve dentro de lo que se ve.
# Nubes de tormenta = pared. Si las tocas pierdes un corazón, pero puedes rodearlas. -> PROBLEMÁTICO

@export var velocidad := 160.0
@export var avance := 60.0   # Lo que avanza la pantalla por segundo.
@export var margen := 50.0   # Para no salirse por los bordes.
@export var camara: Camera2D
@export var escena_bola: PackedScene
@export var espera_disparo := 0.5   # Tiempo entre bolas.
@export var tiempo_recto := 0.4   # Animación recto para disparar y ya sigue su trayectoria de vuelo.
@export var nubes: TileMapLayer   # Capa de nubes de tormenta.
@export var tiempo_invencible := 2.0   # Lo que parpadea después de un golpe.

var activa := true   # Lo miran enemigos e items, igual que en las niñas.
var invencible := 0.0
var golpeado := false
var disparando := false
var recarga := 0.0
var recto := 0.0   # Tiempo que le queda yendo recto.

@onready var sprite := $AnimatedSprite2D

func _ready() -> void:
	##LOGICA AYUDA##
	# Tecla de disparar encima del dragón. Se quita al primer disparo.
	$AyudaDisparo.visible = not Ajustes.modo_grabacion

func _physics_process(delta: float) -> void:
	# La cámara avanza sola y el dragón con ella.
	camara.position.x += avance * delta
	recarga -= delta
	recto -= delta
	mover(delta)
	parpadeo(delta)
	if Input.is_action_just_pressed("disparar") and recarga <= 0 and not golpeado:
		disparar()
	animar()

##LOGICA MOVIMIENTO##
# 4 direcciones sin salirse de la pantalla. Después de disparar no sube ni baja durante un breve 
# intervalod e tiempo.
# Así puede subir o bajar para rodear una pared de nubes.
func mover(delta: float) -> void:
	var direccion := Input.get_vector("izquierda", "derecha", "ui_up", "ui_down")
	if recto > 0:
		direccion.y = 0
	var centro := camara.get_screen_center_position()
	var medio := get_viewport_rect().size / camara.zoom / 2

	# Horizontal: Avance de la pantalla + lo que mueve el jugador.
	var antes_x := position.x
	position.x += (avance + direccion.x * velocidad) * delta
	position.x = clamp(position.x, centro.x - medio.x + margen, centro.x + medio.x - margen)
	if hay_nube():
		position.x = antes_x
		herida()

	# Vertical.
	var antes_y := position.y
	position.y += direccion.y * velocidad * delta
	position.y = clamp(position.y, centro.y - medio.y + margen, centro.y + medio.y - margen)
	if hay_nube():
		position.y = antes_y
		herida()

##LOGICA NUBES##
# Pasa la posición del dragón a casillas de la capa de nubes y mira si hay nube.
func hay_nube() -> bool:
	var casilla = nubes.local_to_map(nubes.to_local(global_position))
	return nubes.get_cell_source_id(casilla) != -1

##LOGICA ANIMACIONES##
# Sube, baja, planea al frenar o vuela normal. Después de disparar, recto.
func animar() -> void:
	if golpeado or disparando:
		return
	if recto > 0:
		sprite.play("volar")
		return
	var vertical := Input.get_axis("ui_up", "ui_down")
	if vertical < 0:
		sprite.play("subir")
	elif vertical > 0:
		sprite.play("bajar")
	elif Input.get_axis("izquierda", "derecha") < 0:
		sprite.play("planear")
	else:
		sprite.play("volar")

##LOGICA DISPARO##
# Se pone recto y dispara. El primer disparo quita la ayuda.
func disparar() -> void:
	recarga = espera_disparo
	recto = tiempo_recto
	$AyudaDisparo.visible = false   # Ya ha disparado uan vez, se quita.
	var bola := escena_bola.instantiate()
	bola.position = $Boca.global_position
	get_parent().add_child(bola)
	disparando = true
	sprite.play("disparar_volar")
	$SonidoFuego.play()
	await sprite.animation_finished
	disparando = false

##LOGICA DAÑO##
# Igual que las niñas: Pierde un corazón y parpadea un rato sin recibir daño.
func herida() -> void:
	if invencible > 0:
		return
	invencible = tiempo_invencible
	golpeado = true
	sprite.play("golpe")
	if get_parent().vidas == 1:
		$SonidoHerida.process_mode = Node.PROCESS_MODE_ALWAYS   # Último corazón -> suena aunque la estrella pare el nivel.
	$SonidoHerida.play()
	get_parent().quitar_vida()
	await sprite.animation_finished
	golpeado = false

##LOGICA PARPADEO##
# Mientras es invencible, el dibujo se enciende y se apaga.
func parpadeo(delta: float) -> void:
	invencible -= delta
	if invencible > 0:
		sprite.visible = int(invencible * 10) % 2 == 0
	else:
		sprite.visible = true
