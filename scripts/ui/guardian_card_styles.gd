extends RefCounted
## Tabela visual das categorias da carta (CARTAS_GUARDIOES §1). Só aparência, nenhuma regra.

enum Category { BRONZE, PRATA, OURO, PLATINA, ULTIMATE }

const NAMES := ["Bronze", "Prata", "Ouro", "Platina", "Ultimate"]

const TABLE := [
	{  # Bronze: amanhecer, menos saturado, sem efeitos
		"metal": Color(0.93, 0.53, 0.30), "iridescence": 0.0, "shine": 0.0,
		"saturation": 0.55, "brightness": 0.93,
		"tint_top": Color(0.86, 0.80, 0.98), "tint_bottom": Color(1.0, 0.84, 0.72),
		"fog_color": Color(0.95, 0.75, 0.70), "fog": 0.22, "stars_sky": 0.0,
		"rays": 0.0, "ray_color": Color(1.0, 0.85, 0.7),
		"holo": 0.0, "holo_colorful": 0.0, "gem": Color(0.32, 0.29, 0.27), "gem_lit": false,
		"particles": 0, "particle_colors": [],
		"pose_tint": Color(0.93, 0.89, 0.88),
	},
	{  # Prata: manhã clara, primeiros raios
		"metal": Color(0.88, 0.93, 1.0), "iridescence": 0.0, "shine": 0.18,
		"saturation": 1.0, "brightness": 1.08,
		"tint_top": Color(0.94, 0.99, 1.05), "tint_bottom": Color(1.0, 1.0, 0.96),
		"fog_color": Color(0.85, 0.95, 1.0), "fog": 0.06, "stars_sky": 0.0,
		"rays": 0.28, "ray_color": Color(1.0, 0.97, 0.85),
		"holo": 0.10, "holo_colorful": 0.0, "gem": Color(0.45, 0.80, 1.0), "gem_lit": true,
		"particles": 0, "particle_colors": [],
		"pose_tint": Color(1.0, 1.0, 1.0),
	},
	{  # Ouro: tarde dourada, raios fortes, partículas
		"metal": Color(1.0, 0.79, 0.26), "iridescence": 0.0, "shine": 0.28,
		"saturation": 1.1, "brightness": 1.06,
		"tint_top": Color(1.18, 0.94, 0.62), "tint_bottom": Color(1.10, 0.86, 0.58),
		"fog_color": Color(1.0, 0.76, 0.35), "fog": 0.16, "stars_sky": 0.0,
		"rays": 0.62, "ray_color": Color(1.0, 0.82, 0.38),
		"holo": 0.17, "holo_colorful": 0.12, "gem": Color(1.0, 0.66, 0.12), "gem_lit": true,
		"particles": 26,
		"particle_colors": [Color(1.0, 0.92, 0.45), Color(1.0, 0.70, 0.20)],
		"pose_tint": Color(1.06, 0.99, 0.90),
	},
	{  # Platina: névoa colorida (âmbar e rubi do Caramelo), holográfico forte
		"metal": Color(0.80, 0.96, 1.0), "iridescence": 0.22, "shine": 0.35,
		"saturation": 0.9, "brightness": 1.05,
		"tint_top": Color(0.90, 0.93, 1.15), "tint_bottom": Color(1.08, 0.90, 1.02),
		"fog_color": Color(1.0, 0.62, 0.52), "fog": 0.55, "stars_sky": 0.0,
		"rays": 0.45, "ray_color": Color(0.88, 0.90, 1.0),
		"holo": 0.42, "holo_colorful": 1.0, "gem": Color(1.0, 0.36, 0.40), "gem_lit": true,
		"particles": 34,
		"particle_colors": [Color(1.0, 0.65, 0.35), Color(1.0, 0.55, 0.75), Color(0.65, 0.95, 1.0)],
		"pose_tint": Color(1.02, 1.0, 1.04),
	},
	{  # Ultimate: noite mágica, aura girando, partículas coloridas
		"metal": Color(1.0, 0.84, 0.45), "iridescence": 0.7, "shine": 0.45,
		"saturation": 0.85, "brightness": 0.82,
		"tint_top": Color(0.38, 0.40, 0.95), "tint_bottom": Color(0.72, 0.52, 1.0),
		"fog_color": Color(0.55, 0.28, 0.90), "fog": 0.34, "stars_sky": 1.0,
		"rays": 0.55, "ray_color": Color(0.95, 0.78, 1.0),
		"holo": 0.40, "holo_colorful": 1.0, "gem": Color(0.85, 0.45, 1.0), "gem_lit": true,
		"particles": 60,
		"particle_colors": [
			Color(1.0, 0.85, 0.35), Color(1.0, 0.45, 0.75),
			Color(0.45, 0.85, 1.0), Color(0.65, 1.0, 0.55),
		],
		"pose_tint": Color(1.04, 0.98, 1.05),
	},
]
