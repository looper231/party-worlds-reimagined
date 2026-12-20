extends Sprite2D

@export_category("Keep sparkles only on these Quality Settings")
@export var maximum: bool = true
@export var medium: bool = true
@export var minimum: bool = false

@onready var quality: SettingsManager.QUALITY = SettingsManager.settings.quality
@onready var QUALITY = SettingsManager.QUALITY
@onready var particle_node: GPUParticles2D = $GPUParticles2D

func _ready() -> void:
	SettingsManager.settings_updated.connect(_update_visibility)
	_update_visibility.call_deferred()

func _update_visibility() -> void:
	quality = SettingsManager.settings.quality
	particle_node.emitting = (
		(maximum && quality == QUALITY.MAX) ||
		(medium && quality == QUALITY.MID) ||
		(minimum && quality == QUALITY.MIN)
	)
