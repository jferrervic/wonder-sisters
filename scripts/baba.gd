extends Area2D

# Baba de la boca. Un líquido que no se puede tocar.
# Si entra una hermana, le quita un corazón por segundo hasta que sale.
# Si cae una caja, se queda flotando y sirve de escalon.
# Su posicion es la esquina de arriba a la izquierda (la superficie).
# Va por detrás del suelo, así los bordes de la piscina tapan lo que sobra.

@export var ancho := 192.0
@export var hondo := 48.0
@export var color := Color8(150, 214, 96, 200)

var tiempo := 0.0

func _ready() -> void:
	##LOGICA TAMAÑO##
	# La zona que hace daño empieza 8 px por debajo de la superficie (si no, al pisar el borde ya hace daño).
	var forma := RectangleShape2D.new()
	forma.size = Vector2(ancho, hondo)
	$CollisionShape2D.shape = forma
	$CollisionShape2D.position = Vector2(ancho / 2, 8 + hondo / 2)
	body_entered.connect(al_entrar)
	body_exited.connect(al_salir)

##LOGICA ENTRAR EN LA BABA##
# Hermana -> Se dibuja por detrás de la baba para que se vea dentro.
# Caja -> Se queda quieta flotando.
func al_entrar(cuerpo: Node2D) -> void:
	var nivel = get_parent()
	if cuerpo == nivel.laia or cuerpo == nivel.enara:
		#cuerpo.z_index = -1
		# NOTA: El z_index ya no se cambia aqui porque hermana.gd lo pone en cada fotograma
		# (para que la que se maneja pase por delante) y lo pisaba. Ahora solo se avisa a la hermana.
		cuerpo.en_baba = true
		$SonidoBaba.play()   # Burbujas al entrar en la baba.
	elif cuerpo is RigidBody2D:
		cuerpo.set_deferred("freeze", true)
		# Se coloca asomando por encima de la superficie, como flotando.
		cuerpo.set_deferred("global_position", Vector2(cuerpo.global_position.x, global_position.y - 6))
		# Solo el dibujo sube y baja un poquito, como si flotara (la caja de verdad se queda quieta).
		var flotar := create_tween().set_loops()
		flotar.tween_property(cuerpo.get_node("Sprite2D"), "position:y", 3.0, 0.7)
		flotar.tween_property(cuerpo.get_node("Sprite2D"), "position:y", 0.0, 0.7)

##LOGICA SALIR DE LA BABA##
# Al salir, la hermana vuelve a dibujarse normal (y se le ven bien los pies en el suelo).
func al_salir(cuerpo: Node2D) -> void:
	var nivel = get_parent()
	if cuerpo == nivel.laia or cuerpo == nivel.enara:
		#cuerpo.z_index = 0
		cuerpo.en_baba = false   # Se avisa de que ya ha salido (hermana.gd vuelve a ponerla delante o detras).

##LOGICA HACER DAÑO##
# Mientras una hermana esté dentro, le hace daño. herida() ya no hace nada si es invencible,
# así que quita un corazón por segundo y da tiempo a salir.
func _physics_process(_delta: float) -> void:
	var nivel = get_parent()
	for cuerpo in get_overlapping_bodies():
		if cuerpo == nivel.laia or cuerpo == nivel.enara:
			cuerpo.herida()

func _process(delta: float) -> void:
	tiempo += delta
	queue_redraw()

##LOGICA DIBUJO##
# La superficie ondula (a saltos de 3 px) y salen burbujas.
func _draw() -> void:
	var arriba := PackedVector2Array()
	for x in range(0, int(ancho) + 1, 6):
		var y := roundf(sin(tiempo * 3.0 + x * 0.07) * 1.5) * 3
		arriba.append(Vector2(x, y))
	var todo := arriba.duplicate()
	todo.append(Vector2(ancho, hondo + 60))
	todo.append(Vector2(0, hondo + 60))
	draw_colored_polygon(todo, color)
	draw_polyline(arriba, Color8(214, 250, 170), 3.0)
	# Burbujas que suben.
	for i in 4:
		var x := fmod(37.0 + i * 61.0, ancho - 12) + 6
		var subida := fmod(tiempo * 20.0 + i * 13.0, 40.0)
		draw_circle(Vector2(x, 40 - subida), 3.0, Color8(214, 250, 170, 200))
