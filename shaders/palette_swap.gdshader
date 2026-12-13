shader_type canvas_item;
// Swaps exact palette colours, used to recolour Tiny 16 characters
// (a change to the original art, noted in CREDITS.md).

const int MAX_COLORS = 8;
uniform int count = 0;
uniform vec4 from_colors[MAX_COLORS] : source_color;
uniform vec4 to_colors[MAX_COLORS] : source_color;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	for (int i = 0; i < MAX_COLORS; i++) {
		if (i < count && distance(c.rgb, from_colors[i].rgb) < 0.02) {
			c.rgb = to_colors[i].rgb;
		}
	}
	COLOR = c * COLOR;
}
