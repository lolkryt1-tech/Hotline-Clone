
/// @function scrEditorLoadTLS(_level_name, _room_id)
/// @description Загружает TLS v3 и восстанавливает редакторские Tilemap и UID слоёв.

function scrEditorLoadTLS(_level_name, _room_id)
{
    // === ПОЛУЧАЕМ ОБЪЕКТЫ ===

    var _workspace = instance_find(objEditorWorkspace, 0);
    var _browser = instance_find(objEditorAssetBrowser, 0);

    if (_workspace == noone || _browser == noone)
        return false;

    // === ЧИТАЕМ TLS ===

    var _read_result = scrTLSReadRoom(
        _level_name,
        _room_id,
        _browser.tileset_definitions
    );

    if (!_read_result.success)
    {
        show_debug_message("TLS EDITOR LOAD: Cannot read room data.");
        return false;
    }

    var _room_data = _read_result.room_data;
    var _loaded_maps = _read_result.loaded_maps;

    var _map_width = _read_result.map_width;
    var _map_height = _read_result.map_height;

    var _definitions = _browser.tileset_definitions;
    var _definition_count = array_length(_definitions);

    // === ПРОВЕРЯЕМ СУЩЕСТВУЮЩИЕ TILEMAP ===

    var _reuse_tilemaps = true;

    if (_workspace.floor_width != _room_data.width)
        _reuse_tilemaps = false;

    if (_workspace.floor_height != _room_data.height)
        _reuse_tilemaps = false;

    if (_workspace.floor_x != _room_data.origin_x)
        _reuse_tilemaps = false;

    if (_workspace.floor_y != _room_data.origin_y)
        _reuse_tilemaps = false;

    if (array_length(_browser.tile_layers) != array_length(_room_data.layers))
        _reuse_tilemaps = false;

    if (_reuse_tilemaps)
    {
        for (var i = 0; i < array_length(_browser.tile_layers); i++)
        {
            var _existing_layer = _browser.tile_layers[i];

            if (array_length(_existing_layer.tilemaps) != _definition_count)
            {
                _reuse_tilemaps = false;
                break;
            }

            for (var j = 0; j < _definition_count; j++)
            {
                var _entry = _existing_layer.tilemaps[j];

                if (!layer_exists(_entry.layer_id))
                {
                    _reuse_tilemaps = false;
                    break;
                }

                if (tilemap_get_width(_entry.tilemap_id) != _map_width)
                {
                    _reuse_tilemaps = false;
                    break;
                }

                if (tilemap_get_height(_entry.tilemap_id) != _map_height)
                {
                    _reuse_tilemaps = false;
                    break;
                }
            }

            if (!_reuse_tilemaps)
                break;
        }
    }

    // === ВОССТАНАВЛИВАЕМ РАЗМЕРЫ РАБОЧЕЙ ОБЛАСТИ ===

    _workspace.floor_width = _room_data.width;
    _workspace.floor_height = _room_data.height;
    _workspace.floor_x = _room_data.origin_x;
    _workspace.floor_y = _room_data.origin_y;
    _workspace.grid_cell_size = _room_data.grid_cell_size;

    var _new_layers = [];

    // === ЕСЛИ TILEMAP НЕ ПОДХОДЯТ, УДАЛЯЕМ СТАРЫЕ ===

    if (!_reuse_tilemaps)
    {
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
    }

    // === ВОССТАНАВЛИВАЕМ ЛОГИЧЕСКИЕ СЛОИ ===

    for (var i = 0; i < array_length(_room_data.layers); i++)
    {
        var _saved_layer = _room_data.layers[i];

        var _base_depth = -101 - i * 4;
        var _new_tilemaps = array_create(_definition_count);

        for (var j = 0; j < _definition_count; j++)
        {
            var _definition = _definitions[j];

            var _tileset = _definition.tileset;
            var _tileset_name = tileset_get_name(_tileset);

            var _tilemap_id;
            var _editor_layer;

            if (_reuse_tilemaps)
            {
                var _existing_entry = _browser.tile_layers[i].tilemaps[
                    _definition.tilemap_order
                ];

                _tilemap_id = _existing_entry.tilemap_id;
                _editor_layer = _existing_entry.layer_id;

                tilemap_clear(_tilemap_id, 0);
            }
            else
            {
                var _layer_depth = _base_depth + _definition.depth_offset;

                _editor_layer = layer_create(
                    _layer_depth,
                    "Editor_TL" + string(i + 1) + "_" + _tileset_name
                );

                _tilemap_id = layer_tilemap_create(
                    _editor_layer,
                    _workspace.floor_x,
                    _workspace.floor_y,
                    _tileset,
                    _map_width,
                    _map_height
                );
            }

            layer_set_visible(_editor_layer, _saved_layer.visible);

            _new_tilemaps[_definition.tilemap_order] = {
                tileset: _tileset,
                layer_id: _editor_layer,
                tilemap_id: _tilemap_id
            };
        }

        array_push(_new_layers, {
            uid: _saved_layer.uid,
            name: _saved_layer.name,
            visible: _saved_layer.visible,
            locked: _saved_layer.locked,
            tilemaps: _new_tilemaps
        });
    }

    // === ВОССТАНАВЛИВАЕМ ЗАНЯТЫЕ КЛЕТКИ ===

    for (var i = 0; i < array_length(_room_data.layers); i++)
    {
        var _saved_layer = _room_data.layers[i];

        for (var j = 0; j < array_length(_saved_layer.tilemaps); j++)
        {
            var _saved_map = _saved_layer.tilemaps[j];
            var _loaded_cells = _loaded_maps[i][j];

            var _target_tilemap = noone;

            for (var k = 0; k < _definition_count; k++)
            {
                var _definition = _definitions[k];

                if (tileset_get_name(_definition.tileset) == _saved_map.tileset)
                {
                    _target_tilemap = _new_layers[i].tilemaps[
                        _definition.tilemap_order
                    ].tilemap_id;

                    break;
                }
            }

            if (_target_tilemap == noone)
            {
                show_debug_message("TLS EDITOR LOAD: Tilemap not found.");
                return false;
            }

            for (var c = 0; c < array_length(_loaded_cells); c++)
            {
                var _cell = _loaded_cells[c];

                tilemap_set(
                    _target_tilemap,
                    _cell.data,
                    _cell.x,
                    _cell.y
                );
            }
        }
    }

    // === ОБНОВЛЯЕМ ASSET BROWSER ===

    _browser.tile_layers = _new_layers;
    _browser.next_layer_uid = _room_data.next_layer_uid;

    if (array_length(_new_layers) > 0)
        _browser.active_layer = 0;
    else
        _browser.active_layer = -1;

    _browser.layers_scroll = 0;

    _browser.last_layer_click = -1;
    _browser.rename_active = false;
    _browser.rename_layer_index = -1;

    _browser.delete_confirm_active = false;
    _browser.delete_confirm_index = -1;

    _browser.layer_dragging = false;
    _browser.layer_drag_candidate = -1;
    _browser.layer_drag_target = -1;

    show_debug_message("TLS EDITOR LOAD: Room loaded successfully.");

    return true;
}
