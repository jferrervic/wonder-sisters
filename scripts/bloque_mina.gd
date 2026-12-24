extends StaticBody2D

# Bloque de piedra con gemas del 4.2. Con cada pico pierde un trozo y tiembla la pantalla.
# Con el último pico explota y aparece el mini dragón en su sitio.

@export var picos_necesarios := 4
@export var escena_dragon: PackedScene  # El mini dragón. Si está vacío no sale nada.
@export var fuerza_temblor := 6.0

var picos := 0

func _ready() -> void:
	# Los picos avisan a todo el grupo, así no tienen que saber dónde está el bloque.
	add_to_group("bloque_mina")
	$AnimatedSprite2D.play("intacta")

##LOGICA PICAZO##
# Cada pico rompe un trozo. Con el último explota.
func picazo() -> void:
	picos += 1
	temblar()
	if picos < picos_necesarios:
		$AnimatedSprite2D.play("picazo_" + str(picos))
		var sonido = get_node("SonidoPicazo" + str(picos))
		await get_tree().create_timer(0.07, false).timeout   # Primero se oye la recogida del pico.
		sonido.play()
	else:
		explotar()

##LOGICA TEMBLOR##
# Mueve la cámara que se está usando de lado a lado y la deja en su sitio.
# Solo en horizontal, para que no se vea lo de arriba ni lo de abajo del nivel.
func temblar() -> void:
	var camara := get_viewport().get_camera_2d()
	if camara == null:
		return
	var tiembla := create_tween()
	for i in 8:
		var lado := -1 if i % 2 == 0 else 1
		tiembla.tween_property(camara, "offset:x", lado * fuerza_temblor, 0.04)
	tiembla.tween_property(camara, "offset:x", 0.0, 0.04)

##LOGICA EXPLOSION##
# Deja de chocar y hace la explosión.
# Al acabar sale el dragón en el mismo sitio y el bloque se borra.
func explotar() -> void:
	$CollisionShape2D.set_deferred("disabled", true)
	$AnimatedSprite2D.play("explosion")
	$SonidoRotura.play()
	if escena_dragon:
		get_tree().create_timer(0.31, false).timeout.connect($SonidoRugido.play)   # Al asomar entre el humo.
	await $AnimatedSprite2D.animation_finished
	if escena_dragon:
		var dragon := escena_dragon.instantiate()
		dragon.position = position
		get_parent().add_child(dragon)
		hide()   # El dragón ya puede moverse mientras termina el rugido.
		if $SonidoRugido.playing:
			await $SonidoRugido.finished
	queue_free()
