extends Area3D

func _on_timer_timeout():
	$CollisionShape3D.disabled = false

func _on_body_entered(body):
	if body.is_in_group("player"):
		DmgText.popup_text("+1", body.global_position, Color.GOLD)
		get_parent().queue_free()
