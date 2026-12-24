extends Control

# Menú de opciones de dificultad e interfaz.

func _ready() -> void:
	$VBoxContainer/BotonDificultad.pressed.connect(_on_dificultad)
	$VBoxContainer/BotonInterfaz.pressed.connect(_on_interfaz)
	$VBoxContainer/BotonVolver.pressed.connect(_on_volver)
	_poner_texto()
	$VBoxContainer/BotonDificultad.grab_focus()

##LOGICA DIFICULTAD##
# Cada vez que se pulsa cambia entre normal (3 corazones) y fácil (5 corazones).
func _on_dificultad() -> void:
	if Ajustes.vidas_maximas == 3:
		Ajustes.vidas_maximas = 5
	else:
		Ajustes.vidas_maximas = 3
	_poner_texto()

##LOGICA INTERFAZ##
# Muestra u oculta el HUD y las indicaciones de ayuda.
func _on_interfaz() -> void:
	Ajustes.modo_grabacion = not Ajustes.modo_grabacion
	_poner_texto()

# Los botones muestran los ajustes elegidos.
func _poner_texto() -> void:
	if Ajustes.vidas_maximas == 5:
		$VBoxContainer/BotonDificultad.text = "DIFICULTAD: FÁCIL"
	else:
		$VBoxContainer/BotonDificultad.text = "DIFICULTAD: NORMAL"
	if Ajustes.modo_grabacion:
		$VBoxContainer/BotonInterfaz.text = "INTERFAZ: OCULTA"
	else:
		$VBoxContainer/BotonInterfaz.text = "INTERFAZ: VISIBLE"

##LOGICA VOLVER##
func _on_volver() -> void:
	get_tree().change_scene_to_file("res://escenas/titulo.tscn")
