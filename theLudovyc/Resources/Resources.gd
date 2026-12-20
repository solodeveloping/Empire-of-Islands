extends Object
class_name Resources

# WARN : if you change the order or insert something
# You will have to modify the resources indicators in the GUI as of now
enum Types {
	# WARN: do not use Wood for now, use Plank instead
	Wood,
	Textile,
	GameMeat,
	Plank,
	Potato,
	Pig,
	Meat,
	Stone,
	StoneBrick,
	Wool,
	Wheat,
	Flour,
	Bread,
	Fish,
	Clay,
	ClayBrick,
	Gold,
	Tomato,
	# TODO: add sugarcane and the building for sugarcane -> sugar
	Sugar,
	# TODO: other types of liquor
	Liquor,
	Salt,
	Cattle,
	Honey,
	Grapes,
	Hops,
	Beer,
	Tobacco,
	Cigars,
	Cocoa,
	Confections,
	Spices,
	Condiments,
	MedicinalHerbs,
	IronOre,
	IronIngots,
	Charcoal,
	Tools,
}

const Icons = {
	# Level 1
	Types.Gold: preload("uid://toeqa364p2tp"),
	Types.Wood: preload("res://Art/Image/Gui/Icons/Resources/32/008.png"),
	Types.GameMeat: preload("res://Art/Image/Gui/Icons/Resources/32/013.png"),
	Types.Fish: preload("res://Art/Temp/cc0-food-icons/fish_tail.png"),
	# Level 2
	Types.Plank: preload("res://Art/Image/Gui/Icons/Resources/32/004.png"),
	Types.Potato: preload("res://Art/Image/Gui/Icons/Resources/32/015.png"),
	Types.Pig: preload("res://Art/Image/Gui/Icons/Resources/32/036.png"),
	Types.Cattle: preload("uid://xsql24udu3vg"),
	Types.Meat: preload("res://Art/Image/Gui/Icons/Resources/32/005.png"),
	Types.Wool: preload("res://Art/Image/Gui/Icons/Resources/32/010.png"),
	Types.Wheat: preload("res://Art/Image/Gui/Icons/Resources/32/042.png"),
	Types.Flour: preload("res://Art/Image/Gui/Icons/Resources/32/044.png"),
	Types.Clay: preload("res://Art/Image/Gui/Icons/Resources/32/021.png"),
	Types.ClayBrick: preload("res://Art/Image/Gui/Icons/Resources/32/007.png"),
	Types.Sugar: preload("uid://cbhabrpskpjun"),
	Types.Liquor: preload("uid://cii2684a7yjae"),
	# Level 3
	Types.Bread: preload("res://Art/Temp/cc0-food-icons/bread.png"),
	Types.Textile: preload("res://Art/Image/Gui/Icons/Resources/32/003.png"),
	Types.Stone: preload("res://Art/Image/Gui/Icons/Resources/32/051.png"),
	Types.StoneBrick: preload("res://Art/Image/Gui/Icons/Resources/32/052.png"),
	Types.Salt: preload("uid://cgx4ai7ucbjp7"),
	Types.IronOre: preload("uid://cq7c6s7v2jkj6"),
	Types.IronIngots: preload("uid://b6fxwtlna8nnx"),
	Types.Charcoal: preload("uid://f057fc4g43b7"),
	Types.Tools: preload("uid://coxtq1wymx47"),
	# Level 4
	Types.Honey: preload("uid://b7bvyubqbjdqs"),
	Types.Grapes: preload("uid://c4o7hx0kgn0by"),
	Types.Hops: preload("uid://dduu7s00g6lqd"),
	Types.Beer: preload("uid://clyhdkx8qoo3i"),
	Types.Tobacco: preload("uid://o5d0lo5fryo1"),
	Types.Cigars: preload("uid://s7hew2muqik4"),
	Types.Cocoa: preload("uid://t28stg4a7p30"),
	Types.Confections: preload("uid://0dv55tpv7a40"),
	Types.Spices: preload("uid://cv61q4dv7a75k"),
	Types.Condiments: preload("uid://y2idb63mtmfa"),
	Types.MedicinalHerbs: preload("uid://jv18k80kpqru"),
	# Others
	Types.Tomato: preload("uid://dsu42ubiaxcqq"),
}

