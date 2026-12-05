
/// @function scrEditorAssetBrowserDeleteLayer(_index, _record_history)
/// @description Удаляет логический слой вместе со всеми Tilemap и записывает операцию в историю.

function scrEditorAssetBrowserDeleteLayer(_index, _record_history)
{
    if (is_undefined(_record_history))
        _record_history = true;

    var _browser = instance_find(objEditorAssetBrowser, 0);

    if (_browser == noone)
        return false;

    var _count = array_length(_browser.tile_layers);

    if (_index < 0 || _index >= _count)
        return false;

    // === СОЗДАНИЕ СНИМКА И ЗАПИСЬ В ИСТОРИЮ ===

    if (_record_history)
    {
        var _snapshot = scrEditorHistoryLayerCapture(_index);

        if (is_undefined(_snapshot))
            return false;

        if (!scrEditorHistoryPush("LAYER_DELETE", _snapshot, "FLOOR"))
            return false;
    }

    // === УДАЛЯЕМ ФИЗИЧЕСКИЕ СЛОИ ===

    var _tilemaps = _browser.tile_layers[_index].tilemaps;

    for (var i = 0; i < array_length(_tilemaps); i++)
    {
        var _layer_id = _tilemaps[i].layer_id;

        if (layer_exists(_layer_id))
            layer_destroy(_layer_id);
    }

    // === УДАЛЯЕМ ЛОГИЧЕСКИЙ СЛОЙ ===

    array_delete(_browser.tile_layers, _index, 1);

    var _new_count = array_length(_browser.tile_layers);

    // === ОБНОВЛЯЕМ АКТИВНЫЙ СЛОЙ ===

    if (_new_count <= 0)
    {
        _browser.active_layer = -1;
        _browser.layers_scroll = 0;
    }
    else
    {
        _browser.active_layer = clamp(_index, 0, _new_count - 1);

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
    }

    // === ОБНОВЛЯЕМ ГЛУБИНУ ОСТАВШИХСЯ СЛОЁВ ===

    for (var i = 0; i < _new_count; i++)
    {
        var _base_depth = -101 - i * 4;
        var _remaining_tilemaps = _browser.tile_layers[i].tilemaps;

        for (var j = 0; j < array_length(_remaining_tilemaps); j++)
        {
            var _remaining_layer_id = _remaining_tilemaps[j].layer_id;

            if (layer_exists(_remaining_layer_id))
                layer_depth(_remaining_layer_id, _base_depth - j);
        }
    }

    // === СБРОС СОСТОЯНИЙ ===

    _browser.last_layer_click = -1;
    _browser.rename_active = false;
    _browser.rename_layer_index = -1;

    return true;
}
