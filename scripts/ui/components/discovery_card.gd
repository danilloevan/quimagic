class_name DiscoveryCardReveal
extends Control

signal reveal_finished

@onready var _artwork: TextureRect = $Artwork

var _reveal_tween: Tween


func _ready() -> void:
	resized.connect(_center_pivot)
	_center_pivot()


func reveal(card_data: DiscoveryCardData) -> void:
	if _reveal_tween:
		_reveal_tween.kill()
	_artwork.texture = card_data.artwork
	_artwork.accessibility_name = card_data.display_name
	modulate.a = 0.0
	scale = Vector2.ONE * 0.85
	_reveal_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_reveal_tween.tween_property(self, "modulate:a", 1.0, 0.32)
	_reveal_tween.tween_property(self, "scale", Vector2.ONE * 1.04, 0.32)
	_reveal_tween.chain().tween_property(self, "scale", Vector2.ONE, 0.13)
	_reveal_tween.finished.connect(func() -> void: reveal_finished.emit())


func _center_pivot() -> void:
	pivot_offset = size * 0.5
