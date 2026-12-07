extends Resource
class_name CPUProfile

@export_range(0.1, 2.0, 0.05) var reaction_time: float = 0.4
@export_range(0.0, 1.0, 0.05) var aggression: float = 0.6
@export_range(0.0, 1.0, 0.05) var jump_chance: float = 0.15
@export_range(0.0, 1.0, 0.05) var retreat_chance: float = 0.2
