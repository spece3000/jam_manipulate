extends Area2D

func _on_body_entered(body: Node2D) -> void:
	Events.get_batery.emit()
	queue_free()
