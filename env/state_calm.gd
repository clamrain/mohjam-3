extends WeatherState

@export var init_weather: WeatherEvent

func _ready() -> void:
	super._ready()
	events.append(init_weather)
	init_weather.has_finished.connect(_on_init_weather_finished)

func _on_init_weather_finished():
	events.erase.bind(init_weather).call_deferred()
