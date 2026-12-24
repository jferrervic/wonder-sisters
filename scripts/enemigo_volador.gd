extends Area2D

@export var recorrido := 120.0   # Distancia que vuela hacia la derecha.
@export var velocidad := 40.0
@export var onda := 6.0          # Lo que sube y baja. 0 = vuela recto.
@export var se_puede_pisar := true   # El nubarron no, que da calambre (:.

var inicio := Vector2.ZERO
var lado := 1
var tiempo := 0.0
var muerto := false

func _ready() -> void:
	# Se guarda donde empieza. La onda va alrededor de esta altura.
	inicio = position
	$AnimatedSprite2D.play("volar")

func _physics_process(delta: float) -> void:
	if muerto:
		return
	##LOGICA VOLAR##
	# Igual que el centinela. Va y viene.
	position.x += lado * velocidad * delta
	if position.x > inicio.x + recorrido:
		lado = -1
	if position.x < inicio.x:
		lado = 1
	$AnimatedSprite2D.flip_h = lado == -1

	##LOGICA ONDA##
	# El seno va de -1 a 1 y vuelve. Así sube y baja suave.
	tiempo += delta
	position.y = inicio.y + sin(tiempo * 3.0) * onda

##LOGICA TOCAR HERMANA##
func _on_body_entered(body: Node2D) -> void:
	# Solo cuentan las hermanas. Ni suelo ni cajas.
	if muerto or not body is CharacterBody2D:
		return
	# Si se puede pisar y le cae encima lo mata, menos nubarron.
	# Basta con que esté cayendo y por encima de él (igual que el centinela).
	if se_puede_pisar and body.velocity.y > 0 and body.global_position.y < global_position.y:
		body.velocity.y = -200
		body.congelar()   # Impact frame al pisarlo.
		morir()
	# Si no, daño ->
	else:
		body.herida()

##LOGICA MORIR##
# Animación de morir y se reestablece.
func morir() -> void:
	if muerto:   # Otra bola de fuego puede alcanzarlo durante la animación.
		return
	$SonidoGolpe.play()
	muerto = true
	$AnimatedSprite2D.play("morir")
	await $AnimatedSprite2D.animation_finished
	if $SonidoGolpe.playing:   # Deja acabar la explosión de la avioneta.
		hide()
		$CollisionShape2D.disabled = true
		await $SonidoGolpe.finished
	queue_free()
