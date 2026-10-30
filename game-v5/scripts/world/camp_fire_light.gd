extends OmniLight3D
var elapsed := 0.0
func _process(delta: float) -> void:
 elapsed += delta
 light_energy = 0.7 + 0.12*sin(elapsed*9.1) + 0.05*sin(elapsed*17.3)
