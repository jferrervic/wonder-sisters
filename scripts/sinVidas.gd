extends AudioStreamPlayer   # El nodo principal es el sonido de derrota.

# Estrella que tapa y destapa la pantalla (al entrar, en la meta y al perder las vidas).
# Perder las vidas -> suena la derrota, se cierra, se reinicia el nivel y se abre.

var solo_abrir := false    # Al entrar en un nivel.
var solo_cerrar := false   # Al llegar a la meta.

@onready var estrella = $Cortinilla/Estrella

func _ready() -> void:
	##LOGICA SOLO CERRAR##
	if solo_cerrar:
		estrella.play("cerrar", 1.4)   # 1.4 = más rápida, para acabar con la música de victoria.
		return

	##LOGICA CERRAR Y REINICIAR##
	get_tree().paused = true   # Se para el nivel, pero la estrella y el sonido siguen.
	if not solo_abrir:
		await $Espera.timeout   # Primero se oye el golpe.
		play()
		estrella.play("cerrar")
		await estrella.animation_finished

		# Con la pantalla en negro se reinicia el mismo nivel.
		get_tree().reload_current_scene()
		await get_tree().scene_changed

	##LOGICA ABRIR##
	estrella.speed_scale = 2.0
	estrella.play_backwards("cerrar")   # Los mismos dibujos al revés.
	await estrella.animation_finished
	get_tree().paused = false
	queue_free()

##LOGICA BLOQUEAR PAUSA##
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()   # Durante la transición no se puede pausar.
