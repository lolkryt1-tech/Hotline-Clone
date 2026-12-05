
/// @function scrEditorHistoryLayerRestore(_data)
/// @description Восстанавливает логический слой из снимка истории.

function scrEditorHistoryLayerRestore(_data)
{
    var _browser = instance_find(objEditorAssetBrowser, 0);
    var _workspace = instance_find(objEditorWorkspace, 0);

    if (_browser == noone || _workspace == noone)
        return false;

    var _index = _data.index;
    var _count = array_length(_browser.tile_layers);

    show_debug_message("========== LAYER RESTORE ==========");
    show_debug_message("Restore index: " + string(_index));
    show_debug_message("Layers before: " + string(_count));

    for (var i = 0; i < _count; i++)
    {
        show_debug_message(
            "Before [" + string(i) + "]: " +
            _browser.tile_layers[i].name
        );
    }

    if (_index < 0 || _index > _count)
        return false;

    var _definitions = _browser.tileset_definitions;
    var _definition_count = array_length(_definitions);

    if (_data.tilemap_count != _definition_count)
        return false;

    // === СОЗДАНИЕ ФИЗИЧЕСКИХ СЛОЁВ И TILEMAP ===

    var _new_tilemaps = array_create(_definition_count);

    var _map_width = _workspace.floor_width div 16;
    var _map_height = _workspace.floor_height div 16;

    if (_data.map_width != _map_width || _data.map_height != _map_height)
        return false;

    var _base_depth = -101 - _index * 4;

    for (var i = 0; i < _definition_count; i++)
    {
        var _definition = _definitions[i];
        var _tilemap_order = _definition.tilemap_order;

        var _tileset_name = tileset_get_name(_definition.tileset);

        var _layer_depth = _base_depth + _definition.depth_offset;

        var _editor_layer = layer_create(
            _layer_depth,
            "Editor_TL" + string(_index + 1) + "_" + _tileset_name
        );

        if (_editor_layer == -1)
            return false;

        var _tilemap = layer_tilemap_create(
            _editor_layer,
            _workspace.floor_x,
            _workspace.floor_y,
            _definition.tileset,
            _map_width,
            _map_height
        );

        _new_tilemaps[_tilemap_order] = {
            tileset: _definition.tileset,
            layer_id: _editor_layer,
            tilemap_id: _tilemap
        };

        layer_set_visible(_editor_layer, _data.visible);
    }

    // === ВОССТАНОВЛЕНИЕ КЛЕТОК ===

    for (var i = 0; i < array_length(_data.cells); i++)
    {
        var _cell = _data.cells[i];

        if (array_length(_cell.tile_data) != _definition_count)
            return false;

        for (var j = 0; j < _definition_count; j++)
        {
            var _map = _new_tilemaps[j].tilemap_id;

            tilemap_set(
                _map,
                _cell.tile_data[j],
                _cell.x,
                _cell.y
            );
        }
    }

    // === ВОССТАНОВЛЕНИЕ ЛОГИЧЕСКОГО СЛОЯ ===

    var _new_layer = {
        uid: _data.uid,
        name: _data.name,
        visible: _data.visible,
        locked: _data.locked,
        tilemaps: _new_tilemaps
    };

    show_debug_message("Restoring layer: " + _new_layer.name);

	array_insert(
	    _browser.tile_layers,
	    _index,
	    _new_layer
	);

    var _new_count = array_length(_browser.tile_layers);

    show_debug_message("Layers after insert: " + string(_new_count));

    for (var i = 0; i < _new_count; i++)
    {
        show_debug_message(
            "After insert [" + string(i) + "]: " +
            _browser.tile_layers[i].name
        );
    }

    // === ОБНОВЛЕНИЕ ГЛУБИНЫ СЛОЁВ ===

    for (var i = 0; i < _new_count; i++)
    {
        var _layer_base_depth = -101 - i * 4;
        var _tilemaps = _browser.tile_layers[i].tilemaps;

        for (var j = 0; j < array_length(_tilemaps); j++)
        {
            var _layer_id = _tilemaps[j].layer_id;

            if (layer_exists(_layer_id))
            {
                var _depth_offset = _definitions[j].depth_offset;
                layer_depth(_layer_id, _layer_base_depth + _depth_offset);
            }
        }
    }

    // === ВОССТАНОВЛЕНИЕ ВЫБРАННОГО СЛОЯ ===

    _browser.active_layer = _index;

    _browser.layers_scroll = clamp(
        _browser.layers_scroll,
        0,
        max(_new_count - _browser.layers_visible_count, 0)
    );

    if (_browser.active_layer < _browser.layers_scroll)
    {
        _browser.layers_scroll = _browser.active_layer;
    }
    else if (_browser.active_layer >= _browser.layers_scroll + _browser.layers_visible_count)
    {
        _browser.layers_scroll = _browser.active_layer - _browser.layers_visible_count + 1;
    }

    _browser.last_layer_click = -1;
    _browser.rename_active = false;
    _browser.rename_layer_index = -1;

    show_debug_message("Layers before return: " + string(array_length(_browser.tile_layers)));

    for (var i = 0; i < array_length(_browser.tile_layers); i++)
    {
        show_debug_message(
            "Final [" + string(i) + "]: " +
            _browser.tile_layers[i].name
        );
    }

    show_debug_message("===================================");

    return true;
}
