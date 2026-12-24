extends Node2D

# Nivel 4.3 volando en el dragón. Mismas vidas y HUD que los demás niveles.
# Se acaba al llegar a la casa, con el mismo final que la meta.

const ESCENA_SIN_VIDAS := preload("res://escenas/sinVidas.tscn")

@export var musica: AudioStream
@export_file("*.tscn") var siguiente := "res://escenas/creditos.tscn"
@export var distancia_final := 4000.0   # Donde está la casa.

var terminado := false
var vidas := 3
var fotograma_aviso := -1    # Último aviso de rayo (lo usan los rayos).
var fotograma_trueno := -1   # Último trueno.

func _ready() -> void:
	Musica.poner(musica)
	# Al entrar se abre la estrella. Si venimos de perder, ya la abre la de sinVidas.
	if not get_tree().root.has_node("sinVidas"):
		var cortinilla = ESCENA_SIN_VIDAS.instantiate()
		cortinilla.solo_abrir = true
		add_child(cortinilla)

	# Igual que en nivel, todos los corazones llenos (3 o 5 según opciones).
	vidas = Ajustes.vidas_maximas
	$HUD.poner_vidas(vidas)

##LOGICA FIN DEL NIVEL##
# La cámara llega a la casa -> nivel completado.
func _physics_process(_delta: float) -> void:
	if not terminado and $Camera2D.position.x >= distancia_final:
		completar()

##LOGICA NIVEL COMPLETADO##
# Igual que la meta en nivel: Victoria, cartel y estrella.
func completar() -> void:
	terminado = true
	$Pausa.process_mode = Node.PROCESS_MODE_DISABLED   # Ya no se puede pausar.
	$DragonVuelo.set_physics_process(false)   # Se paran el dragón y la pantalla.
	$DragonVuelo.sprite.visible = true   # Por si se para en un parpadeo.
	Musica.quitar()
	$SonidoVictoria.play()
	$Completado.visible = true
	# Se deja leer el cartel y se cierra la estrella.
	await get_tree().create_timer(0.7, false).timeout
	var cortinilla = ESCENA_SIN_VIDAS.instantiate()
	cortinilla.solo_cerrar = true
	add_child(cortinilla)
	create_tween().tween_property($Completado/Label, "modulate:a", 0.0, 0.2)
	await cortinilla.estrella.animation_finished
	get_tree().change_scene_to_file(siguiente)

##LOGICA VIDAS##
# Quita un corazón. Sin corazones, se reinicia el nivel.
func quitar_vida() -> void:
	if terminado:
		return
	vidas -= 1
	$HUD.poner_vidas(vidas)
	if vidas == 0:
		terminado = true
		# La estrella reinicia el nivel con la pantalla ya en negro.
		get_tree().root.add_child(ESCENA_SIN_VIDAS.instantiate())
