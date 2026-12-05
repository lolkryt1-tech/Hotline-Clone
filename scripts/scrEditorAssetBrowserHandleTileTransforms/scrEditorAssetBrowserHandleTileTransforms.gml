/// @function scrEditorAssetBrowserHandleTileTransforms()
/// @description Обрабатывает трансформации выбранного тайла.

function scrEditorAssetBrowserHandleTileTransforms(
    _mouse_x,
    _mouse_y,
    _left_pressed
)
{
    if (build_type != "TILES") return;

    // === КООРДИНАТЫ КНОПОК ===

    var _tool_size = 22;
    var _tool_gap = 5;
    var _tool_x = window_x + 12;
    var _tool_y = window_y + header_height + tabs_height + 8;

    var _rectangle_x = _tool_x + _tool_size + _tool_gap;

    var _flip_x = _rectangle_x + _tool_size + 24;
    var _mirror_x = _flip_x + _tool_size + _tool_gap;
    var _rotate_x = _mirror_x + _tool_size + _tool_gap;
	var _reset_x = _rotate_x + _tool_size + 14;

    // === КЛАВИАТУРА ===

    if (keyboard_check_pressed(ord("Y")))
        tile_transform_flip = !tile_transform_flip;

    if (keyboard_check_pressed(ord("X")))
        tile_transform_mirror = !tile_transform_mirror;

    if (keyboard_check_pressed(ord("Z")))
        tile_transform_rotation = (tile_transform_rotation + 90) % 360;
		
	if (keyboard_check_pressed(ord("C")))
	{
	    tile_transform_flip = false;
	    tile_transform_mirror = false;
	    tile_transform_rotation = 0;
	}

    // === КНОПКИ ПАНЕЛИ ===

    if (_left_pressed)
    {
        if (point_in_rectangle(
            _mouse_x, _mouse_y,
            _flip_x, _tool_y,
            _flip_x + _tool_size, _tool_y + _tool_size
        ))
        {
            tile_transform_flip = !tile_transform_flip;
        }
        else if (point_in_rectangle(
            _mouse_x, _mouse_y,
            _mirror_x, _tool_y,
            _mirror_x + _tool_size, _tool_y + _tool_size
        ))
        {
            tile_transform_mirror = !tile_transform_mirror;
        }
        else if (point_in_rectangle(
            _mouse_x, _mouse_y,
            _rotate_x, _tool_y,
            _rotate_x + _tool_size, _tool_y + _tool_size
        ))
        {
            tile_transform_rotation = (tile_transform_rotation + 90) % 360;
        }
		else if (point_in_rectangle(
		    _mouse_x, _mouse_y,
		    _reset_x, _tool_y,
		    _reset_x + _tool_size, _tool_y + _tool_size
		))
		{
		    tile_transform_flip = false;
		    tile_transform_mirror = false;
		    tile_transform_rotation = 0;
		}
    }
}