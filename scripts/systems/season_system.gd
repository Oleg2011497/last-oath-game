extends RefCounted
class_name SeasonSystem

const SEASONS := ["Весна", "Лето", "Осень", "Зима"]
const WEATHER := ["Ясно", "Дождь", "Туман", "Снег", "Гроза"]

var season_index := 0
var day := 1
var hour := 8.0
var weather := "Ясно"

func advance_time(game_hours: float) -> void:
	hour += game_hours
	while hour >= 24.0:
		hour -= 24.0
		day += 1
		if day > 30:
			day = 1
			season_index = (season_index + 1) % SEASONS.size()

func get_season() -> String:
	return SEASONS[season_index]

func is_night() -> bool:
	return hour < 6.0 or hour >= 20.0

func roll_weather() -> String:
	weather = WEATHER.pick_random()
	return weather