enum Datas { Name, Type, Level, }

const datas = {
	# Level 1
	Types.Wood: {
		Datas.Name: &"Wood", 
		Datas.Type: Types.Wood,
	},
	Types.Gold: {
		Datas.Name: &"Gold", 
		Datas.Type: Types.Gold,
	},
	Types.Tools: {
		Datas.Name: &"Tools", 
		Datas.Type: Types.Tools,
	},
	Types.GameMeat:
	{
		Datas.Name: &"Game meat",
		Datas.Type: Types.GameMeat,
	},
	Types.Fish:
	{
		Datas.Name: &"Fish",
		Datas.Type: Types.Fish,
	},
	Types.Potato:
	{
		Datas.Name: &"Potato",
		Datas.Type: Types.Potato,
	},
	Types.Wool:
	{
		Datas.Name: &"Wool",
		Datas.Type: Types.Wool,
	},
	Types.Wheat:
	{
		Datas.Name: &"Wheat",
		Datas.Type: Types.Wheat,
	},
	Types.Tomato:
	{
		Datas.Name: &"Tomato",
		Datas.Type: Types.Tomato,
	},
	# Level 2
	Types.Textile:
	{
		Datas.Name: &"Textile",
		Datas.Type: Types.Textile,
	},
	Types.Plank:
	{
		Datas.Name: &"Plank",
		Datas.Type: Types.Plank,
	},
	Types.Hops:
	{
		Datas.Name: &"Hops",
		Datas.Type: Types.Hops,
	},
	Types.Pig:
	{
		Datas.Name: &"Pig",
		Datas.Type: Types.Pig,
	},
	Types.Cattle:
	{
		Datas.Name: &"Cattle",
		Datas.Type: Types.Cattle,
	},
	Types.Flour:
	{
		Datas.Name: &"Flour",
		Datas.Type: Types.Flour,
	},
	Types.Clay:
	{
		Datas.Name: &"Clay",
		Datas.Type: Types.Clay,
	},
	Types.ClayBrick:
	{
		Datas.Name: &"Clay brick",
		Datas.Type: Types.ClayBrick,
	},
	Types.Sugar:
	{
		Datas.Name: &"Sugar",
		Datas.Type: Types.Sugar,
	},
	Types.Liquor:
	{
		Datas.Name: &"Liquor",
		Datas.Type: Types.Liquor,
	},
	Types.Beer:
	{
		Datas.Name: &"Beer",
		Datas.Type: Types.Beer,
	},
	# Level 3
	Types.Meat:
	{
		Datas.Name: &"Meat",
		Datas.Type: Types.Meat,
	},
	Types.Bread:
	{
		Datas.Name: &"Bread",
		Datas.Type: Types.Bread,
	},
	Types.Stone:
	{
		Datas.Name: &"Stone",
		Datas.Type: Types.Stone,
	},
	Types.StoneBrick:
	{
		Datas.Name: &"Stone brick",
		Datas.Type: Types.StoneBrick,
	},
	Types.Salt:
	{
		Datas.Name: &"Salt",
		Datas.Type: Types.Salt,
	},
	Types.IronOre:
	{
		Datas.Name: &"Iron ore",
		Datas.Type: Types.IronOre,
	},
	Types.IronIngots:
	{
		Datas.Name: &"Iron ingots",
		Datas.Type: Types.IronIngots,
	},
	Types.Charcoal:
	{
		Datas.Name: &"Charcoal",
		Datas.Type: Types.Charcoal,
	},
	# Level 4
	Types.Honey:
	{
		Datas.Name: &"Honey",
		Datas.Type: Types.Honey,
	},
	Types.Grapes:
	{
		Datas.Name: &"Grapes",
		Datas.Type: Types.Grapes,
	},
	Types.Tobacco:
	{
		Datas.Name: &"Tobacco",
		Datas.Type: Types.Tobacco,
	},
	Types.Cigars:
	{
		Datas.Name: &"Cigars",
		Datas.Type: Types.Cigars,
	},
	Types.Cocoa:
	{
		Datas.Name: &"Cocoa",
		Datas.Type: Types.Cocoa,
	},
	Types.Confections:
	{
		Datas.Name: &"Confections",
		Datas.Type: Types.Confections,
	},
	Types.Spices:
	{
		Datas.Name: &"Spices",
		Datas.Type: Types.Spices,
	},
	Types.Condiments:
	{
		Datas.Name: &"Condiments",
		Datas.Type: Types.Condiments,
	},
	Types.MedicinalHerbs:
	{
		Datas.Name: &"Medicinal herbs",
		Datas.Type: Types.MedicinalHerbs,
	},
}

