extends Node3D

const PROP_COLORS := [Color("ff5b5b"), Color("45b8ff"), Color("ffd447"), Color("8d6bff")]

var xr_origin: XROrigin3D
var right_hand: XRController3D
var spawned_count := 0

func _ready() -> void:
	_build_world()
	_setup_xr()

func _build_world() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "Floor"
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	floor_mesh.mesh = plane
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("343c52")
	floor_mesh.material_override = floor_material
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(30, 0.2, 30)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.1
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.2
	add_child(sun)

	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9eafd2")
	env.ambient_light_energy = 0.6
	environment.environment = env
	add_child(environment)

func _setup_xr() -> void:
	var xr_interface := XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		get_viewport().use_xr = true

	xr_origin = XROrigin3D.new()
	xr_origin.name = "XROrigin3D"
	add_child(xr_origin)

	var camera := XRCamera3D.new()
	camera.name = "XRCamera3D"
	xr_origin.add_child(camera)

	var left_hand := XRController3D.new()
	left_hand.name = "LeftHand"
	left_hand.tracker = "left_hand"
	xr_origin.add_child(left_hand)

	right_hand = XRController3D.new()
	right_hand.name = "RightHand"
	right_hand.tracker = "right_hand"
	right_hand.button_pressed.connect(_on_right_hand_button)
	xr_origin.add_child(right_hand)

func _on_right_hand_button(button_name: String) -> void:
	var button := button_name.to_lower()
	if button.contains("trigger"):
		_spawn_prop()
	elif button.contains("grip"):
		_spawn_npc()

func _spawn_prop() -> void:
	var prop := RigidBody3D.new()
	prop.name = "SpawnedProp"
	var mesh_instance := MeshInstance3D.new()
	var shape: PrimitiveMesh
	match spawned_count % 3:
		0:
			shape = BoxMesh.new()
		1:
			shape = SphereMesh.new()
		_:
			shape = CylinderMesh.new()
	mesh_instance.mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = PROP_COLORS[spawned_count % PROP_COLORS.size()]
	material.metallic = 0.15
	mesh_instance.material_override = material
	prop.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	match spawned_count % 3:
		0:
			collision.shape = BoxShape3D.new()
		1:
			collision.shape = SphereShape3D.new()
		_:
			collision.shape = CylinderShape3D.new()
	prop.add_child(collision)
	add_child(prop)
	prop.global_position = _spawn_position()
	prop.apply_central_impulse(-right_hand.global_transform.basis.z * 1.4)
	spawned_count += 1

func _spawn_npc() -> void:
	var npc := Node3D.new()
	npc.name = "FriendlyBot"
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.5
	capsule.radius = 0.35
	body.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("55d6a5")
	body.material_override = material
	body.position.y = 0.75
	npc.add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color("ffd7ad")
	head.material_override = head_material
	head.position.y = 1.65
	npc.add_child(head)
	add_child(npc)
	npc.global_position = _spawn_position()

func _spawn_position() -> Vector3:
	if right_hand:
		return right_hand.global_position + (-right_hand.global_transform.basis.z * 2.0)
	return Vector3(0, 0.5, -2)
