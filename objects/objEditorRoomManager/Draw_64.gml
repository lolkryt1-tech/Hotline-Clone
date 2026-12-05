
/// === ROOM MANAGER DEBUG ===

var _manager = instance_find(objEditorRoomManager, 0);
var _browser = instance_find(objEditorAssetBrowser, 0);

if (_manager != noone)
{
    var _debug_x = 16;
    var _debug_y = 16;
    var _line_height = 18;

    var _room_count = array_length(_manager.rooms);
    var _layer_count = 0;

    if (_browser != noone)
        _layer_count = array_length(_browser.tile_layers);

    // === ФОН ===

    var _panel_height = 94 + _room_count * _line_height;

    if (_browser != noone)
        _panel_height += 58 + _layer_count * _line_height;

    draw_set_alpha(0.85);
    draw_set_color(c_black);

    draw_rectangle(
        _debug_x - 8,
        _debug_y - 8,
        _debug_x + 380,
        _debug_y + _panel_height,
        false
    );

    draw_set_alpha(1);

    // === ЗАГОЛОВОК ===

    draw_set_color(c_aqua);
    draw_text(_debug_x, _debug_y, "ROOM MANAGER");

    _debug_y += 26;

    // === ОБЩАЯ ИНФОРМАЦИЯ ===

    draw_set_color(c_white);

    draw_text(
        _debug_x,
        _debug_y,
        "Rooms found: " + string(_room_count)
    );

    _debug_y += _line_height;

    draw_text(
        _debug_x,
        _debug_y,
        "Active: " + _manager.active_room_id
    );

    _debug_y += _line_height;

    draw_text(
        _debug_x,
        _debug_y,
        "Loaded: " + string(_manager.is_room_loaded)
    );

    _debug_y += _line_height;

    draw_text(
        _debug_x,
        _debug_y,
        "Next Room UID: " + string(_manager.next_room_uid)
    );

    _debug_y += 24;

    // === СПИСОК ЭТАЖЕЙ ===

    for (var i = 0; i < _room_count; i++)
    {
        var _room = _manager.rooms[i];

        if (i == _manager.active_room_index)
        {
            draw_set_color(c_yellow);
        }
        else if (_room.exists)
        {
            draw_set_color(c_lime);
        }
        else
        {
            draw_set_color(c_gray);
        }

        var _status = "NOT SAVED";

        if (_room.exists)
            _status = "SAVED";

        var _active = "";

        if (i == _manager.active_room_index)
            _active = " < ACTIVE";

        draw_text(
            _debug_x,
            _debug_y,
            "[" + string(i + 1) + "] "
            + _room.id
            + " | UID: " + string(_room.room_uid)
            + " - "
            + _status
            + _active
        );

        _debug_y += _line_height;
    }

    // === ЛОГИЧЕСКИЕ СЛОИ ===

if (_browser != noone)
{
    _debug_y += 8;

    draw_set_color(c_aqua);
    draw_text(_debug_x, _debug_y, "LAYER UID DEBUG");

    _debug_y += 22;

    draw_set_color(c_white);

    draw_text(
        _debug_x,
        _debug_y,
        "Layers found: " + string(_layer_count)
    );

    _debug_y += _line_height;

    var _next_layer_uid = 1;

    if (variable_instance_exists(_browser, "next_layer_uid"))
    {
        _next_layer_uid = _browser.next_layer_uid;
    }

    draw_text(
        _debug_x,
        _debug_y,
        "Next Layer UID: " + string(_next_layer_uid)
    );

    _debug_y += 22;

    for (var i = 0; i < _layer_count; i++)
    {
        var _layer = _browser.tile_layers[i];

        if (i == _browser.active_layer)
            draw_set_color(c_yellow);
        else
            draw_set_color(c_white);

        var _active = "";

        if (i == _browser.active_layer)
            _active = " < ACTIVE";

        var _uid_text = "UID: NOT ASSIGNED";

        if (variable_struct_exists(_layer, "uid"))
        {
            _uid_text = "UID: " + string(_layer.uid);
        }

        draw_text(
            _debug_x,
            _debug_y,
            _layer.name
            + " | " + _uid_text
            + _active
        );

        _debug_y += _line_height;
    }
}

    // === ВОССТАНАВЛИВАЕМ DRAW STATE ===

    draw_set_color(c_white);
    draw_set_alpha(1);
}
