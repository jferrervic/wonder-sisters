extends Area2D

# Rayo de la tormenta del 4.3. Primero avisa con una línea que parpadea,
# después cae el rayo.
# Solo hace daño al dragón mientras está la descarga.

@export var espera := 2.5      # Segundos tranquilos entre rayo y rayo.
@export var desfase := 0.0     # Retraso del primero, para que no caigan todos a la vez y hacer secuencias.
@export var aviso := 0.9       # Tiempo que parpadea el aviso antes de caer.
@export var duracion := 0.35   # Lo que dura la descarga.

var tiempo := 0.0
var estado := ""   # tranquilo, aviso o descarga.

@onready var dibujo = $Dibujo

func _ready() -> void:
	tiempo = -desfase
	dibujo.visible = false
	dibujo.animation_finished.connect(al_acabar_animacion)

func _physics_process(delta: float) -> void:
	tiempo += delta
	if tiempo < 0:
		return
	##LOGICA CICLO##
	# Tranquilo -> aviso -> descarga (BUCLE)
	var t := fmod(tiempo, espera + aviso + duracion)
	var nuevo := "tranquilo"
	if t >= espera + aviso:
		nuevo = "descarga"
	elif t >= espera:
		nuevo = "aviso"
	if nuevo != estado:
		cambiar_estado(nuevo)
	##LOGICA DAÑO##
	# Solo hace daño durante la descarga. herida() ya ignora los golpes seguidos.
	if estado == "descarga":
		for cuerpo in get_overlapping_bodies():
			if cuerpo.has_method("herida"):
				cuerpo.herida()

##LOGICA ANIMACIONES##
# Al acabar la descarga el rayo no desaparece de golpe, se disipa.
func cambiar_estado(nuevo: String) -> void:
	if estado == "descarga" and nuevo == "tranquilo":
		dibujo.play("disipar")
	elif nuevo == "tranquilo":
		dibujo.visible = false
	else:
		dibujo.visible = true
		dibujo.play(nuevo)
		sonar(nuevo)
	estado = nuevo

##LOGICA SONIDO##
# Solo se oyen los rayos que se ven en pantalla (lo dice el nodo EnPantalla).
# Si caen varios en el mismo fotograma, suena solo uno. El nivel se apunta
# en qué fotograma sonó el último aviso y el último trueno.
func sonar(nuevo: String) -> void:
	if not $EnPantalla.is_on_screen():
		return
	var nivel = get_parent()
	var fotograma := Engine.get_physics_frames()
	if nuevo == "aviso" and nivel.fotograma_aviso != fotograma:
		nivel.fotograma_aviso = fotograma
		$SonidoAviso.play()
	elif nuevo == "descarga" and nivel.fotograma_trueno != fotograma:
		nivel.fotograma_trueno = fotograma
		$SonidoTrueno.play()

# Cuando termina de disiparse se esconde hasta el siguiente aviso.
func al_acabar_animacion() -> void:
	if dibujo.animation == "disipar":
		dibujo.visible = false
