extends Area3D

signal collected

func _ready() -> void:
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 1.15
    collision.shape = sphere
    add_child(collision)

    var visual := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.42
    mesh.height = 0.84
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.15, 0.95, 0.8)
    material.emission_enabled = true
    material.emission = Color(0.05, 0.8, 0.65)
    visual.material_override = material
    add_child(visual)
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    rotate_y(1.5 * delta)

func _on_body_entered(body: Node3D) -> void:
    if body.name == "Player":
        collected.emit()
        queue_free()
