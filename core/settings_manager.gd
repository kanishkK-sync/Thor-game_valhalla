extends Node
## Global preferences. The arena binds its live renderer when it enters the tree.
signal changed

const SETTINGS_FILE := "user://valhalla_settings.cfg"
const PRESETS := ["High", "Balanced", "Performance"]
const DISPLAY := {
	"window":["Launch default","1280 × 720 window","1600 × 900 window","1920 × 1080 window","Borderless fullscreen"],
	"scale":["Preset","75%","90%","100%"],
	"shadows":["Preset","Short","Extended"],
	"reflections":["Preset","Sky only","Screen space"],
	"effects":["Preset","Light","Full"],
	"texture_filter":["Anisotropic","Trilinear"]
}
const DEFAULTS := {
	"graphics_preset": 1, "sensitivity": 1.0, "invert_y": false,
	"ambience": 1.0, "master": 1.0, "sfx": 1.0, "music": 1.0,
	"fov":75.0, "shake":1.0, "window":0, "scale":0, "shadows":0,
	"reflections":0, "effects":0, "texture_filter":0, "ultra":false
}
const BUS_GAINS := {"Master": -1.5, "SFX": -5.0, "Ambience": -11.0, "Music": -12.0}

var values := DEFAULTS.duplicate()
var settings_path := SETTINGS_FILE

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	values = DEFAULTS.duplicate()
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		for key: String in DEFAULTS:
			values[key] = _validated(key, config.get_value("preferences",key,DEFAULTS[key]))
	_apply_audio()
	changed.emit()

func set_preference(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	var validated: Variant = _validated(key,value)
	if values[key] == validated:
		return
	values[key] = validated
	_apply_audio()
	changed.emit()

func save_settings() -> Error:
	var config := ConfigFile.new()
	for key: String in values:
		config.set_value("preferences",key,values[key])
	var target := ProjectSettings.globalize_path(settings_path)
	var staged := "%s.%d.pending" % [target,OS.get_process_id()]
	var error := config.save(staged)
	if error != OK:
		return error
	error = DirAccess.rename_absolute(staged,target)
	if error != OK:
		DirAccess.remove_absolute(staged)
	return error

func apply_graphics(viewport: Viewport, environment: Environment, sun: DirectionalLight3D) -> void:
	var preset: int = values.graphics_preset
	viewport.msaa_3d = Viewport.MSAA_2X if preset == 0 else Viewport.MSAA_DISABLED
	viewport.use_taa = true
	viewport.scaling_3d_scale = [1.0, 0.9, 0.75][preset]
	environment.ssao_enabled = preset < 2
	environment.ssao_intensity = 0.90 if preset == 0 else 0.73
	environment.ssr_enabled = preset < 2
	environment.ssr_max_steps = 48 if preset == 0 else 24
	environment.volumetric_fog_enabled = preset < 2
	sun.directional_shadow_max_distance = [80.0, 62.0, 43.0][preset]

func _validated(key: String, value: Variant) -> Variant:
	if DISPLAY.has(key):
		return value if value is int and value>=0 and value<DISPLAY[key].size() else DEFAULTS[key]
	match key:
		"graphics_preset":
			return value if value is int and value >= 0 and value < PRESETS.size() else DEFAULTS[key]
		"invert_y","ultra":
			return value if value is bool else DEFAULTS[key]
		"fov":
			if (value is float or value is int) and is_finite(float(value)):
				return clampf(float(value),60,90)
			return DEFAULTS[key]
		_:
			if (value is float or value is int) and is_finite(float(value)):
				return clampf(float(value),0.25,3.0) if key == "sensitivity" else clampf(float(value),0.0,1.0)
			return DEFAULTS[key]

func _apply_audio() -> void:
	for bus: String in BUS_GAINS:
		var gain: float = values.get(bus.to_lower(),1.0)
		var index := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(gain,0.0001)) + BUS_GAINS[bus])
