extends CharacterBody3D

@export var speed: float = 3.0
var destination := Vector3.ZERO
var change_timer := 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.65
    collider.shape = capsule
    collider.position.y = 0.82
    add_child(collider)

    var visual := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.38
    mesh.height = 1.65
    visual.mesh = mesh
    visual.position.y = 0.82
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.95, 0.55, 0.18)
    visual.material_override = material
    add_child(visual)
    _pick_destination()

func _physics_process(delta: float) -> void:
    change_timer -= delta
    if change_timer <= 0.0 or global_position.distance_to(destination) < 1.5:
        _pick_destination()
    var direction := destination - global_position
    direction.y = 0
    if direction.length() > 0.2:
        direction = direction.normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 4.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    move_and_slide()

func _pick_destination() -> void:
    destination = Vector3(randf_range(-34, 34), 0, randf_range(-34, 34))
    change_timer = randf_range(3.0, 7.0)
