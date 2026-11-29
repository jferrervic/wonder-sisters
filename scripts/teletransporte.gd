extends Area2D

@export var destino: Node2D   # A donde te manda. Arrastra aqui el DestinoTP del nivel.

var ocupado := false

func _ready() -> void:
	body_entered.connect(al_tocar)

##LOGICA TELETRANSPORTE##
# Se sube una hermana, sale la luz y aparece arriba.
func al_tocar(cuerpo: Node2D) -> void:
	if ocupado or not cuerpo is CharacterBody2D or destino == null:
		return
	ocupado = true
	$AnimatedSprite2D.play("viajar")
	#await get_tree().create_timer(0.35).timeout   # Espera a que este la luz encendida.
	await get_tree().create_timer(0.7).timeout   # Mas lento, con 0.35 se iba antes de verse la luz. (Ensayo error)
	cuerpo.global_position = destino.global_position
	cuerpo.velocity = Vector2.ZERO
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("reposo")
	ocupado = false
