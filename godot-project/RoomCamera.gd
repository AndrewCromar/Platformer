extends Camera2D

@export var transition_speed: float = 8.0
@export var player_path: NodePath
@export var rooms_path: NodePath

@onready var player: CharacterBody2D = get_node(player_path)
@onready var rooms_container: Node2D = get_node(rooms_path)

var current_room: Area2D = null
var target_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	position_smoothing_enabled = false
	if player and rooms_container:
		_detect_current_room()
		if current_room:
			target_pos = _get_room_center(current_room)
			global_position = target_pos

func _physics_process(delta: float) -> void:
	if not player or not rooms_container:
		return
	_detect_current_room()
	if current_room:
		target_pos = _get_room_center(current_room)
	global_position = global_position.lerp(target_pos, transition_speed * delta)

func _detect_current_room() -> void:
	var player_pos := player.global_position
	for room in rooms_container.get_children():
		if room is Area2D:
			var shape_node := room.get_child(0) as CollisionShape2D
			if shape_node and shape_node.shape is RectangleShape2D:
				var rect_shape: RectangleShape2D = shape_node.shape
				var room_center: Vector2 = room.global_position + shape_node.position
				var half_size: Vector2 = rect_shape.size / 2.0
				var room_rect := Rect2(room_center - half_size, rect_shape.size)
				if room_rect.has_point(player_pos):
					if room != current_room:
						current_room = room
					return

func _get_room_center(room: Area2D) -> Vector2:
	var shape_node := room.get_child(0) as CollisionShape2D
	if shape_node:
		return room.global_position + shape_node.position
	return room.global_position
