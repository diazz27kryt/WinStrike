extends CharacterBody3D

const SPEED := 7.0
const JUMP_VELOCITY := 6.5
const LOOK_SENSITIVITY := 0.006

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var yaw := 0.0
var pitch := -0.18
var move_touch := Vector2.ZERO
var look_touch_id := -1
var look_delta := Vector2.ZERO
var jump_requested := false
var camera_pivot: Node3D

func _ready() -> void:
    _build_character()
    _build_touch_ui()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var mesh := MeshInstance3D.new()
    mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.22, 0.72, 0.95)
    mat.metallic = 0.28
    mat.roughness = 0.35
    mesh.material_override = mat
    mesh.position.y = 0.9
    add_child(mesh)

    var shape := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.42
    capsule_shape.height = 1.8
    shape.shape = capsule_shape
    shape.position.y = 0.9
    add_child(shape)

    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.45
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.1, 5.2)
    camera.rotation_degrees.x = -9
    camera.current = true
    camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif jump_requested or Input.is_action_just_pressed("jump"):
        velocity.y = JUMP_VELOCITY
    jump_requested = false

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if move_touch.length() > 0.12:
        input_vector = move_touch
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    if direction:
        velocity.x = direction.x * SPEED
        velocity.z = direction.z * SPEED
    else:
        velocity.x = move_toward(velocity.x, 0, SPEED * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, SPEED * 5 * delta)
    move_and_slide()

    if look_delta.length() > 0.0:
        _rotate_view(look_delta)
        look_delta = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _rotate_view(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.42:
            look_touch_id = event.index
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        _rotate_view(event.relative)

func _rotate_view(delta_pixels: Vector2) -> void:
    yaw -= delta_pixels.x * LOOK_SENSITIVITY
    pitch = clamp(pitch - delta_pixels.y * LOOK_SENSITIVITY, -0.85, 0.45)
    rotation.y = yaw
    camera_pivot.rotation.x = pitch

func _build_touch_ui() -> void:
    var layer := CanvasLayer.new()
    layer.name = "TouchControls"
    add_child(layer)

    var pad := Control.new()
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.position = Vector2(28, -190)
    pad.size = Vector2(190, 160)
    layer.add_child(pad)

    var base := ColorRect.new()
    base.size = Vector2(150, 150)
    base.position = Vector2(8, 4)
    base.color = Color(0.15, 0.22, 0.30, 0.48)
    pad.add_child(base)

    var stick := ColorRect.new()
    stick.size = Vector2(58, 58)
    stick.position = Vector2(54, 50)
    stick.color = Color(0.28, 0.82, 0.91, 0.82)
    pad.add_child(stick)

    pad.gui_input.connect(_on_pad_input.bind(stick))

    var jump_button := Button.new()
    jump_button.text = "JUMP"
    jump_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    jump_button.position = Vector2(-142, -128)
    jump_button.size = Vector2(112, 82)
    jump_button.add_theme_font_size_override("font_size", 20)
    jump_button.modulate = Color(0.55, 1.0, 0.96, 0.9)
    jump_button.pressed.connect(func(): jump_requested = true)
    layer.add_child(jump_button)

func _on_pad_input(event: InputEvent, stick: ColorRect) -> void:
    if event is InputEventScreenTouch or event is InputEventScreenDrag:
        if event is InputEventScreenTouch and not event.pressed:
            move_touch = Vector2.ZERO
            stick.position = Vector2(54, 50)
            return
        var local_pos := event.position - Vector2(103, 79)
        var radius := 54.0
        var clamped := local_pos.limit_length(radius)
        move_touch = Vector2(clamped.x / radius, clamped.y / radius)
        stick.position = Vector2(54, 50) + clamped * 0.55
