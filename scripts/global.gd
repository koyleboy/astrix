extends Node

var prices = {
	wood = 1,
	coal = 3,
	"iron electromagnet" = 150,
	"steel electromagnet" = 200,
}
var for_sale = {
	wood = 1,
	coal = 3,
	"raw tin" = 7, 
	"raw zinc" = 12, 
	"raw aluminum" = 12,
	"raw copper" = 15, 
	"raw iron" = 16, 
	"raw titanium" = 47, 
	"raw tungsten" = 60, 
}

var money: int = 0:
	set(value):
		if money != value:
			money = value
			money_change.emit(value)
signal money_change

const metals = {
	tin = 7,
	zinc = 12, 
	aluminum = 12, 
	copper = 15, 
	iron = 16, 
	titanium = 47, 
	tungsten = 60, 
	steel = 18, 
	brass = 28, 
	bronze = 26, 
	duralumin = 110
}
const molds = ["ingot", "gear"]

const machines = {
	burner = {
		speed = 1, #seconds at 100% wattage
		max_slots = 1
	},
	furnace = {
		speed = 1,
		max_slots = 2
	},
	foundry = {
		speed = 2,
		max_slots = 2
	},
	pressurizer = {
		speed = 60,
		max_slots = 1
	},
	press = {
		speed = 2,
		max_slots = 1
	},
	extruder = {
		speed = 5,
		max_slots = 1
	},
	magnetizer = {
		speed = 4,
		max_slots = 1
	},
	assembler = {
		speed = 5,
		max_slots = 2
	}
}

var recipes = {
	burner = [
		{
			recipe = {wood = 2},
			wattage = 50,
			product = {coal = 1}
		}
	],
	furnace = [
		{
			recipe = {"raw tin" = 1, coal = 1},
			wattage = 200,
			product = {"molten tin" = 1, slag = 1}
		},
		{
			recipe = {"raw zinc" = 1, coal = 1},
			wattage = 300,
			product = {"molten zinc" = 1, slag = 1}
		},
		{
			recipe = {"raw aluminum" = 1, coal = 1},
			wattage = 350,
			product = {"molten aluminum" = 1, slag = 1}
		},
		{
			recipe = {"raw copper" = 1, coal = 1},
			wattage = 500,
			product = {"molten copper" = 1, slag = 1}
		},
		{
			recipe = {"raw iron" = 1, coal = 1},
			wattage = 600,
			product = {"molten iron" = 1, slag = 1}
		},
		{
			recipe = {"raw titanium" = 1, coal = 1},
			wattage = 600,
			product = {"molten titanium" = 1, slag = 1}
		},
		{
			recipe = {"raw tungsten" = 1, coal = 1},
			wattage = 1200,
			product = {"molten tungsten" = 1, slag = 1}
		},
		{
			recipe = {"silica" = 1, coal = 1},
			wattage = 2000,
			product = {"silicon" = 1, slag = 1}
		},
	],
	foundry = [
		{
			recipe = {"molten iron" = 2, coal = 1},
			wattage = 300,
			product = {"molten steel" = 2, slag = 1}
		},
		{
			recipe = {"molten copper" = 2, "molten zinc" = 1},
			wattage = 300,
			product = {"molten brass" = 2, slag = 1}
		},
		{
			recipe = {"molten copper" = 2, "molten tin" = 1},
			wattage = 300,
			product = {"molten bronze" = 2, slag = 1}
		},
		{
			recipe = {"molten aluminum" = 5, "molten copper" = 1},
			wattage = 300,
			product = {"molten duralumin" = 5, slag = 1}
		},
	],
	pressurizer = [
		{
			recipe = {coal = 10},
			wattage = 300000,
			product = {diamond = 1}
		},
		{
			recipe = {"molten aluminum" = 10},
			wattage = 300000,
			product = {sapphire = 1}
		},
		{
			recipe = {borax = 10},
			wattage = 300000,
			product = {ruby = 1}
		},
	],
	press = [],
	extruder = [],
	magnetizer = [
		{
			recipe = {"iron rod" = 1},
			wattage = 2000,
			product = {"iron magnet" = 1}
		},
		{
			recipe = {"steel rod" = 1},
			wattage = 2000,
			product = {"steel magnet" = 1}
		},
	],
	assembler = [
		{
			recipe = {"copper wire" = 1, "iron rod" = 1},
			wattage = 500,
			product = {"iron electromagnet" = 1}
		},
		{
			recipe = {"copper wire" = 1, "steel rod" = 1},
			wattage = 500,
			product = {"steel electromagnet" = 1}
		},
	]
}

func _ready():
	for metal in metals:
		for mold in molds:
			recipes.foundry.append(
				{
					recipe = {"molten %s" % metal : 1, "%s" % mold : 1},
					wattage = 0,
					product = {"%s %s" % [metal, mold] : 1}
				}
			)
		recipes.press.append(
			{
				recipe = {"%s ingot" % metal : 1},
				wattage = 500,
				product = {"%s plate" % metal : 1}
			}
		)
		recipes.press.append(
			{
				recipe = {"%s rod" % metal : 1},
				wattage = 500,
				product = {"%s nail" % metal : 1}
			}
		)
		recipes.extruder.append(
			{
				recipe = {"%s ingot" % metal : 1},
				wattage = 500,
				product = {"%s rod" % metal : 1}
			}
		)
		recipes.extruder.append(
			{
				recipe = {"%s rod" % metal : 1},
				wattage = 500,
				product = {"%s wire" % metal : 3}
			}
		)
		recipes.assembler.append(
			{
				recipe = {"%s nail" % metal : 1, "%s wire" % metal: 1},
				wattage = 700,
				product = {"%s screw" % metal : 1}
			}
		)
		prices["raw %s" % metal] = metals[metal]
		prices["%s ingot" % metal] = floor(metals[metal] * 1.4)
		prices["%s gear" % metal] = floor(metals[metal] * 1.6)
		prices["%s plate" % metal] = floor(metals[metal] * 1.2)
		prices["%s rod" % metal] = floor(metals[metal] * 1.4)
		prices["%s wire" % metal] = floor(metals[metal] * 1.3)
		prices["%s screw" % metal] = floor(metals[metal] * 1.8)
