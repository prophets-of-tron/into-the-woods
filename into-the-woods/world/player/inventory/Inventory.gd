extends GridContainer

export (Texture)var normal_texture
export (Texture)var selected_texture

# the index of the selected slot
var selected setget _selected_set,_selected_get

func _selected_set(value):
	if value < 0 or value >= size:
		print("[ERROR] Failed to set selected inventory slot to ", value, " because it's outside of the valid range.")
		return

	var before = get_child(selected)
	before.texture = normal_texture	# revert previously selected slot
	if before.has_object():
		before.get_object().unequip()

	selected = value

	var after = get_child(selected)
	after.texture = selected_texture # update newly selected slot
	if after.has_object():
		after.get_object().equip()

func _selected_get():
	return selected

var size
var current_cost = 0
var constants

func _ready():
	size = columns
	selected = 0
	constants = get_node("/root/Constants")

func add_object(obj):
	# Prevent exceeding the inventory cost limit
	if current_cost + obj.cost > constants.inventory_max_points:
		# too costly to carry
		return false

	var n = 0
	while n < size and get_child(n).has_object():
		n += 1

	if n == size:
		# no room
		return false
	else:
		get_child(n).set_object(obj)
		current_cost += obj.cost
		if n == selected:
			get_child(n).equip()
		return true

func remove_object(index):
	var slot = get_child(index)
	var obj = slot.get_object()
	if index == selected:
		slot.unequip()
	slot.clear_object()
	if obj != null:
		current_cost -= obj.cost
