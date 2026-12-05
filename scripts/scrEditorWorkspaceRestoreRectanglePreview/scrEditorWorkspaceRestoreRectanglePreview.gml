
/// @function scrEditorWorkspaceRestoreRectanglePreview()
/// @description Восстанавливает временно удалённые тайлы и сбрасывает состояние предпросмотра.

function scrEditorWorkspaceRestoreRectanglePreview()
{
    if (array_length(rectangle_preview_cells) > 0)
    {
        var _browser = instance_find(objEditorAssetBrowser, 0);

        if (_browser != noone)
        {
            var _layer_index = rectangle_preview_layer;

            if (_layer_index >= 0 && _layer_index < array_length(_browser.tile_layers))
            {
                var _layer = _browser.tile_layers[_layer_index];
                var _tilemap_count = array_length(_layer.tilemaps);

                // === ВОССТАНОВЛЕНИЕ АКТИВНЫХ КЛЕТОК ===

                for (var i = 0; i < array_length(rectangle_preview_cells); i++)
                {
                    var _cell = rectangle_preview_cells[i];

                    if (!_cell.active)
                        continue;

                    var _restore_count = min(
                        _tilemap_count,
                        array_length(_cell.tile_data)
                    );

                    for (var j = 0; j < _restore_count; j++)
                    {
                        tilemap_set(
                            _layer.tilemaps[j].tilemap_id,
                            _cell.tile_data[j],
                            _cell.x,
                            _cell.y
                        );
                    }
                }
            }
        }
    }

    // === СБРОС СОСТОЯНИЯ ===

    rectangle_preview_cells = [];

    if (ds_exists(rectangle_preview_lookup, ds_type_grid))
        ds_grid_clear(rectangle_preview_lookup, 0);

    rectangle_preview_layer = -1;

    rectangle_preview_min_x = -1;
    rectangle_preview_max_x = -1;
    rectangle_preview_min_y = -1;
    rectangle_preview_max_y = -1;
}
