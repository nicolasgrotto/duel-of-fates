class_name MusicData
extends Resource

@export var base: AudioStream
@export var percussion: AudioStream
@export var tension: AudioStream
@export_range(0.5, 2.0) var pitch: float = 1.0
@export var climax: AudioStream
