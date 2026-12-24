extends CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	$VBoxContainer/BotonContinuar.pressed.connect(_on_continuar)
	$VBoxContainer/BotonControles.pressed.connect(_on_controles)
	$Controles/BotonAtras.pressed.connect(_on_atras)
	$VBoxContainer/BotonReiniciar.pressed.connect(_on_reiniciar)
	$VBoxContainer/BotonSalir.pressed.connect(_on_salir)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa"):
		if get_tree().paused:
			_on_continuar()
		else:
			_pausar()

func _pausar() -> void:
	get_tree().paused = true
	visible = true
	$VBoxContainer/BotonContinuar.grab_focus()
	SonidosMenu.get_node("Seleccion").stop()   # El foco inicial no es un cambio de opción.
	$SonidoReanudar.stop()
	$SonidoPausa.play()   # Abrir la pausa.

func _on_continuar() -> void:
	$SonidoPausa.stop()
	$SonidoReanudar.play()   # Al continuar con el botón o con Esc.
	get_tree().paused = false
	visible = false

##LOGICA CONTROLES##
# Mostramos la pizarra sin cambiar de escena para conservar la partida.
func _on_controles() -> void:
	$VBoxContainer.hide()
	$Controles.show()
	$Controles/BotonAtras.grab_focus()

func _on_atras() -> void:
	$Controles.hide()
	$VBoxContainer.show()
	$VBoxContainer/BotonControles.grab_focus()

##LOGICA BOTON REINICIAR##
func _on_reiniciar() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_salir() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/titulo.tscn")
