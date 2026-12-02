extends CharacterBody3D

@export var move_speed: float = 6.2
@export var jump_velocity: float = 5.5
@export var look_sensitivity: float = 0.006
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_touch := Vector2.ZERO
var left_touch_id := -1
var right_touch_id := -1
var left_origin := Vector2.ZERO
var camera_pivot: Node3D

func _ready() -> void:
    name = "Player"
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    collider.shape = capsule
    collider.position.y = 0.9
    add_child(collider)

    var body_mesh := MeshInstance3D.new()
    var body := CapsuleMesh.new()
    body.radius = 0.42
    body.height = 1.8
    body_mesh.mesh = body
    body_mesh.position.y = 0.9
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.16, 0.62, 0.92)
    mat.metallic = 0.12
    body_mesh.material_override = mat
    add_child(body_mesh)

    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.45
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.1, 5.2)
    camera.rotation.x = -0.12
    camera.current = true
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.5 and left_touch_id == -1:
                left_touch_id = event.index
                left_origin = event.position
                move_touch = Vector2.ZERO
            elif right_touch_id == -1:
                right_touch_id = event.index
        else:
            if event.index == left_touch_id:
                left_touch_id = -1
                move_touch = Vector2.ZERO
            if event.index == right_touch_id:
                right_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == left_touch_id:
            move_touch = ((event.position - left_origin) / 90.0).limit_length(1.0)
        elif event.index == right_touch_id:
            _apply_look(event.relative)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _apply_look(event.relative)

func _apply_look(delta: Vector2) -> void:
    camera_pivot.rotation.y -= delta.x * look_sensitivity
    camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - delta.y * look_sensitivity, -0.75, 0.25)

func _physics_process(delta: float) -> void:
    var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var input_vec := move_touch if move_touch.length() > 0.05 else keyboard
    var basis := camera_pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0
    right.y = 0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_vec.x + forward * -input_vec.y).normalized()

    if direction.length() > 0.05:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 9.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()
