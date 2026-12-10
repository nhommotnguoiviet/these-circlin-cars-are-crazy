extends Node

# queued_cars : [type, sprite]
# starting_cars : [type, sprite, progress_ratio]

var stage_1 := {
	"queued_cars": [
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[0, "res://assets/sprites/car-3.png"],
	],
	"starting_cars": [],
}

var stage_2 := {
	"queued_cars": [
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[0, "res://assets/sprites/car-3.png"],
	],
	"starting_cars": [
		[1, "res://assets/sprites/car-1.png", 0],
		[1, "res://assets/sprites/car-2.png", 0.5],
		[1, "res://assets/sprites/car-1.png", 0.75],
	],
}

var stage_3 := {
	"queued_cars": [
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[0, "res://assets/sprites/car-3.png"],
	],
	"starting_cars": [
		[1, "res://assets/sprites/car-1.png", 0],
		[1, "res://assets/sprites/car-2.png", 0.5],
		[1, "res://assets/sprites/car-1.png", 0.75],
	],
}

var stage_4 := {
	"queued_cars": [
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-1.png"],
		[1, "res://assets/sprites/car-2.png"],
		[0, "res://assets/sprites/car-3.png"],
	],
	"starting_cars": [
		[1, "res://assets/sprites/car-1.png", 0],
		[1, "res://assets/sprites/car-2.png", 0.5],
		[1, "res://assets/sprites/car-1.png", 0.75],
	],
}
