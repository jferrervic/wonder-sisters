extends Control

@export var musica: AudioStream

func _ready() -> void:
	Musica.poner(musica)
	$EsperaDemo.timeout.connect(iniciar_demo)
	$Demo.finished.connect(terminar_demo)
	$VBoxContainer/BotonJugar.pressed.connect(_on_jugar)
	$VBoxContainer/BotonOpciones.pressed.connect(_on_opciones)
	$VBoxContainer/BotonSalir.pressed.connect(_on_salir)
	$VBoxContainer/BotonJugar.grab_focus()

func _on_jugar() -> void:
	get_tree().change_scene_to_file("res://escenas/viñetas/viñeta_1_1.tscn") # Modificación para introducir viñetas.

##LOGICA OPCIONES##
func _on_opciones() -> void:
	get_tree().change_scene_to_file("res://escenas/opciones.tscn")

func _on_salir() -> void:
	$EsperaDemo.stop()
	Musica.quitar()
	await SonidosMenu.get_node("Confirmar").finished   # Deja sonar la confirmación antes de cerrar.
	get_tree().quit()

##LOGICA DEMO##
# Cuenta igual una tecla, un botón del ratón o un botón del mando,
# porque el menú se puede usar con los tres.
func _input(evento: InputEvent) -> void:
	var boton_pulsado: bool = (evento is InputEventKey or evento is InputEventMouseButton or evento is InputEventJoypadButton) and evento.pressed
	if $Demo.visible:
		get_viewport().set_input_as_handled()   # Evita activar el menú durante la demo.
		if boton_pulsado:
			terminar_demo()
	elif boton_pulsado or evento is InputEventMouseMotion:
		$EsperaDemo.start()   # Si el jugador está usando el menú, se vuelve a contar desde cero.

func iniciar_demo() -> void:
	Musica.stream_paused = true
	$Demo.show()
	$Demo.play()

func terminar_demo() -> void:
	$Demo.stop()
	$Demo.hide()
	Musica.stream_paused = false
	$EsperaDemo.start()
