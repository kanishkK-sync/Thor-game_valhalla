class_name StormManager
extends Node
## Owns energy and drives bounded sky, directional, and ambient lightning pulses.
const BASE_REGEN := 0.025

func regen_multiplier() -> float:
	return 1.0 + 0.25 * get_tree().get_node_count_in_group("liberated")

var charge: float = 0.5
var sky_material: ShaderMaterial
var environment: Environment
var sun: DirectionalLight3D
var flash: float = 0.0
var next_flash: float = 4.0
var thunder_delay: float = -1.0
var facade_pulse: float = 0.0

func _ready() -> void:
	EventBus.storm_charge_changed.connect(_charge_changed)
	EventBus.heavy_impact_landed.connect(_impact)
	EventBus.storm_charge_changed.emit(charge)

func bind_weather(weather: Environment, light: DirectionalLight3D) -> void:
	environment = weather
	sun = light
	sky_material = weather.sky.sky_material as ShaderMaterial
	_charge_changed(charge)

func add_charge(amount: float) -> void:
	EventBus.storm_charge_changed.emit(clampf(charge + amount, 0.0, 1.0))

func reset_weather() -> void:
	flash = 0.0
	next_flash = 4.0
	thunder_delay = -1.0
	facade_pulse = 0.0
	add_charge(1.0)
	if sky_material:
		sky_material.set_shader_parameter("lightning_flash",0.0)

func _charge_changed(value: float) -> void:
	charge = clampf(value, 0.0, 1.0)
	if sky_material:
		sky_material.set_shader_parameter("storm_charge", charge)

func _impact(_point: Vector3, intensity: float) -> void:
	flash = maxf(flash, intensity * 1.4)

func _process(delta: float) -> void:
	if environment == null:
		return
	if charge < 1.0:
		add_charge(delta * BASE_REGEN * regen_multiplier())
	next_flash -= delta
	if next_flash <= 0:
		flash = randf_range(0.5, 1.2)
		sky_material.set_shader_parameter("lightning_direction",Vector3(randf_range(-1,1),0.2,-1).normalized())
		thunder_delay = randf_range(0.6,1.4)
		next_flash = randf_range(5.0, 10.0) * (1.0 - charge * 0.5)
	if thunder_delay >= 0:
		thunder_delay -= delta
		if thunder_delay < 0:
			facade_pulse = 0.45
			EventBus.distant_thunder.emit(0.8)
	facade_pulse = move_toward(facade_pulse,0.0,delta*1.8)
	flash = move_toward(flash, 0.0, delta * 4.5)
	sky_material.set_shader_parameter("lightning_flash", flash)
	sun.light_energy = lerpf(1.25, 0.9, charge) + flash * 0.85 + facade_pulse
	environment.ambient_light_energy = lerpf(0.5, 0.35, charge) + flash * 0.1 + facade_pulse * 0.12
