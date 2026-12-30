extends Control

@onready var mainfactory: Node2D = $"/root/mainfactory"

@onready var catalog: GridContainer = $items/container
@onready var catalog_asset: Panel = $items/container/asset

@onready var receipt: Panel = $cart/Control/receipt
@onready var receipt_list: VBoxContainer = receipt.get_node("list/container")
@onready var receipt_asset: Panel = receipt_list.get_node("asset")
@onready var total_text: RichTextLabel = receipt.get_node("total")
@onready var balance_text: RichTextLabel = receipt.get_node("balance")
@onready var order_button: Button = receipt.get_node("order")

var cart_list: Dictionary[String, int] = {}
var total: int = 0
var balance: int = 0
var focused

func on_amt_focus(a):
	focused = a

func calculate_balance(money: int = Global.money):
	balance = money - total
	balance_text.text = "[fill]balance: [color=%s]%d" % [
		"#4f4" if balance >= 0 else "#f44",
		balance
	]
	order_button.disabled = balance < 0

func calculate_total():
	total = 0
	for item in cart_list:
		total += Global.for_sale[item] * cart_list[item]
	var check = total > 0
	total_text.visible = check
	balance_text.visible = check
	order_button.visible = check
	if not check: return
	total_text.text = "[fill]total: $%d" % total
	calculate_balance()

func add_to_catalog(item: String) -> Panel:
	var clone = catalog_asset.duplicate()
	clone.visible = true
	clone.get_node("label").text = "%s: %d" % [item, Global.for_sale[item]]
	if ResourceLoader.exists("res://images/items/%s.webp" % item):
		clone.get_node("icon").texture = load("res://images/items/%s.webp" % item)
	
	clone.get_node("add").button_down.connect(func():
		add_to_receipt(item)
)
	
	clone.process_mode = Node.PROCESS_MODE_INHERIT
	catalog.add_child(clone)
	return clone

func add_to_receipt(item: String) -> Panel:
	if cart_list.has(item): 
		cart_list[item] += 1
		return
	var clone = receipt_asset.duplicate()
	clone.visible = true
	clone.get_node("label").text = item
	if ResourceLoader.exists("res://images/items/%s.webp" % item):
		clone.get_node("icon").texture = load("res://images/items/%s.webp" % item)
	
	var amount: LineEdit = clone.get_node("amount")
	amount.text = "1"
	amount.set_meta(&"old_text", "")
	
	var tt: Label = clone.get_node("total")
	tt.text = "total: %s" % (int(amount.text) * Global.for_sale[item])
	
	amount.text_changed.connect(func(text: String):
		if text.is_valid_int() or text == "":
			var amt = int(text)
			if amt > 100: amt = 100
			cart_list[item] = amt
			tt.text = "total: %s" % (amt * Global.for_sale[item])
			amount.set_meta(&"old_text", text)
			amount.text = "%d" % amt
			calculate_total()
		else:
			amount.text = amount.get_meta(&"old_text")
		amount.caret_column = amount.text.length()
)
	amount.focus_entered.connect(on_amt_focus.bind(amount))
	amount.focus_exited.connect(func():
		if amount.text.is_valid_int() or amount.text == "":
			var amt = int(amount.text)
			if amt <= 0:
				cart_list.erase(item)
				calculate_total()
				clone.queue_free()
)
	var remove: Button = clone.get_node("remove")
	remove.button_down.connect(func():
		cart_list.erase(item)
		calculate_total()
		clone.queue_free()
)
	
	cart_list[item] = 1
	calculate_total()
	
	clone.process_mode = Node.PROCESS_MODE_INHERIT
	receipt_list.add_child(clone)
	return clone

func order():
	if balance < 0: return
	Global.money -= total
	calculate_total()
	mainfactory.spawn_crate(cart_list)

func _input(event: InputEvent):
	if focused and event is InputEventMouseButton and not focused.get_global_rect().has_point(event.position):
		focused.release_focus()
		focused = null

func _ready():
	Global.money_change.connect(calculate_balance)
	order_button.button_down.connect(order)
	calculate_total()
	for item in Global.for_sale:
		add_to_catalog(item)
