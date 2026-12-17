extends Area2D

signal hit 
signal scored

func _on_body_entered(body: Node2D) -> void:
	hit.emit()

func _on_score_area_body_entered(body: Node2D) -> void:
	pass
	#scored.emit()


func _on_delivery_area_entered(area: Area2D) -> void:
	if area.is_in_group("presents"):
		scored.emit()
		area.queue_free()
