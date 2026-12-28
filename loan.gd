extends Panel

@onready var mainfactory: Node2D = $"/root/mainfactory"
@onready var bank: Control = $"../../.."

var amount: int = 0
@onready var due: Timer = $Timer
@onready var pay: Button = $pay
@onready var time_left: Label = $"time left"
@onready var label: Label = $label

func format_time(seconds) -> String:
	seconds = int(seconds)
	var string: String = ""
	if seconds / (60 * 60) > 1:
		string = "%d:" % floor(seconds / (60 * 60))
		seconds %= 60 * 60
	if seconds / 60 > 1:
		string += "%d:" % floor(seconds / 60)
		seconds %= 60
	string += "%2d" % seconds
	return string

func on_timeout():
	mainfactory.money -= amount * 2
	
	queue_free()

func on_pay():
	mainfactory.money -= amount
	queue_free()

func _ready():
	label.text = "loan of $%d" % amount
	due.timeout.connect(on_timeout)
	pay.button_down.connect(on_pay)
	due.start()

func _process(_float):
	time_left.text = "due in %s" % format_time(due.time_left)
	pay.disabled = mainfactory.money < amount
