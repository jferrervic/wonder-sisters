extends Control

@export var musica: AudioStream

func _ready() -> void:
	Musica.poner(musica)
	$Botones/BotonReiniciar.pressed.connect(_on_reiniciar)
	$Botones/BotonSalir.pressed.connect(_on_salir)
	$Botones/BotonReiniciar.grab_focus()

##LOGICA BOTON REINICIAR##
func _on_reiniciar() -> void:
	get_tree().change_scene_to_file("res://escenas/viñetas/viñeta_1_1.tscn") # Modificado - viñetas

func _on_salir() -> void:
	Musica.quitar()
	await SonidosMenu.get_node("Confirmar").finished   # Deja sonar la confirmación antes de cerrar.
	get_tree().quit()