static func get_resource_icon(resource_type: Types) -> Texture2D:
	return Icons.get(resource_type)

# warning: conflict with get_name
static func get_resource_name(resource_type: Types) -> StringName:
	if not datas.has(resource_type):
		push_warning('resource of id "%d" was not found ' % resource_type)
		for enum_name in Types:
			var enum_value: int = Types[enum_name]
			print("resource %s = %d" % [enum_name, enum_value])
		return StringName()
	return datas[resource_type][Datas.Name]

enum LevelTypes { Gathered, TransformedOnce, TransformedTwice }

const Levels = {
	# Gathered
	Types.Wood: LevelTypes.Gathered,
	Types.GameMeat: LevelTypes.Gathered,
	Types.Fish: LevelTypes.Gathered,
	Types.Stone: LevelTypes.Gathered,
	Types.Clay: LevelTypes.Gathered,
	Types.Potato: LevelTypes.Gathered,
	Types.Wool: LevelTypes.Gathered,
	Types.Wheat: LevelTypes.Gathered,
	Types.Tomato: LevelTypes.Gathered,
	# Transformed once
	Types.Pig: LevelTypes.TransformedOnce,
	Types.Plank: LevelTypes.TransformedOnce,
	Types.StoneBrick: LevelTypes.TransformedOnce,
	Types.ClayBrick: LevelTypes.TransformedOnce,
	Types.Flour: LevelTypes.TransformedOnce,
	# Transformed twice
	Types.Textile: LevelTypes.TransformedTwice,
	Types.Meat: LevelTypes.TransformedTwice,
	Types.Bread: LevelTypes.TransformedTwice,
}

static func get_resource_level(resource_type: Types) -> LevelTypes:
	if not datas.has(resource_type):
		push_error('resource of id "%d" was not found ' % resource_type)
		return LevelTypes.Gathered
	return Levels[resource_type]
	
const Foods = [
	Types.GameMeat,
	Types.Fish,
	Types.Potato,
	Types.Meat,
	Types.Bread,
]

static func is_food(resource_type: Types) -> bool:
	return Foods.has(resource_type)

static func add_cost_to_rich_text_label(
	rtl: RichTextLabel,
	# type, cost, has_it
	building_cost: Array,
	use_green_orange: bool = false
):
	for i in range(building_cost.size()):
		var cost = building_cost[i]

		if i > 0:
			rtl.add_text(" / ")
		
		var color_str = ""
		if use_green_orange:
			color_str = "green"
			if cost[1] < 0:
				color_str = "Peru"
		
		if cost[2] == false:
			rtl.append_text("[color=red]" + \
				str(cost[1]) + "[/color] ")
		else:
			if color_str.is_empty():
				rtl.add_text(str(cost[1]) + " ")
			else:
				rtl.append_text("[color=" + color_str + "]" + \
					Helper.get_string_from_signed_int(cost[1]) + "[/color] ")
		rtl.add_image(Resources.Icons[cost[0]], 20)
	
static func add_cost_to_rich_text_label2(
	rtl: RichTextLabel,
	# type, cost, has_it
	building_cost: Array[CostAndAvailability],
	use_green_orange: bool = false
):
	for i in range(building_cost.size()):
		var cost: CostAndAvailability = building_cost[i]

		if i > 0:
			rtl.add_text(" / ")
		
		var color_str = ""
		if use_green_orange:
			color_str = "green"
			if cost.cost < 0:
				color_str = "Peru"
		
		if cost.has_enough == false:
			rtl.append_text("[color=red]" + \
				str(cost.cost) + "[/color] ")
		else:
			if color_str.is_empty():
				rtl.add_text(str(cost.cost) + " ")
			else:
				rtl.append_text("[color=" + color_str + "]" + \
					Helper.get_string_from_signed_int(cost.cost) + "[/color] ")
		rtl.add_image(Resources.Icons[cost.resource_id], 20)
	
