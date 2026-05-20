extends Node3D

# Make sure this path is correct for your project!
const CHUNK_SCENE = preload("res://scenes/world/TrackChunk.tscn")

var active_chunks: Array[Node3D] = []
var spawn_z := 0.0
const CHUNK_LENGTH := 20.0
const CHUNKS_AHEAD := 10  # How many chunks to keep in front of the player

@onready var player = $"../Player"

func _ready():
	# Initial spawn
	for i in CHUNKS_AHEAD:
		spawn_chunk()

func _process(_delta):
	if player == null:
		return
		
	# Spawn new chunks as the player moves forward (+Z)
	if player.global_position.z + (CHUNKS_AHEAD * CHUNK_LENGTH) > spawn_z:
		spawn_chunk()
	
	# CLEANUP: Only remove chunks if they are VERY far behind (5 chunks away)
	# This prevents the "resetting" glitch when moving backward slightly.
	for chunk in active_chunks:
		if chunk.global_position.z < player.global_position.z - (CHUNK_LENGTH * 5):
			active_chunks.erase(chunk)
			chunk.queue_free()
			break

func spawn_chunk():
	var chunk = CHUNK_SCENE.instantiate()
	add_child(chunk)
	chunk.global_position.z = spawn_z
	spawn_z += CHUNK_LENGTH
	active_chunks.append(chunk)
