shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

void fragment() {
	COLOR.rgb = grade_treehouse(COLOR.rgb);
}
