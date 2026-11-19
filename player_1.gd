extends CharacterBody3D

@export var speed = 5.0
@export var jump_vel: float = 4.5
@export var sensitivity: float = 0.002

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var head: 
