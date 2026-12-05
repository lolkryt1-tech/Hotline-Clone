
/// @function scrTLSReadRoom(_level_name, _room_id, _definitions)
/// @description Читает и проверяет TLS v3, возвращая данные комнаты без создания Tilemap.

function scrTLSReadRoom(_level_name, _room_id, _definitions)
{
    // === ПРОВЕРКА ИМЁН ===

    if (_level_name == "" || _room_id == "")
        return {success: false};

    var _invalid_chars = ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"];

    for (var i = 0; i < array_length(_invalid_chars); i++)
    {
        if (string_pos(_invalid_chars[i], _level_name) > 0)
            return {success: false};

        if (string_pos(_invalid_chars[i], _room_id) > 0)
            return {success: false};
    }

    if (!is_array(_definitions) || array_length(_definitions) <= 0)
        return {success: false};

    // === ПРОВЕРКА ФАЙЛА ===

    var _file_path = "Levels/"
        + _level_name
        + "/"
        + _room_id
        + ".tls";

    if (!file_exists(game_save_id + _file_path))
    {
        show_debug_message("TLS READ: File does not exist.");
        return {success: false};
    }

    var _buffer = buffer_load(_file_path);

    if (_buffer < 0)
    {
        show_debug_message("TLS READ: Cannot open file.");
        return {success: false};
    }

    // === ЧТЕНИЕ JSON ===

    var _json;

    try
    {
        _json = buffer_read(_buffer, buffer_string);
    }
    catch (_error)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS READ: Cannot read header.");
        return {success: false};
    }

    var _room_data;

    try
    {
        _room_data = json_parse(_json);
    }
    catch (_error)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS READ: Invalid JSON.");
        return {success: false};
    }

    if (!is_struct(_room_data))
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    // === ПРОВЕРКА ЗАГОЛОВКА ===

    var _required_fields = [
        "format",
        "version",
        "room_id",
        "width",
        "height",
        "origin_x",
        "origin_y",
        "grid_cell_size",
        "next_layer_uid",
        "layers"
    ];

    for (var i = 0; i < array_length(_required_fields); i++)
    {
        if (!variable_struct_exists(_room_data, _required_fields[i]))
        {
            buffer_delete(_buffer);
            show_debug_message("TLS READ: Missing header field.");
            return {success: false};
        }
    }

    if (_room_data.format != "TLS"
    || _room_data.version != 3
    || _room_data.room_id != _room_id)
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    if (!is_array(_room_data.layers))
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    if (_room_data.width <= 0 || _room_data.height <= 0)
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    if (_room_data.grid_cell_size != 16)
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    if (_room_data.width mod 16 != 0
    || _room_data.height mod 16 != 0)
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    // === ПРОВЕРКА СЧЁТЧИКА UID ===

    var _next_layer_uid = _room_data.next_layer_uid;

    if ((!is_real(_next_layer_uid)
    && !is_int32(_next_layer_uid)
    && !is_int64(_next_layer_uid))
    || _next_layer_uid != floor(_next_layer_uid)
    || _next_layer_uid <= 0
    || _next_layer_uid > 4294967295)
    {
        buffer_delete(_buffer);
        return {success: false};
    }

    var _map_width = _room_data.width div 16;
    var _map_height = _room_data.height div 16;
    var _max_cells = _map_width * _map_height;

    // === ПРОВЕРКА TILESET DEFINITIONS ===

    var _definition_count = array_length(_definitions);
    var _definition_names = array_create(_definition_count);

    for (var i = 0; i < _definition_count; i++)
    {
        if (!is_struct(_definitions[i])
        || !variable_struct_exists(_definitions[i], "tileset"))
        {
            buffer_delete(_buffer);
            return {success: false};
        }

        _definition_names[i] = tileset_get_name(
            _definitions[i].tileset
        );
    }

    // === ПРОВЕРКА СЛОЁВ И TILEMAP ===

    var _expected_data_bytes = 0;
    var _max_layer_uid = 0;

    for (var i = 0; i < array_length(_room_data.layers); i++)
    {
        var _saved_layer = _room_data.layers[i];

        if (!is_struct(_saved_layer))
        {
            buffer_delete(_buffer);
            return {success: false};
        }

        var _layer_fields = [
            "uid",
            "name",
            "visible",
            "locked",
            "tilemaps"
        ];

        for (var f = 0; f < array_length(_layer_fields); f++)
        {
            if (!variable_struct_exists(_saved_layer, _layer_fields[f]))
            {
                buffer_delete(_buffer);
                return {success: false};
            }
        }

        // === ПРОВЕРКА UID СЛОЯ ===

        var _uid = _saved_layer.uid;

        if ((!is_real(_uid)
        && !is_int32(_uid)
        && !is_int64(_uid))
        || _uid != floor(_uid)
        || _uid <= 0
        || _uid >= _next_layer_uid)
        {
            buffer_delete(_buffer);
            show_debug_message("TLS READ: Invalid layer UID.");
            return {success: false};
        }

        if (_uid > _max_layer_uid)
            _max_layer_uid = _uid;

        for (var j = 0; j < i; j++)
        {
            if (_room_data.layers[j].uid == _uid)
            {
                buffer_delete(_buffer);
                show_debug_message("TLS READ: Duplicate layer UID.");
                return {success: false};
            }
        }

        if (!is_string(_saved_layer.name)
        || !is_bool(_saved_layer.visible)
        || !is_bool(_saved_layer.locked))
        {
            buffer_delete(_buffer);
            return {success: false};
        }

        if (!is_array(_saved_layer.tilemaps)
        || array_length(_saved_layer.tilemaps) != _definition_count)
        {
            buffer_delete(_buffer);
            return {success: false};
        }

        var _found_definitions = array_create(_definition_count, false);

        for (var j = 0; j < array_length(_saved_layer.tilemaps); j++)
        {
            var _saved_map = _saved_layer.tilemaps[j];

            if (!is_struct(_saved_map))
            {
                buffer_delete(_buffer);
                return {success: false};
            }

            var _map_fields = [
                "tileset",
                "order",
                "width",
                "height",
                "data_count"
            ];

            for (var f = 0; f < array_length(_map_fields); f++)
            {
                if (!variable_struct_exists(_saved_map, _map_fields[f]))
                {
                    buffer_delete(_buffer);
                    return {success: false};
                }
            }

            var _definition_index = -1;

            for (var k = 0; k < _definition_count; k++)
            {
                if (_saved_map.tileset == _definition_names[k])
                {
                    _definition_index = k;
                    break;
                }
            }

            if (_definition_index < 0)
            {
                buffer_delete(_buffer);
                show_debug_message("TLS READ: Unknown Tileset.");
                return {success: false};
            }

            if (_found_definitions[_definition_index])
            {
                buffer_delete(_buffer);
                return {success: false};
            }

            _found_definitions[_definition_index] = true;

            if (_saved_map.width != _map_width
            || _saved_map.height != _map_height)
            {
                buffer_delete(_buffer);
                return {success: false};
            }

            if (_saved_map.order < 0
            || _saved_map.order >= _definition_count
            || _saved_map.order != floor(_saved_map.order))
            {
                buffer_delete(_buffer);
                return {success: false};
            }

            if (_saved_map.data_count < 0
            || _saved_map.data_count > _max_cells
            || _saved_map.data_count != floor(_saved_map.data_count))
            {
                buffer_delete(_buffer);
                return {success: false};
            }

            _expected_data_bytes += _saved_map.data_count * 12;
        }

        for (var j = 0; j < _definition_count; j++)
        {
            if (!_found_definitions[j])
            {
                buffer_delete(_buffer);
                return {success: false};
            }
        }
    }

    if (_next_layer_uid <= _max_layer_uid)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS READ: Invalid next layer UID counter.");
        return {success: false};
    }

    // === ПРОВЕРКА РАЗМЕРА БИНАРНЫХ ДАННЫХ ===

    var _remaining_bytes = buffer_get_size(_buffer) - buffer_tell(_buffer);

    if (_remaining_bytes != _expected_data_bytes)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS READ: Invalid binary data size.");
        return {success: false};
    }

    // === ЧТЕНИЕ ЗАНЯТЫХ КЛЕТОК ===

    var _loaded_maps = [];

    try
    {
        for (var i = 0; i < array_length(_room_data.layers); i++)
        {
            var _saved_layer = _room_data.layers[i];
            var _loaded_layer_maps = [];

            for (var j = 0; j < array_length(_saved_layer.tilemaps); j++)
            {
                var _saved_map = _saved_layer.tilemaps[j];
                var _loaded_cells = [];

                for (var c = 0; c < _saved_map.data_count; c++)
                {
                    var _cell_x = buffer_read(_buffer, buffer_u32);
                    var _cell_y = buffer_read(_buffer, buffer_u32);
                    var _tile_data = buffer_read(_buffer, buffer_u32);

                    if (_cell_x >= _map_width
                    || _cell_y >= _map_height
                    || _tile_data == 0)
                    {
                        buffer_delete(_buffer);
                        return {success: false};
                    }

                    array_push(_loaded_cells, {
                        x: _cell_x,
                        y: _cell_y,
                        data: _tile_data
                    });
                }

                array_push(_loaded_layer_maps, _loaded_cells);
            }

            array_push(_loaded_maps, _loaded_layer_maps);
        }
    }
    catch (_error)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS READ: Invalid tilemap data.");
        return {success: false};
    }

    buffer_delete(_buffer);

    // === ВОЗВРАЩАЕМ ПРОЧИТАННЫЕ ДАННЫЕ ===

    show_debug_message("TLS READ: Room data parsed successfully.");

    return {
        success: true,
        room_data: _room_data,
        loaded_maps: _loaded_maps,
        map_width: _map_width,
        map_height: _map_height
    };
}
