
/// @function scrEditorAssetBrowserHandleBuild()
/// @description Обрабатывает интерфейс вкладки BUILD.

function scrEditorAssetBrowserHandleBuild(
    _browser,
    _mouse_x,
    _mouse_y,
    _left_pressed,
    _left_down,
    _left_released,
    _middle_pressed,
    _middle_down,
    _middle_released,
    _wheel
)
{
    // === ВЫБОР ИНСТРУМЕНТА ===

    if (build_type == "TILES")
    {
        var _workspace = instance_find(objEditorWorkspace, 0);

        if (_workspace != noone)
        {
            var _tool_size = 22;
            var _tool_gap = 5;
            var _tool_x = window_x + 12;
            var _tool_y = window_y + header_height + tabs_height + 8;

            var _pencil_x = _tool_x;
            var _rectangle_x = _pencil_x + _tool_size + _tool_gap;

            // === НАВЕДЕНИЕ ДЛЯ ПОДСКАЗОК ===
			var _flip_x = _rectangle_x + _tool_size + 24;
			var _mirror_x = _flip_x + _tool_size + _tool_gap;
			var _rotate_x = _mirror_x + _tool_size + _tool_gap;
			var _reset_x = _rotate_x + _tool_size + 14;

			var _new_tooltip_target = "";

			if (point_in_rectangle(
			    _mouse_x, _mouse_y,
			    _pencil_x, _tool_y,
			    _pencil_x + _tool_size, _tool_y + _tool_size
			))
			{
			    _new_tooltip_target = "PENCIL";
			}
			else if (point_in_rectangle(
			    _mouse_x, _mouse_y,
			    _rectangle_x, _tool_y,
			    _rectangle_x + _tool_size, _tool_y + _tool_size
			))
			{
			    _new_tooltip_target = "RECTANGLE";
			}
			else if (point_in_rectangle(
			    _mouse_x, _mouse_y,
			    _flip_x, _tool_y,
			    _flip_x + _tool_size, _tool_y + _tool_size
			))
			{
			    _new_tooltip_target = "FLIP";
			}
			else if (point_in_rectangle(
			    _mouse_x, _mouse_y,
			    _mirror_x, _tool_y,
			    _mirror_x + _tool_size, _tool_y + _tool_size
			))
			{
			    _new_tooltip_target = "MIRROR";
			}
			else if (point_in_rectangle(
			    _mouse_x, _mouse_y,
			    _rotate_x, _tool_y,
			    _rotate_x + _tool_size, _tool_y + _tool_size
			))
			{
			    _new_tooltip_target = "ROTATE";
			}
			else if (point_in_rectangle(
			    _mouse_x, _mouse_y,
			    _reset_x, _tool_y,
			    _reset_x + _tool_size, _tool_y + _tool_size
			))
			{
			    _new_tooltip_target = "RESET";
			}

			if (_new_tooltip_target != tooltip_target)
			{
			    tooltip_target = _new_tooltip_target;
			    tooltip_timer = 0;
			    tooltip_alpha = 0;
			}
			else if (tooltip_target != "")
			{
			    tooltip_timer = min(tooltip_timer + 1, tooltip_delay);

			    if (tooltip_timer >= tooltip_delay)
			        tooltip_alpha = min(tooltip_alpha + 0.09, 1);
			}
			else
			{
			    tooltip_alpha = max(tooltip_alpha - 0.09, 0);
			}

            // === ВЫБОР МЫШЬЮ ===

            if (_left_pressed)
            {
                if (point_in_rectangle(
                    _mouse_x, _mouse_y,
                    _pencil_x, _tool_y,
                    _pencil_x + _tool_size, _tool_y + _tool_size
                ))
                {
                    _workspace.active_tool = "PENCIL";
                }
                else if (point_in_rectangle(
                    _mouse_x, _mouse_y,
                    _rectangle_x, _tool_y,
                    _rectangle_x + _tool_size, _tool_y + _tool_size
                ))
                {
                    _workspace.active_tool = "RECTANGLE";
                }
            }

            // === ВЫБОР КЛАВИШАМИ ===

            if (keyboard_check_pressed(ord("D")))
                _workspace.active_tool = "PENCIL";

            if (keyboard_check_pressed(ord("R")))
                _workspace.active_tool = "RECTANGLE";
        }
    }

    var _margin = 12;
    var _content_top = window_y + header_height + tabs_height;
	
	// === ТРАНСФОРМАЦИИ ТАЙЛА ===

	scrEditorAssetBrowserHandleTileTransforms(
	    _mouse_x,
	    _mouse_y,
	    _left_pressed
	);

    // === TYPE (TILES / WALLS) ===

    var _type_y = _content_top + 8;
    var _button_w = 58;
    var _button_h = 22;

    var _tiles_x = window_x + window_width - _button_w * 2 - 20;
    var _walls_x = window_x + window_width - _button_w - _margin;

    if (_left_pressed
    && _mouse_y >= _type_y && _mouse_y <= _type_y + _button_h)
    {
        if (_mouse_x >= _tiles_x && _mouse_x <= _tiles_x + _button_w)
        {
            build_type = "TILES";
            tileset_dropdown_open = false;
        }
        else if (_mouse_x >= _walls_x && _mouse_x <= _walls_x + _button_w)
        {
            build_type = "WALLS";
            tileset_dropdown_open = false;
            tileset_pan_dragging = false;
        }
    }

    // === TILESET ===

    scrEditorAssetBrowserHandleTileset(
        _browser,
        _mouse_x,
        _mouse_y,
        _left_pressed,
        _middle_pressed,
        _middle_down,
        _middle_released,
        _wheel
    );

    // === TILE LAYERS ===

    scrEditorAssetBrowserHandleLayers(
        _browser,
        _mouse_x,
        _mouse_y,
        _left_pressed,
        _left_down,
        _left_released,
        _wheel
    );
}
