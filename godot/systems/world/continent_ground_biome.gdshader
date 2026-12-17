shader_type canvas_item;
// Tekstur rumput & jalan tanah 8 bioma alami sejati (continent_biome_grass.png & continent_biome_roads.png).
// Mengganti piksel rumput hijau, rawa, dan jalan tanah di GroundTerrain dengan ubin 16x16 asli tiap bioma,
// serta menyelaraskan tepi bergerigi GroundEdge (rumput ke jalan/sungai/pantai & tepi tanah jalan) tanpa
// mengganggu air, pasir pantai, jembatan papan, atau bunga berwarna.
// Transisi antarbioma & batas pemukiman memakai dithering pixel-art Bayer 4x4 (0 seam, 0 blur).

uniform sampler2D biome_map : filter_nearest, repeat_disable;
uniform sampler2D biome_grass_atlas : filter_nearest, repeat_disable;
uniform sampler2D biome_road_atlas : filter_nearest, repeat_disable;
uniform highp vec2 chunk_origin = vec2(0.0, 0.0);
uniform bool is_edge_layer = false;

varying highp vec2 v_local_pos;

void vertex() {
	v_local_pos = VERTEX;
}

float bayer4(highp ivec2 p) {
	highp int x = p.x & 3;
	highp int y = p.y & 3;
	int idx = int(y * 4 + x);
	const float M[16] = float[16](
		0.0, 8.0, 2.0, 10.0,
		12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0,
		15.0, 7.0, 13.0, 5.0
	);
	return (M[idx] + 0.5) / 16.0;
}

int tile_variation(highp ivec2 t) {
	highp uint ux = uint(t.x + 131072);
	highp uint uy = uint(t.y + 131072);
	highp uint h = ux * 374761393u + uy * 668265263u;
	h = (h ^ (h >> 13u)) * 1274126177u;
	return int((h ^ (h >> 16u)) & 3u);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.01) {
		COLOR = tex;
	} else {
		vec3 c = tex.rgb;
		// Mask piksel rumput/rawa hijau (G dominan atas R & jauh di atas B)
		bool is_grass = is_edge_layer
			? ((c.g > c.r + 0.055) && (c.g > c.b + 0.135))
			: ((c.g > c.r + 0.040) && (c.g > c.b + 0.095));
		// Mask piksel jalan tanah cokelat hangat lumina_tileset.png (bukan pasir terang R>=0.86, bukan air B>G)
		bool is_dirt = (!is_grass) && (c.r > c.g + 0.040) && (c.g > c.b + 0.040) && (c.r < 0.86);

		if (is_grass || is_dirt) {
			highp vec2 world_px = floor(chunk_origin + v_local_pos);
			highp ivec2 wp = ivec2(world_px);

			// Cek data sel aktual di bawah piksel ini (channel R = bioma dasar tile, B = flag jalan tanah).
			highp ivec2 exact_cell = clamp(ivec2(floor(v_local_pos / 16.0)) + ivec2(1), ivec2(1), ivec2(32));
			highp vec2 exact_uv = (vec2(exact_cell) + vec2(0.5)) / 34.0;
			vec4 exact_data = texture(biome_map, exact_uv);
			int exact_biome = clamp(int(floor(exact_data.r * 8.0)), 0, 7);
			bool allow_road = is_dirt && (exact_data.b > 0.5);

			if (!is_grass && !allow_road) {
				COLOR = tex;
			} else {
				// Posisi kontinu dalam grid 34x34 texel pusat tile (indeks 1..32 = tile chunk 0..31; 0 & 33 = tetangga).
				highp vec2 map_pos = (v_local_pos / 16.0) + vec2(0.5);
				highp ivec2 p0 = clamp(ivec2(floor(map_pos)), ivec2(0), ivec2(32));
				highp vec2 f = clamp(map_pos - vec2(p0), vec2(0.0), vec2(1.0));

				// Dithering pixel-art 4-sudut Bayer 4x4 agar batas antarbioma organik & bebas kotak 16x16.
				float bx = bayer4(wp);
				float by = bayer4(wp + ivec2(2, 1));
				highp ivec2 picked = clamp(p0 + ivec2(f.x > bx ? 1 : 0, f.y > by ? 1 : 0), ivec2(0), ivec2(33));
				highp vec2 picked_uv = (vec2(picked) + vec2(0.5)) / 34.0;
				vec4 cell_data = texture(biome_map, picked_uv);

				int raw_biome_idx = clamp(int(floor(cell_data.r * 8.0)), 0, 7);
				int biome_idx = raw_biome_idx;
				float region_blend = cell_data.g;
				// Luruhkan ke rumput/jalan desa asli (biome 0) di sekitar perbatasan pemukiman non-rawa.
				if (region_blend < bayer4(wp + ivec2(1, 3))) {
					biome_idx = 0;
				}

				// Bila ubin dasar GroundTerrain adalah rawa (exact_biome == 7), jangan kembalikan
				// tex mentah (ubin lumpur rawa) saat luruh ke biome 0; sampel baris 0 (grassland asli).
				bool replace_wetland_base = is_grass && !is_edge_layer && (exact_biome == 7 || raw_biome_idx == 7);
				if (biome_idx == 0 && !replace_wetland_base) {
					COLOR = tex;
				} else {
					highp ivec2 world_tile = ivec2(floor(world_px / 16.0));
					int v = tile_variation(world_tile);
					highp vec2 w_tile_f = vec2(world_tile);
					highp vec2 tile_origin_px = w_tile_f * 16.0;
					highp vec2 local_tile_px = world_px - tile_origin_px;
					if (is_grass) {
						highp vec2 atlas_uv = (vec2(float(v) * 16.0, float(biome_idx) * 16.0) + local_tile_px + vec2(0.5)) / vec2(256.0, 128.0);
						vec3 bio_rgb = texture(biome_grass_atlas, atlas_uv).rgb;
						if (is_edge_layer) {
							float base_luma = (biome_idx == 7) ? 0.495 : 0.563;
							float px_luma = dot(c, vec3(0.299, 0.587, 0.114));
							float shade = clamp(px_luma / base_luma, 0.62, 1.22);
							COLOR = vec4(clamp(bio_rgb * shade, vec3(0.0), vec3(1.0)), tex.a);
						} else {
							COLOR = vec4(bio_rgb, tex.a);
						}
					} else {
						highp vec2 road_uv = (vec2(float(v) * 16.0, float(biome_idx) * 16.0) + local_tile_px + vec2(0.5)) / vec2(128.0, 128.0);
						vec3 road_rgb = texture(biome_road_atlas, road_uv).rgb;
						if (is_edge_layer) {
							float px_luma = dot(c, vec3(0.299, 0.587, 0.114));
							float shade = clamp(px_luma / 0.635, 0.65, 1.18);
							COLOR = vec4(clamp(road_rgb * shade, vec3(0.0), vec3(1.0)), tex.a);
						} else {
							COLOR = vec4(road_rgb, tex.a);
						}
					}
				}
			}
		} else {
			COLOR = tex;
		}
	}
}
