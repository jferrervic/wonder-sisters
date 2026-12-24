extends Area2D

# Mini dragón del 4.2. Sale del bloque, pasea de lado a lado y se derrota de 2 pisotones.
# Noqueado, si una niña lo toca se completa el nivel como en la meta y saltan las viñetas.

@export var recorrido := 120.0
@export var velocidad := 45.0
@export var toques_necesarios := 2
@export var tamano_derrotado := Vector2(60, 30)  # Colisión cuando está tumbado.

var inicio_x := 0.0
var direccion := 1
var toques := 0
var ocupado := false
var vencido := false
var listo_para_final := false

func _ready() -> void:
	inicio_x = position.x
	body_entered.connect(al_tocar)
	$AnimatedSprite2D.play("andar")

##LOGICA PASEO##
# Anda de lado a lado y se da la vuelta al llegar al final del recorrido.
func _physics_process(delta: float) -> void:
	if ocupado or vencido:
		return
	position.x += direccion * velocidad * delta
	if abs(position.x - inicio_x) >= recorrido:
		direccion *= -1
		$AnimatedSprite2D.flip_h = direccion < 0

##LOGICA TOQUE##
# Solo cuenta la hermana activa.
# Misma mecanica que resto de enemigos.
func al_tocar(cuerpo: Node2D) -> void:
	if not cuerpo is CharacterBody2D or not cuerpo.activa:
		return
	if vencido:
		if listo_para_final:
			_final()
		return
	# Margen generoso (antes -50): Basta con que esté cayendo y por encima de la mitad baja del dragón.
	if cuerpo.velocity.y > 0 and cuerpo.global_position.y < global_position.y - 20:
		cuerpo.velocity.y = -250
		cuerpo.congelar()   # Impact frame al pisarlo.
		_recibir_toque()
	elif not ocupado:
		cuerpo.herida()

##LOGICA DAÑO##
# Cada pisotón le duele y le hace ir más rápido. Con el último se derrota.
func _recibir_toque() -> void:
	toques += 1
	if toques >= toques_necesarios:
		_derrota()
		return
	ocupado = true
	$AnimatedSprite2D.play("dolor")
	$SonidoHerida.play()   # Quejido del primer pisotón.
	await $AnimatedSprite2D.animation_finished
	velocidad *= 1.4
	ocupado = false
	$AnimatedSprite2D.play("andar")

##LOGICA DERROTA##
# Se queda noqueado con las estrellas y la colisión pasa a ser baja, como el dibujo tumbado.
# Nada más noquearlo sale la flecha encima para que se vea que hay que ir a por él.
func _derrota() -> void:
	vencido = true
	$SonidoGolpe.play()
	$AnimatedSprite2D.play("derrotado")
	$Flecha.mostrar()   # Sale nada más noquearlo. Antes tardaba por retraso de animaciones.
	var forma := RectangleShape2D.new()
	forma.size = tamano_derrotado
	$CollisionShape2D.set_deferred("shape", forma)
	$CollisionShape2D.set_deferred("position", Vector2(0, -tamano_derrotado.y / 2))
	await get_tree().create_timer(1.0, false).timeout   # false = se para con la pausa.
	listo_para_final = true

##LOGICA FINAL##
# Igual que al llegar a la meta: Victoria, cartel de nivel completado y después las viñetas.
func _final() -> void:
	listo_para_final = false   # Para que no se complete dos veces.
	get_tree().current_scene.completar()
