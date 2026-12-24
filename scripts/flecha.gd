extends Node2D

# Flecha que parpadea para señalar algo importante en un momento clave.
# Se puede dejar visible en un nivel o encenderla desde otro script con mostrar().
# Con la opción de interfaz oculta desaparece también.
# Creada después de pruebas con usuarios.

func _ready() -> void:
	if Ajustes.modo_grabacion:
		hide()

func mostrar() -> void:
	visible = not Ajustes.modo_grabacion
