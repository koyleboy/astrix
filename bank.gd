extends Control

@onready var mainfactory: Node2D = $"/root/mainfactory"

@onready var ask_panel: Control = $"ask for money/Control"
@onready var input: LineEdit = ask_panel.get_node("input")
@onready var ask: Button = ask_panel.get_node("ask")
@onready var amount_left_text: Label = ask_panel.get_node("amount left")

@onready var loans_list: VBoxContainer = $"loans/container"
@onready var loans_asset: Panel = loans_list.get_node("asset")

@export var max_loans: int = 1
var loans: Array = []

func on_loan_delete(loan):
	loans.erase(loan)

func create_loan(amt):
	var clone = loans_asset.duplicate()
	clone.visible = true
	clone.amount = amt
	clone.get_node("Timer").wait_time = 30 * 60
	clone.process_mode = Node.PROCESS_MODE_INHERIT
	loans_list.add_child(clone)
	loans.append(clone)
	clone.tree_exited.connect(on_loan_delete.bind(clone))

func on_input_focus_lost():
	var amt = int(input.text)
	if not amt or amt <= 0:
		input.placeholder_text = "please input a positive integer"
		var timer = get_tree().create_timer(3.0)
		timer.timeout.connect(
		func(): 
			input.placeholder_text = "loan amount"
)
	input.text = "%d" % amt
	mainfactory.money += amt

func on_ask():
	var amt = int(input.text)
	if amt > 0:
		create_loan(amt)
		input.text = ""

func _input(event: InputEvent):
	if input.has_focus() and event is InputEventMouseButton and not input.get_global_rect().has_point(event.position):
		input.release_focus()

func _ready():
	input.focus_exited.connect(on_input_focus_lost)
	ask.button_down.connect(on_ask)

func _process(_float):
	ask.disabled = loans.size() >= max_loans or input.text == "" or int(input.text) <= 0
	amount_left_text.text = "you currently have %d loan(s) left available" % (max_loans - loans.size())
