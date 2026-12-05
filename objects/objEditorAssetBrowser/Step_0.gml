
if (!instance_exists(objLevelEditor)) exit;

var _browser = objLevelEditor.editor_ui.asset_browser;

if (!_browser.is_open)
{
    is_dragging = false;
    layers_scroll_dragging = false;
    tileset_pan_dragging = false;

    hover_tile_x = -1;
    hover_tile_y = -1;

    tooltip_target = "";
    tooltip_timer = 0;
    tooltip_alpha = 0;

    exit;
}

// === ПОЛУЧЕНИЕ ВВОДА ===

var _mouse_x = device_mouse_x_to_gui(0);
var _mouse_y = device_mouse_y_to_gui(0);

var _left_pressed = mouse_check_button_pressed(mb_left);
var _left_down = mouse_check_button(mb_left);
var _left_released = mouse_check_button_released(mb_left);

var _middle_pressed = mouse_check_button_pressed(mb_middle);
var _middle_down = mouse_check_button(mb_middle);
var _middle_released = mouse_check_button_released(mb_middle);

var _wheel = mouse_wheel_up() - mouse_wheel_down();

// === ОКНО ===

if (scrEditorAssetBrowserHandleWindow(
    _browser,
    _mouse_x,
    _mouse_y,
    _left_pressed,
    _left_down,
    _left_released
))
{
    exit;
}

// === ПЕРЕКЛЮЧЕНИЕ ВКЛАДОК ===

var _tabs_y = window_y + header_height;
var _tab_width = window_width / 5;

if (_left_pressed
&& _mouse_x >= window_x && _mouse_x <= window_x + window_width
&& _mouse_y >= _tabs_y && _mouse_y <= _tabs_y + tabs_height)
{
    var _tab_index = clamp(
        floor((_mouse_x - window_x) / _tab_width),
        0,
        4
    );

    var _tabs = ["BUILD", "FURNITURE", "ENEMY", "GAMEPLAY", "LEVEL"];

    _browser.active_tab = _tabs[_tab_index];

    tileset_dropdown_open = false;
    layers_scroll_dragging = false;
    tileset_pan_dragging = false;
}

// === BUILD ===

if (_browser.active_tab == "BUILD")
{
    scrEditorAssetBrowserHandleBuild(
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
    );
}

// === ГРАНИЦЫ ОКНА ===

var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

window_x = clamp(window_x, 0, max(_gui_w - window_width, 0));
window_y = clamp(window_y, 0, max(_gui_h - window_height, 0));
