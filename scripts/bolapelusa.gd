extends Area2D

# Pelusa que suelta el padre al gritar. Hace daño cayendo y parada en el suelo.
# Parada -> se puede aplastar saltando encima (como el centinela).
# Solo se para en el grupo "Suelo". Las plataformas las atraviesa.

@export var velocidad_caida := 120.0
@export var segundos_en_suelo := 3.0   # Lo que se queda parada antes de irse.

var deshecha := false   # Ya se está yendo o muriendo.
var en_suelo := false

func _ready() -> void:
	body_entered.connect(al_tocar)

func _physics_process(delta: float) -> void:
	if deshecha or en_suelo:
		return
	##LOGICA CAER##
	# Baja girando hasta tocar el suelo.
	position.y += velocidad_caida * delta
	rotation += delta * 5.0
	if position.y > 400:   # Se ha salido por abajo del nivel.
		queue_free()

##LOGICA QUEDARSE EN EL SUELO##
# Se queda derecha un rato. El último segundo parpadea para avisar de que se va.
func _quedarse_en_suelo() -> void:
	en_suelo = true
	rotation = 0.0
	await get_tree().create_timer(segundos_en_suelo - 1.0, false).timeout   # false = se para con la pausa.
	if deshecha:
		return
	var parpadeo := create_tween().set_loops(4)   # 4 parpadeos de 0.25 s = 1 segundo.
	parpadeo.tween_property(self, "modulate:a", 0.3, 0.125)
	parpadeo.tween_property(self, "modulate:a", 1.0, 0.125)
	await parpadeo.finished
	if not deshecha:   # Por si la han aplastado mientras parpadeaba.
		deshacer()

##LOGICA TOCAR##
func al_tocar(cuerpo: Node2D) -> void:
	if deshecha:
		return
	# Suelo -> se para encima.
	if cuerpo.is_in_group("Suelo"):
		if not en_suelo:
			_quedarse_en_suelo()
		return
	# Solo la hermana activa. La otra no se puede apartar, así que la atraviesa.
	if not cuerpo is CharacterBody2D or not cuerpo.activa:
		return
	# Parada y la hermana le cae encima: la aplasta y rebota.
	if en_suelo and cuerpo.velocity.y > 0 and cuerpo.position.y < position.y:
		cuerpo.velocity.y = -200   # Rebote.
		morir()
	# Si no, le hace daño.
	else:
		cuerpo.herida()
		deshacer()

##LOGICA MORIR##
# Cambia al dibujo de las pelusas, hace la animación de morir y se borra.
func morir() -> void:
	$SonidoGolpe.play()
	deshecha = true
	$Sprite2D.visible = false
	$Morir.visible = true
	$Morir.play("morir")
	await $Morir.animation_finished
	queue_free()

##LOGICA DESHACER##
# Se desvanece poco a poco y se borra.
func deshacer() -> void:
	deshecha = true
	var irse := create_tween()
	irse.tween_property(self, "modulate:a", 0.0, 0.25)
	irse.tween_callback(queue_free)
