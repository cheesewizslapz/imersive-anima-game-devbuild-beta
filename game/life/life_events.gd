class_name LifeEvents
extends RefCounted
## One shared message line between life pieces that don't know about each other (Claude, Oct 11, 2026).
## Listen:  LifeEvents.bus().happened.connect(_on_life_event)
## Send:    LifeEvents.send(&"home", self, {"door": self})
##
## Events used by the life pieces (add your own freely):
##   &"home"       the player came in through a door trigger (data: "door" = the trigger)
##   &"spoke"      any trigger said a line (data: "kind", "text", "pool") - hook voice blips here
##   &"celebrate"  the terminal played its celebration (data: "terminal")
##   &"bump"       a cleaner bot bonked into something (data: "bot")
##   &"night"      night life woke up (data: "on" = true/false)

signal happened(what: StringName, source: Node, data: Dictionary)

static var _bus: LifeEvents = null


static func bus() -> LifeEvents:
	if _bus == null:
		_bus = LifeEvents.new()
	return _bus


static func send(what: StringName, source: Node, data: Dictionary = {}) -> void:
	bus().happened.emit(what, source, data)
