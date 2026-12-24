extends AudioStreamPlayer

# La música sigue al cambiar de escena y al abrirse la cortinilla.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	volume_db = -24.0   # Volumen de la música de todo el juego.

##LOGICA PONER CANCION##
func poner(cancion: AudioStream) -> void:
	if cancion == null:
		return
	if stream == cancion and playing:
		return   # Ya suena esta canción, así que sigue por donde iba.
	stream = cancion
	play()

##LOGICA QUITAR CANCION##
func quitar() -> void:
	stop()
