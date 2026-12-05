
/// @function scrGameRoomLoadTLS(_level_name, _room_id)
/// @description Загружает TLS-комнату в игровые Tilemap.

function scrGameRoomLoadTLS(_level_name, _room_id)
{
    // === ПОЛУЧАЕМ ИГРОВОЙ МЕНЕДЖЕР ===

    if (!instance_exists(objGameRoomManager))
        return false;

    var _manager = instance_find(objGameRoomManager, 0);

    if (_manager.loading)
        return false;

    _manager.loading = true;

    // === ЧИТАЕМ TLS ===

    var _read_result = scrTLSReadRoom(
        _level_name,
        _room_id,
        _manager.tileset_definitions
    );

    if (!_read_result.success)
    {
        _manager.loading = false;

        show_debug_message(
            "GAME ROOM: Failed to read TLS: "
            + _level_name + "/" + _room_id
        );

        return false;
    }
	
	// === ВЫГРУЗКА ПРЕДЫДУЩЕЙ КОМНАТЫ ===
	if (_manager.room_loaded)
	{
	    scrGameRoomUnloadTLS(_manager);
	}

    var _room_data = _read_result.room_data;
    var _loaded_maps = _read_result.loaded_maps;

    var _map_width = _read_result.map_width;
    var _map_height = _read_result.map_height;

    var _definitions = _manager.tileset_definitions;

    // === СОЗДАНИЕ ИГРОВЫХ СЛОЁВ ===

    var _new_layers = array_create(
        array_length(_room_data.layers)
    );

    for (var i = 0; i < array_length(_room_data.layers); i++)
    {
        var _saved_layer = _room_data.layers[i];

        var _base_depth = -101 - i * 4;

        var _layer_visible = _saved_layer.visible;

        var _new_tilemaps = array_create(
            array_length(_definitions)
        );

        // === СОЗДАНИЕ TILEMAP ДЛЯ КАЖДОГО TILESET ===

        for (var j = 0; j < array_length(_definitions); j++)
        {
            var _definition = _definitions[j];

            var _tileset_name = tileset_get_name(
                _definition.tileset
            );

            var _layer_depth = _base_depth
                + _definition.depth_offset;

            var _game_layer = layer_create(
                _layer_depth,
                "Game_TL" + string(i + 1) + "_" + _tileset_name
            );

            var _tilemap = layer_tilemap_create(
                _game_layer,
                _room_data.origin_x,
                _room_data.origin_y,
                _definition.tileset,
                _map_width,
                _map_height
            );

            // === ВИДИМОСТЬ ЛОГИЧЕСКОГО СЛОЯ ===

            layer_set_visible(
                _game_layer,
                _layer_visible
            );

            _new_tilemaps[_definition.tilemap_order] = {
                tileset: _definition.tileset,
                layer_id: _game_layer,
                tilemap_id: _tilemap
            };
        }

        // === ВОССТАНОВЛЕНИЕ КЛЕТОК ===

        var _saved_tilemaps = _saved_layer.tilemaps;

        for (var j = 0; j < array_length(_saved_tilemaps); j++)
        {
            var _saved_map = _saved_tilemaps[j];

            var _definition_index = -1;

            // === НАХОДИМ СООТВЕТСТВУЮЩИЙ TILESET ===

            for (var k = 0; k < array_length(_definitions); k++)
            {
                var _definition = _definitions[k];

                if (tileset_get_name(_definition.tileset)
                    == _saved_map.tileset)
                {
                    _definition_index = k;
                    break;
                }
            }

            if (_definition_index == -1)
            {
                show_debug_message(
                    "GAME ROOM: Tileset not found: "
                    + _saved_map.tileset
                );

                _manager.loading = false;
                return false;
            }

            var _definition = _definitions[_definition_index];

            var _tilemap_order = _definition.tilemap_order;

            var _tilemap_info = _new_tilemaps[_tilemap_order];

            var _cells = _loaded_maps[i][j];

            // === ЗАПИСЬ ЗАНЯТЫХ КЛЕТОК ===

            for (var k = 0; k < array_length(_cells); k++)
            {
                var _cell = _cells[k];

                tilemap_set(
                    _tilemap_info.tilemap_id,
                    _cell.data,
                    _cell.x,
                    _cell.y
                );
            }
        }

        // === СОХРАНЯЕМ ДАННЫЕ ИГРОВОГО СЛОЯ ===

        _new_layers[i] = {
            name: _saved_layer.name,
            visible: _layer_visible,
            tilemaps: _new_tilemaps
        };
    }

    // === СОХРАНЯЕМ ДАННЫЕ КОМНАТЫ ===

    _manager.level_name = _level_name;
    _manager.room_id = _room_id;

    _manager.room_data = _room_data;

    _manager.map_width = _map_width;
    _manager.map_height = _map_height;

    _manager.tile_layers = _new_layers;

    _manager.room_loaded = true;
    _manager.loading = false;

    show_debug_message(
        "GAME ROOM: Loaded "
        + _level_name + "/" + _room_id
    );

    return true;
}
