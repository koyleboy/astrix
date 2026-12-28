extends Control

@onready var mainfactory: Node2D = $"/root/mainfactory"

@onready var catalog: GridContainer = $items/container
@onready var catalog_asset: Panel = $items/container/asset

@onready var cart: Control = $cart/Control
@onready var receipt: Panel = $cart/Control/receipt
@onready var receipt_list: VBoxContainer = receipt.get_node("list/container")
@onready var receipt_asset: Panel = receipt_list.get_node("asset")
@onready var total_text: RichTextLabel = receipt.get_node("total")
@onready var balance_text: RichTextLabel = receipt.get_node("balance")
@onready var order_button: Button = receipt.get_node("order")

var prices = {
	box = 1
}
