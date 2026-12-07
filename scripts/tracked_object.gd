class_name TrackedObject
var orbital_body : OrbitalBody
var orbital_body_ui : OrbitalObjectUI

func update_text(player_ship : OrbitalBody):
	var label = orbital_body_ui.info_label
	var rel_distance_px = player_ship.calc_distance_px(self.orbital_body)
	var rel_speed_px = player_ship.calc_relative_speed_px(self.orbital_body)
	var draw_distance_clr = GLOBAL.DOCK_GOOD_COLOR if GLOBAL.between(rel_distance_px, 0, GLOBAL.DOCK_DISTANCE_MAX_PX) else GLOBAL.DOCK_BAD_COLOR
	var draw_speed_clr = GLOBAL.DOCK_GOOD_COLOR if GLOBAL.between(rel_speed_px, 0, GLOBAL.DOCK_REL_SPEED_MAX_PX) else GLOBAL.DOCK_BAD_COLOR
	label.clear()
	label.add_text("Dist: ")
	label.push_color(draw_distance_clr)
	label.add_text("%02d" % [player_ship.calc_distance_km(orbital_body)])
	label.pop()
	label.add_text(" km\n")
	
	label.add_text("Rel: ")
	label.push_color(draw_speed_clr)
	label.add_text("%02d" % [player_ship.calc_relative_speed_km(orbital_body)])
	label.pop()
	label.add_text(" km/s\n")
	
	label.add_text("CS: ")
	label.add_text("%02d" % [player_ship.calc_closing_speed_km(orbital_body)])
	label.add_text(" km/s\n")

func _init(new_orbital_body : OrbitalBody, new_orbital_body_ui : OrbitalObjectUI) -> void:
	self.orbital_body = new_orbital_body
	self.orbital_body_ui = new_orbital_body_ui
