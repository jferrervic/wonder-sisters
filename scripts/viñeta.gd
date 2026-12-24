extends Control

@export var musica: AudioStream
@export var imagenes: Array[Texture2D]       # Array para todas las vieñtas que se veran en orden.
@export_file("*.tscn") var siguiente := ""   # El nivel que toca.

var actual := 0
var pasando := false   # Mientras hay un fundido no se puede pulsar.

func _ready() -> void:
	Musica.poner(musica)
	$Controles.visible = not Ajustes.modo_grabacion   # Las teclas siguen funcionando.
	$imagen.texture = imagenes[0]
	fundido(0.0)   # Empieza en negro y aparece la primera viñeta.

##LOGICA PASAR VIÑETA##
# Con Enter, Espacio o clic se funde a negro y sale la siguiente. Después de la última (o ESC) empieza el nivel.
# Es _input y no _unhandled_input porque si no los nodos de la escena se quedarían el clic.
func _input(event: InputEvent) -> void:
	if pasando:
		return
	if event.is_action_pressed("pasar_viñeta"):
		$SonidoPagina.play()   # Pasar la página durante el fundido.
		actual += 1
		await fundido(1.0)
		if actual < imagenes.size():
			$imagen.texture = imagenes[actual]
			fundido(0.0)
		else:
			get_tree().change_scene_to_file(siguiente)
	elif event.is_action_pressed("pausa"):
		await fundido(1.0)
		get_tree().change_scene_to_file(siguiente)

##LOGICA FUNDIDO##
func fundido(alfa: float) -> void:
	pasando = true
	var tween := create_tween()
	tween.tween_property($negro, "modulate:a", alfa, 0.5)
	await tween.finished
	await get_tree().process_frame   # Para evitar el parpadeo entre la viñeta y el nivel.
	pasando = false
