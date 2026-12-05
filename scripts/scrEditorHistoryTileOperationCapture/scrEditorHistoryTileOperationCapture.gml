
/// @function scrEditorHistoryTileOperationCapture(_cell_x, _cell_y)
/// @description Сохраняет исходное состояние клетки один раз через быстрый поиск.

function scrEditorHistoryTileOperationCapture(_cell_x, _cell_y)
{
    var _workspace = instance_find(objEditorWorkspace, 0);
    var _browser = instance_find(objEditorAssetBrowser, 0);

    if (_workspace == noone || _browser == noone)
        return false;

    if (!_workspace.tile_history_active)
        return false;

    var _layer_index = _workspace.tile_history_layer;

    if (_layer_index < 0 || _layer_index >= array_length(_browser.tile_layers))
        return false;

    // === ПРОВЕРКА КООРДИНАТ ===

    if (_cell_x < 0 || _cell_y < 0)
        return false;

    if (!ds_exists(_workspace.tile_history_lookup, ds_type_grid))
        return false;

    if (_cell_x >= ds_grid_width(_workspace.tile_history_lookup) ||
        _cell_y >= ds_grid_height(_workspace.tile_history_lookup))
        return false;

    // === ПРОВЕРКА ПОВТОРНОГО СОХРАНЕНИЯ ===

    if (ds_grid_get(_workspace.tile_history_lookup, _cell_x, _cell_y) == 1)
        return true;

    // === СОХРАНЕНИЕ ИСХОДНОГО СОСТОЯНИЯ ===

    var _snapshot = scrEditorHistoryCaptureTileCell(
        _layer_index,
        _cell_x,
        _cell_y
    );

    if (is_undefined(_snapshot))
        return false;

    array_push(_workspace.tile_history_cells, {
        x: _cell_x,
        y: _cell_y,
        before: _snapshot.tile_data,
        after: []
    });

    // Помечаем клетку как сохранённую
    ds_grid_set(_workspace.tile_history_lookup, _cell_x, _cell_y, 1);

    return true;
}
