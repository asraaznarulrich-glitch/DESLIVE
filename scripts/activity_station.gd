extends StaticBody3D
class_name ActivityStation

signal activity_used(title: String, result: Dictionary)
var activity_id := "work"
var title := "Work"
var description := "Earn money through honest work."
var action_label := "Work"

func configure(id: String, display_title: String, detail: String, label: String, tint: Color) -> void:
	activity_id = id
	title = display_title
	description = detail
	action_label = label
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.5, 1.5, 1.5)
	mesh_instance.mesh = mesh
	mesh_instance.position.y = 0.75
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.12
	mat.roughness = 0.48
	mesh_instance.material_override = mat
	add_child(mesh_instance)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5, 1.5, 1.5)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.75
	add_child(collider)

func interact(stats: Dictionary) -> Dictionary:
	var result := stats.duplicate(true)
	match activity_id:
		"work":
			if result.energy < 15:
				return {"ok": false, "message": "Not enough energy. Rest first."}
			result.energy -= 15
			result.money += 80
			result.reputation += 2
			return {"ok": true, "message": "+80 credits • Work completed", "stats": result}
		"study":
			if result.energy < 10:
				return {"ok": false, "message": "Not enough energy. Rest first."}
			result.energy -= 10
			result.knowledge += 8
			return {"ok": true, "message": "+8 knowledge • Skill improved", "stats": result}
		"rest":
			result.energy = mini(100, result.energy + 45)
			result.health = mini(100, result.health + 8)
			result.day += 1
			return {"ok": true, "message": "You feel refreshed. A new day begins.", "stats": result}
		"market":
			if result.money < 25:
				return {"ok": false, "message": "You need 25 credits for supplies."}
			result.money -= 25
			result.health = mini(100, result.health + 18)
			result.energy = mini(100, result.energy + 10)
			return {"ok": true, "message": "Supplies purchased. Health and energy restored.", "stats": result}
	return {"ok": false, "message": "This activity is not available yet."}
