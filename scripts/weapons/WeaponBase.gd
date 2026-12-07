extends Node3D

@export var Weapon_Data: WeaponData

func print_weapon_info():
	print(Weapon_Data.damage)
	print(Weapon_Data.weapon_name)
	print(Weapon_Data.fire_rate)
	print(Weapon_Data.magazine_size)

@export var camera: Camera3D

func takeDamage(name: Object, damage: int):
	name.set("health", name.get("health") - damage)

func fire():
	var space_state = camera.get_world_3d().direct_space_state

	var origin = camera.global_position
	var direction = -camera.global_transform.basis.z

	var query = PhysicsRayQueryParameters3D.create(
		origin,
		origin + direction * 1000.0
	)

	var result = space_state.intersect_ray(query)

	if result:
		print("Hit: ", result.collider.name)

		var has_health = false
	
		for property in result.collider.get_property_list():
			if property.name == "health":
				has_health = true
			
				print("Has health variable with ", result.collider.get("health"), " amount of health!")
				
				if result.collider.get("health") > 0:
					takeDamage(result.collider, Weapon_Data.damage)
					print(result.collider.name, " took ", Weapon_Data.damage, " amount of health. Current health is now ", result.collider.get("health"))
				elif result.collider.get("health") <= 0: 
					print("Target destroyed!")
				
				break

		if not has_health:
			print("Object has no health!")

	else:
		print("Miss!")
			
