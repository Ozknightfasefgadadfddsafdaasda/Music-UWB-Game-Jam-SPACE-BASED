class_name TrackedObject
var orbital_body : OrbitalBody
var orbital_body_ui : OrbitalObjectUI

func update_text(player_ship : OrbitalBody):
	orbital_body_ui.info_label.text = "Dist: %02d km\nRel: %02d km/s\nCS: %02d km/s" % [player_ship.calc_distance_km(orbital_body),player_ship.calc_relative_speed_km(orbital_body),player_ship.calc_closing_speed_km(orbital_body)]

func _init(new_orbital_body : OrbitalBody, new_orbital_body_ui : OrbitalObjectUI) -> void:
	self.orbital_body = new_orbital_body
	self.orbital_body_ui = new_orbital_body_ui
