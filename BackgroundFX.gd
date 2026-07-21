extends Control
class_name BackgroundFX
# Agrega vida a un fondo estático: partículas flotando (polvo/embers/estrellas
# según el color que le pases) + un "respiro" de luz suave (shimmer).
# Uso: instanciar como hijo de la pantalla, detrás de la UI, y setear
# particle_color/particle_count según la escena.

@export var particle_color: Color = Color(1, 0.9, 0.6, 0.5)
@export var particle_count: int = 25
@export var shimmer: bool = true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_right = 1.0
	anchor_bottom = 1.0
	_add_particles()
	if shimmer:
		_add_shimmer()

func _add_particles() -> void:
	var p := CPUParticles2D.new()
	add_child(p)
	p.position = Vector2(540, 960) # centro del viewport 1080x1920
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(540, 960)
	p.amount = particle_count
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.direction = Vector2(0, -1)
	p.spread = 25.0
	p.gravity = Vector2(0, -6)
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 12.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.5
	p.color = particle_color

func _add_shimmer() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(1, 1, 1, 0.04)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.anchor_right = 1.0
	overlay.anchor_bottom = 1.0
	add_child(overlay)
	var tw := create_tween().set_loops()
	tw.tween_property(overlay, "color:a", 0.14, 2.2)
	tw.tween_property(overlay, "color:a", 0.03, 2.2)
