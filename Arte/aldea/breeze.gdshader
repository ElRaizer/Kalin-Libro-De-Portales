shader_type canvas_item;

uniform float seconds = 0.0;
uniform bool current = false;
uniform float strength = 1.0;

void vertex() {
	if (current) {
		float wave = seconds * 1.1 + VERTEX.y * 0.024 + VERTEX.x * 0.008;
		VERTEX.y += strength * (8.0 * sin(wave) + 2.0 * sin(wave * 2.1));
		VERTEX.x += strength * 4.0 * cos(wave);
		COLOR.a *= 0.78 + 0.22 * cos(wave);
	} else {
		float phase = MODEL_MATRIX[3].x * 0.008 + MODEL_MATRIX[3].y * 0.003;
		float gust = sin(seconds * 1.35 + phase) + 0.32 * sin(seconds * 2.4 + phase);
		VERTEX.x += strength * (1.0 - UV.y) * gust * 5.0;
	}
}
