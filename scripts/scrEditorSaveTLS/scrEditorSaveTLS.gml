
/// @function scrEditorSaveTLS(_level_name, _room_id)
/// @description Сохраняет рабочую область в разреженный бинарный формат TLS v3.

function scrEditorSaveTLS(_level_name, _room_id)
{
    // === ПРОВЕРКА ИМЁН ===

    if (_level_name == "" || _room_id == "")
        return false;

    var _invalid_chars = ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"];

    for (var i = 0; i < array_length(_invalid_chars); i++)
    {
        if (string_pos(_invalid_chars[i], _level_name) > 0)
            return false;

        if (string_pos(_invalid_chars[i], _room_id) > 0)
            return false;
    }

    // === ПОЛУЧАЕМ ОБЪЕКТЫ ===

    var _workspace = instance_find(objEditorWorkspace, 0);
    var _browser = instance_find(objEditorAssetBrowser, 0);

    if (_workspace == noone || _browser == noone)
        return false;

    // === ПРОВЕРЯЕМ РАЗМЕРЫ ===

    if (_workspace.floor_width <= 0) return false;
    if (_workspace.floor_height <= 0) return false;
    if (_workspace.grid_cell_size != 16) return false;

    if (_workspace.floor_width mod 16 != 0) return false;
    if (_workspace.floor_height mod 16 != 0) return false;

    // === ПРОВЕРЯЕМ TILESET DEFINITIONS ===

    var _definitions = _browser.tileset_definitions;
    var _definition_count = array_length(_definitions);

    if (_definition_count <= 0)
        return false;

    // === ПОДГОТАВЛИВАЕМ UID СЛОЁВ ===

    if (!variable_instance_exists(_browser, "next_layer_uid"))
        _browser.next_layer_uid = 1;

    var _next_layer_uid = _browser.next_layer_uid;
    var _max_layer_uid = 0;

    if ((!is_real(_next_layer_uid)
    && !is_int32(_next_layer_uid)
    && !is_int64(_next_layer_uid))
    || _next_layer_uid != floor(_next_layer_uid))
        return false;

    if (_next_layer_uid <= 0 || _next_layer_uid > 4294967295)
        return false;

    // Проверяем и при необходимости назначаем UID.
    // Это также позволяет корректно сохранить первоначальные слои,
    // созданные до появления системы UID.

    for (var i = 0; i < array_length(_browser.tile_layers); i++)
    {
        var _layer = _browser.tile_layers[i];

        if (!variable_struct_exists(_layer, "uid"))
        {
            _layer.uid = _next_layer_uid;
            _next_layer_uid++;
        }

        var _uid = _layer.uid;

        if ((!is_real(_uid)
        && !is_int32(_uid)
        && !is_int64(_uid))
        || _uid != floor(_uid))
            return false;

        if (_uid <= 0 || _uid >= 4294967295)
            return false;

        if (_uid > _max_layer_uid)
            _max_layer_uid = _uid;

        // Проверяем уникальность UID.

        for (var j = 0; j < i; j++)
        {
            if (_browser.tile_layers[j].uid == _uid)
                return false;
        }
    }

    if (_next_layer_uid <= _max_layer_uid)
        _next_layer_uid = _max_layer_uid + 1;

    if (_next_layer_uid > 4294967295)
        return false;

    _browser.next_layer_uid = _next_layer_uid;

    // === ПОДГОТАВЛИВАЕМ ПАПКУ ===

    var _levels_directory = "Levels/";
    var _level_directory = _levels_directory + _level_name + "/";

    if (!directory_exists(_levels_directory))
        directory_create(_levels_directory);

    if (!directory_exists(_level_directory))
        directory_create(_level_directory);

    if (!directory_exists(_level_directory))
        return false;

    // === СОЗДАЁМ ЗАГОЛОВОК TLS ===

    var _room_data = {
        format: "TLS",
        version: 3,
        room_id: _room_id,

        width: _workspace.floor_width,
        height: _workspace.floor_height,

        origin_x: _workspace.floor_x,
        origin_y: _workspace.floor_y,

        grid_cell_size: _workspace.grid_cell_size,

        next_layer_uid: _next_layer_uid,

        layers: []
    };

    var _save_maps = [];

    // === СОХРАНЯЕМ ЛОГИЧЕСКИЕ СЛОИ ===

    for (var i = 0; i < array_length(_browser.tile_layers); i++)
    {
        var _layer = _browser.tile_layers[i];

        if (array_length(_layer.tilemaps) != _definition_count)
            return false;

        var _layer_data = {
            uid: _layer.uid,
            name: _layer.name,
            visible: _layer.visible,
            locked: _layer.locked,
            tilemaps: []
        };

        var _layer_save_maps = [];

        // === СОХРАНЯЕМ ОПИСАНИЯ TILEMAP ===

        for (var j = 0; j < _definition_count; j++)
        {
            var _map_entry = _layer.tilemaps[j];

            if (!layer_exists(_map_entry.layer_id))
                return false;

            var _tilemap_id = _map_entry.tilemap_id;

            var _map_width = tilemap_get_width(_tilemap_id);
            var _map_height = tilemap_get_height(_tilemap_id);

            if (_map_width != _workspace.floor_width div 16)
                return false;

            if (_map_height != _workspace.floor_height div 16)
                return false;

            var _data_count = 0;

            for (var cell_y = 0; cell_y < _map_height; cell_y++)
            {
                for (var cell_x = 0; cell_x < _map_width; cell_x++)
                {
                    var _tile_data = tilemap_get(
                        _tilemap_id,
                        cell_x,
                        cell_y
                    );

                    if (_tile_data != 0)
                        _data_count++;
                }
            }

            array_push(_layer_data.tilemaps, {
                tileset: tileset_get_name(_map_entry.tileset),
                order: j,
                width: _map_width,
                height: _map_height,
                data_count: _data_count
            });

            array_push(_layer_save_maps, {
                tilemap_id: _tilemap_id,
                width: _map_width,
                height: _map_height
            });
        }

        array_push(_room_data.layers, _layer_data);
        array_push(_save_maps, _layer_save_maps);
    }

    // === СОЗДАЁМ БИНАРНЫЙ BUFFER ===

    var _buffer = buffer_create(1, buffer_grow, 1);

    var _json = json_stringify(_room_data);

    buffer_write(_buffer, buffer_string, _json);

    // === ЗАПИСЫВАЕМ ЗАНЯТЫЕ КЛЕТКИ ===

    for (var i = 0; i < array_length(_save_maps); i++)
    {
        var _layer_maps = _save_maps[i];

        for (var j = 0; j < array_length(_layer_maps); j++)
        {
            var _map = _layer_maps[j];

            for (var cell_y = 0; cell_y < _map.height; cell_y++)
            {
                for (var cell_x = 0; cell_x < _map.width; cell_x++)
                {
                    var _tile_data = tilemap_get(
                        _map.tilemap_id,
                        cell_x,
                        cell_y
                    );

                    if (_tile_data != 0)
                    {
                        buffer_write(_buffer, buffer_u32, cell_x);
                        buffer_write(_buffer, buffer_u32, cell_y);
                        buffer_write(_buffer, buffer_u32, _tile_data);
                    }
                }
            }
        }
    }

    // === СОХРАНЯЕМ ФАЙЛ ===

    var _file_path = _level_directory + _room_id + ".tls";

    show_debug_message("TLS SAVE PATH: " + game_save_id + _file_path);

    buffer_save(_buffer, _file_path);

    buffer_delete(_buffer);

    // === ПРОВЕРЯЕМ СОХРАНЕНИЕ ===

    if (!file_exists(game_save_id + _file_path))
    {
        show_debug_message("TLS SAVE: File was not created.");
        return false;
    }

    show_debug_message("TLS SAVE: Sparse binary room saved successfully.");

    return true;
}
