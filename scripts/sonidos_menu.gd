extends Node

func _ready() -> void:
	get_tree().scene_changed.connect(conectar_botones)
	conectar_botones.call_deferred()   # Al arrancar, el primer menú no emite scene_changed. Así suena desde el segundo 0.

func conectar_botones() -> void:
	if not get_tree().current_scene:
		return
	for boton in get_tree().current_scene.find_children("*", "Button"):
		boton.mouse_entered.connect(boton.grab_focus)
		boton.focus_entered.connect($Seleccion.play)   # Sonido al cambiar de opción.
		if boton.name != "BotonContinuar":   # Continuar tiene su propio sonido.
			boton.pressed.connect($Confirmar.play)        # Sonido al confirmar.
