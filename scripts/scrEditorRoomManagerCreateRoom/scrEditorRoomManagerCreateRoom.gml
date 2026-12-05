
/// @function scrEditorRoomManagerCreateRoom()
/// @description Сохраняет текущую комнату и создаёт новую пустую.

function scrEditorRoomManagerCreateRoom()
{
    // === ПОЛУЧАЕМ МЕНЕДЖЕР ===

    var _manager = instance_find(objEditorRoomManager, 0);

    if (_manager == noone)
        return false;

    if (_manager.is_switching || !_manager.is_room_loaded)
        return false;

    var _browser = instance_find(objEditorAssetBrowser, 0);
    var _workspace = instance_find(objEditorWorkspace, 0);

    if (_browser == noone || _workspace == noone)
        return false;

    // === ПРОВЕРЯЕМ СЧЁТЧИК UID ===
	
    if (_manager.next_room_uid <= 0
        || _manager.next_room_uid >= 4294967295)
    {
        return false;
    }

    var _new_room_uid = _manager.next_room_uid;
    var _new_next_room_uid = _new_room_uid + 1;

    show_debug_message("ROOM CREATE UID DEBUG:");
    show_debug_message("  Manager UID = " + string(_manager.next_room_uid));
    show_debug_message("  New room UID = " + string(_new_room_uid));
    show_debug_message("  New next UID = " + string(_new_next_room_uid));

    // === СОХРАНЯЕМ ИСТОРИЮ ТЕКУЩЕГО ЭТАЖА ===

	var _editor = instance_find(objLevelEditor, 0);

	if (_editor == noone)
	    return false;

	var _history = _editor.editor_history;

	var _current_room_uid = _manager.rooms[
	    _manager.active_room_index
	].room_uid;

	if (_history.active_room_uid != _current_room_uid)
	    return false;

	if (!scrEditorHistoryFloorSave(_current_room_uid))
	    return false;

	// === СОХРАНЯЕМ ТЕКУЩУЮ КОМНАТУ ===

	var _saved = scrEditorSaveTLS(
	    _manager.level_name,
	    _manager.active_room_id
	);

	if (!_saved)
	    return false;

	_manager.rooms[_manager.active_room_index].exists = true;

    // === ОПРЕДЕЛЯЕМ СЛЕДУЮЩИЙ ID ===

    var _max_number = -1;

    for (var i = 0; i < array_length(_manager.rooms); i++)
    {
        var _id = _manager.rooms[i].id;

        if (string_copy(_id, 1, 3) == "lvl")
        {
            var _suffix = string_delete(_id, 1, 3);

            if (_suffix != "")
            {
                var _number = real(_suffix);

                if (_number >= 0 && _number == floor(_number))
                    _max_number = max(_max_number, _number);
            }
        }
    }

    var _next_number = _max_number + 1;
    var _new_id = "lvl" + string(_next_number);

    // === ПРОВЕРЯЕМ, ЧТО ID СВОБОДЕН ===

    var _directory = "Levels/"
        + _manager.level_name
        + "/";

    while (file_exists(game_save_id + _directory + _new_id + ".tls"))
    {
        _next_number++;
        _new_id = "lvl" + string(_next_number);
    }

    // === ПОДГОТАВЛИВАЕМ СПИСОК ЭТАЖЕЙ ===

    var _room_count = array_length(_manager.rooms);
    var _new_rooms = array_create(_room_count + 1);

    for (var i = 0; i < _room_count; i++)
    {
        _new_rooms[i] = _manager.rooms[i];
    }

    // === ДОБАВЛЯЕМ НОВЫЙ ЭТАЖ ===

    _new_rooms[_room_count] = {
        id: _new_id,
        room_uid: _new_room_uid,
        name: "Room " + string(_next_number + 1),
        file: _new_id + ".tls",
        exists: false,

        width: _workspace.floor_width,
        height: _workspace.floor_height,

        transitions: []
    };

    // === СОХРАНЯЕМ ОБНОВЛЁННЫЕ ДАННЫЕ LVL ===

    var _level_data = {
        name: _manager.level_name,
        start_room_id: _new_id,
        next_room_uid: _new_next_room_uid,
        rooms: _new_rooms
    };

    var _level_saved = scrEditorSaveLVL(
        _manager.level_name,
        _level_data
    );

    if (!_level_saved)
        return false;

    // === ОБНОВЛЯЕМ СЧЁТЧИК UID ЭТАЖЕЙ ===

    _manager.next_room_uid = _new_next_room_uid;

    // === УДАЛЯЕМ ФИЗИЧЕСКИЕ СЛОИ ПРЕДЫДУЩЕГО ЭТАЖА ===

    for (var i = 0; i < array_length(_browser.tile_layers); i++)
    {
        var _old_tilemaps = _browser.tile_layers[i].tilemaps;

        for (var j = 0; j < array_length(_old_tilemaps); j++)
        {
            var _old_layer_id = _old_tilemaps[j].layer_id;

            if (layer_exists(_old_layer_id))
                layer_destroy(_old_layer_id);
        }
    }

    // === СОЗДАЁМ СТАНДАРТНЫЕ ЛОГИЧЕСКИЕ СЛОИ ===

    var _definitions = _browser.tileset_definitions;
    var _definition_count = array_length(_definitions);

    var _map_width = floor(
        _workspace.floor_width / _workspace.grid_cell_size
    );

    var _map_height = floor(
        _workspace.floor_height / _workspace.grid_cell_size
    );

    var _default_layer_names = ["Tiles", "Edges"];
    var _new_layers = array_create(2);

    for (var i = 0; i < 2; i++)
    {
        var _new_tilemaps = array_create(_definition_count);

        var _base_depth = -101 - i * 4;

        for (var j = 0; j < _definition_count; j++)
        {
            var _definition = _definitions[j];

            var _tileset = _definition.tileset;
            var _tileset_name = tileset_get_name(_tileset);

            var _layer_depth = _base_depth + _definition.depth_offset;

            var _editor_layer = layer_create(
                _layer_depth,
                "Editor_TL" + string(i + 1) + "_" + _tileset_name
            );

            var _tilemap_id = layer_tilemap_create(
                _editor_layer,
                _workspace.floor_x,
                _workspace.floor_y,
                _tileset,
                _map_width,
                _map_height
            );

            _new_tilemaps[_definition.tilemap_order] = {
                tileset: _tileset,
                layer_id: _editor_layer,
                tilemap_id: _tilemap_id
            };
        }

        _new_layers[i] = {
            uid: i + 1,
            name: _default_layer_names[i],
            visible: true,
            locked: false,
            tilemaps: _new_tilemaps
        };
    }

    // === ОБНОВЛЯЕМ ASSET BROWSER ===

    _browser.tile_layers = _new_layers;
    _browser.next_layer_uid = 3;
    _browser.active_layer = 0;

    _browser.layers_scroll = 0;

    _browser.last_layer_click = -1;
    _browser.rename_active = false;
    _browser.rename_layer_index = -1;

    _browser.delete_confirm_active = false;
    _browser.delete_confirm_index = -1;

    _browser.layer_dragging = false;
    _browser.layer_drag_candidate = -1;
    _browser.layer_drag_target = -1;

    // === ОБНОВЛЯЕМ СПИСОК ЭТАЖЕЙ ===

    _manager.rooms = _new_rooms;

    _manager.active_room_index = _room_count;
    _manager.active_room_id = _new_id;
    _manager.start_room_id = _new_id;

   // === ИНИЦИАЛИЗИРУЕМ ИСТОРИЮ НОВОГО ЭТАЖА ===

	_history.actions = [];
	_history.position = 0;
	_history.active_room_uid = _new_room_uid;

    // === DEBUG ===

    show_debug_message("NEW ROOM CREATED:");
    show_debug_message("  Room ID = " + _new_id);
    show_debug_message("  Room UID = " + string(_new_room_uid));
    show_debug_message("  Logical layers = 2");
    show_debug_message("  Tiles UID = 1");
    show_debug_message("  Edges UID = 2");
    show_debug_message("  Next Layer UID = 3");

    return true;
}
