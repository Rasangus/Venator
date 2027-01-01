shader_type spatial;
// Rio em pixel art: faixas de onda que correm, brilhos da lua que piscam e espuma nos pilares.
// Tudo é desenhado pela posição no mundo, em quadradinhos do tamanho do pixel da imagem.
render_mode unshaded, shadows_disabled;

uniform vec3 deep : source_color = vec3(0.137, 0.165, 0.259);
uniform vec3 wave : source_color = vec3(0.212, 0.259, 0.361);
uniform vec3 crest : source_color = vec3(0.322, 0.384, 0.478);
uniform vec3 foam : source_color = vec3(0.651, 0.706, 0.733);
// Metros por segundo, no eixo X.
uniform float flow = 1.1;
uniform float pixel = 0.09;
// Quadros de animação por segundo.
uniform float frames = 9.0;
// Pilares: um a cada pier_step metros em Z, a partir de pier_start. X vai até a ponta; 0 = sem pilares.
uniform vec2 pier_half = vec2(0.0);
uniform float pier_start = 0.0;
uniform float pier_step = 18.0;
// Queda na água: X, Z e idade em segundos. Negativa = nenhuma.
uniform vec3 splash = vec3(0.0, 0.0, -1.0);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	float t = floor(TIME * frames) / frames;
	vec2 p = (floor(world_pos.xz / pixel) + 0.5) * pixel;
	float down = p.x - flow * t;

	// Massas de água mais claras, largas e lentas.
	float swell = noise(vec2(down * 0.12, p.y * 0.3)) * 0.6 + noise(vec2(down * 0.3 + t * 0.15, p.y * 0.7 - t * 0.1)) * 0.4;
	vec3 color = swell > 0.56 ? wave : deep;
	// Cristas finas: linhas de nível de um ruído comprido no sentido da corrente.
	float ridge = noise(vec2(down * 0.45, p.y * 1.5 + sin(t * 0.8 + p.x * 0.3) * 0.25));
	float line = abs(ridge - 0.5);
	if (line < 0.035 && swell > 0.4) {
		color = swell > 0.62 ? crest : wave;
	}
	// Brilhos curtos, que acendem e apagam.
	vec2 cell = floor(vec2(down / 0.72, p.y / 0.18));
	if (hash(cell + floor(t * 1.5)) > 0.9965 && swell > 0.5) {
		color = foam;
	}

	if (pier_half.x > 0.0) {
		float z = p.y - pier_start;
		z -= pier_step * round(z / pier_step);
		// O pilar termina em ponta, a 45 graus.
		float away = max(abs(z) - pier_half.y, (abs(p.x) + abs(z) - pier_half.x) * 0.707);
		// Anel colado ao pilar e rastro do lado para onde a água corre.
		float ragged = noise(vec2(p.x * 1.6 - t * 1.8, p.y * 2.4)) * 0.5;
		float trail = p.x > 0.0 ? 1.0 : 0.0;
		float tail = (p.x - pier_half.x) * 0.16;
		if (away < 0.05 + ragged * 0.45) {
			color = foam;
		} else if (trail > 0.0 && tail < 1.0 && abs(z) < pier_half.y * (1.1 - tail) && ragged > 0.3 + tail * 0.12) {
			color = crest;
		}
	}
	if (splash.z >= 0.0) {
		float ring = length(p - splash.xy);
		for (int i = 0; i < 3; i++) {
			float age = splash.z - float(i) * 0.35;
			if (age > 0.0 && abs(ring - age * 1.5) < 0.1 && age < 2.2) {
				color = age < 1.1 ? foam : crest;
			}
		}
	}
	ALBEDO = color;
}
