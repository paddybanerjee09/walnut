extends Control
## Draws the trail between map markers in level order. Trails behind the
## furthest unlocked level are solid. Trails ahead are faint dashes.

const TRAIL := Color("#573420")
const TRAIL_SHADOW := Color("#F1DDBA")

var markers: Array[MapMarker] = []


func _draw() -> void:
	for i in range(1, markers.size()):
		var from := markers[i - 1].center()
		var to := markers[i].center()
		# Stop short of each medallion so the trail meets its rim.
		var direction := from.direction_to(to)
		from += direction * (MapMarker.RADIUS + 6.0)
		to -= direction * (MapMarker.RADIUS + 6.0)
		var open := markers[i].state != MapMarker.State.LOCKED
		var alpha := 0.9 if open else 0.45
		draw_dashed_line(from, to, Color(TRAIL_SHADOW, alpha * 0.8), 7.0, 14.0 if open else 9.0, true, true)
		draw_dashed_line(from, to, Color(TRAIL, alpha), 4.0, 14.0 if open else 9.0, true, true)
