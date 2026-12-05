
/// @function scrEditorHistoryTileOperationBegin(_layer_index)
/// @description Начинает общую операцию изменения Tilemap.

function scrEditorHistoryTileOperationBegin(_layer_index)
{
    var _workspace = instance_find(objEditorWorkspace, 0);
    var _browser = instance_find(objEditorAssetBrowser, 0);

    if (_workspace == noone || _browser == noone)
        return false;

    if (_workspace.tile_history_active)
        return false;

    if (_layer_index < 0 || _layer_index >= array_length(_browser.tile_layers))
        return false;

    var _cols = floor(_workspace.floor_width / _workspace.grid_cell_size);
    var _rows = floor(_workspace.floor_height / _workspace.grid_cell_size);

    if (_cols <= 0 || _rows <= 0)
        return false;

    // === СОЗДАНИЕ СЕТКИ БЫСТРОГО ПОИСКА ===

    if (ds_exists(_workspace.tile_history_lookup, ds_type_grid))
        ds_grid_destroy(_workspace.tile_history_lookup);

    _workspace.tile_history_lookup = ds_grid_create(_cols, _rows);
    ds_grid_clear(_workspace.tile_history_lookup, 0);

    // === НАЧАЛО ОПЕРАЦИИ ===

    _workspace.tile_history_active = true;
    _workspace.tile_history_layer = _layer_index;
    _workspace.tile_history_cells = [];

    return true;
}
