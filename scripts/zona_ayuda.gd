extends Area2D

# Zona invisible para las ayudas del tutorial.
# Mientras una hermana está dentro se le enseña encima de la cabeza la animación de ayudas.tres que toque.
# Cada hermana tiene la suya porque no hacen lo mismo (Laia agarra cajas, Enara rueda por los túneles).

@export var ayuda_laia := ""    # Nombre de la animación para Laia ("" = no se le enseña nada).
@export var ayuda_enara := ""   # Nombre de la animación para Enara.

func _ready() -> void:
	body_entered.connect(al_entrar)
	body_exited.connect(al_salir)

##LOGICA ENTRAR##
# Las zonas pueden ir dentro de un nodo "Ayudas", por eso el nivel se busca con current_scene.
func al_entrar(cuerpo: Node2D) -> void:
	var nivel = get_tree().current_scene
	if cuerpo == nivel.laia:
		cuerpo.ayuda = ayuda_laia
	elif cuerpo == nivel.enara:
		cuerpo.ayuda = ayuda_enara

##LOGICA SALIR##
# Solo se quita si sigue siendo la de esta zona (por si ya ha entrado en la siguiente).
func al_salir(cuerpo: Node2D) -> void:
	var nivel = get_tree().current_scene
	if cuerpo == nivel.laia and cuerpo.ayuda == ayuda_laia:
		cuerpo.ayuda = ""
	elif cuerpo == nivel.enara and cuerpo.ayuda == ayuda_enara:
		cuerpo.ayuda = ""
