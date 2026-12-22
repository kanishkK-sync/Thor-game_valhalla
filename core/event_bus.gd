class_name GameEventBus
extends Node
## Publishes shared gameplay events for combat, weather, audio, and UI.

signal storm_charge_changed(value: float)
signal weapon_mode_swapped(mode: StringName)
signal heavy_impact_landed(position: Vector3, intensity: float)
signal wave_changed(wave: int, remaining: int)
signal hammer_caught()
signal axe_swung()
signal damage_popup(point: Vector3, amount: int, attack: StringName, broken: bool)
signal distant_thunder(strength: float)
signal invader_defeated(role: StringName)
signal wave_cleared(wave: int)
signal relay_liberated
signal hero_health_changed(value: float)
