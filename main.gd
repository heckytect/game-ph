extends Node2D
enum State { TITLE, CARD, PLAY, WIN }

const Levels := preload("res://levels.gd")
const Level := preload("res://level.gd")
const Sfx := preload("res://sfx.gd")
const Hud := preload("res://hud.gd")
const Backdrop := preload("res://backdrop.gd")
const SAVE := "user://best.cfg"

var state := State.TITLE
var index := 0
var level: Level
var coins := 0
var time := 0.0
var best := 0.0
var new_best := false
var sfx := Sfx.new()
var backdrop := Backdrop.new()

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	add_child(sfx)
	var back := CanvasLayer.new()
	back.layer = -10
	back.add_child(backdrop)
	add_child(back)
	var front := CanvasLayer.new()
	front.layer = 10
	var hud := Hud.new()
	hud.main = self
	front.add_child(hud)
	add_child(front)
	var cfg := ConfigFile.new()
	if cfg.load(SAVE) == OK:
		best = float(cfg.get_value("best", "time", 0.0))
	load_level(0)

func load_level(i: int) -> void:
	if level:
		level.queue_free()
	index = i
	level = Level.new()
	level.process_mode = PROCESS_MODE_PAUSABLE
	level.setup(Levels.ALL[i], i)
	level.finished.connect(_on_finished)
	level.sound.connect(sfx.play)
	level.coins_changed.connect(func(d: int): coins = maxi(0, coins + d))
	add_child(level)
	level.camera.make_current()
	backdrop.theme = i
	sfx.music.pitch_scale = [1.0, 0.9, 0.7][i]
	get_tree().paused = true

func _on_finished() -> void:
	sfx.play("win")
	if index + 1 < Levels.ALL.size():
		state = State.CARD
		load_level.call_deferred(index + 1)
		return
	state = State.WIN
	new_best = best <= 0 or time < best
	if new_best:
		best = time
		var cfg := ConfigFile.new()
		cfg.set_value("best", "time", best)
		cfg.save(SAVE)
	get_tree().paused = true

func _physics_process(delta: float) -> void:
	backdrop.scroll = level.camera.get_screen_center_position().x - 480
	if Input.is_action_just_pressed("mute"):
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
	if state == State.PLAY:
		if Input.is_action_just_pressed("pause"):
			get_tree().paused = not get_tree().paused
		if not get_tree().paused:
			time += delta
	elif Input.is_action_just_pressed("jump"):
		match state:
			State.TITLE:
				state = State.CARD
			State.CARD:
				state = State.PLAY
				get_tree().paused = false
			State.WIN:
				coins = 0
				time = 0.0
				state = State.TITLE
				load_level(0)
