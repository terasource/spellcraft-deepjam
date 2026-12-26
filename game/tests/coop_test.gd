extends "res://tests/network_movement_test.gd"


func _exercise(players: Node) -> void:
	var probe := preload("res://tests/coop_probe.gd").new()
	main.add_child(probe)
	probe.is_client = is_client
	probe.main = main
	await probe.exercise(players)
	failures += probe.failures
