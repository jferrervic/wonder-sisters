extends "res://scripts/enemigo_centinela.gd"

# Enemigos especiales para el desenlace del juego, son más resistentes.
# La velocidad y el recorrido se cambian en el inspector, igual que en la normal.
# En el 5.2 llevan una flecha encima (solo allí), que se quita al explotar.

var ojo_morado := false
var dolorida := false

##LOGICA ANDAR##
func _physics_process(delta: float) -> void:
	# Al recibir el primer pisotón se queda aplastada un momento.
	if dolorida:
		return
	super._physics_process(delta)

##LOGICA TOCAR HERMANA##
func _on_body_entered(body: Node2D) -> void:
	# Solo cuenta la hermana que se está manejando.
	if dolorida or not body is CharacterBody2D or not body.activa:
		return
	# Como la pelusa normal, si le cae encima rebota y si la toca de lado se hace daño.
	super._on_body_entered(body)

##LOGICA MORIR##
# El centinela llama a morir cada vez que lo pisan.
func morir() -> void:
	if muerto or dolorida:
		return
	# Si ya tenía el ojo morado, explota como las otras pelusas.
	if ojo_morado:
		$sombra.visible = false
		if has_node("Flecha"):   # Solo las del 5.2 tienen flecha.
			$Flecha.hide()
		$CollisionShape2D.set_deferred("disabled", true)
		super.morir()
		return

	# Primer toque. Cuando se le pasa el susto sigue andando con el ojo morado.
	dolorida = true
	$AnimatedSprite2D.play("dolor")
	await $AnimatedSprite2D.animation_finished
	ojo_morado = true
	dolorida = false
	$AnimatedSprite2D.play("andar_herida")
	
