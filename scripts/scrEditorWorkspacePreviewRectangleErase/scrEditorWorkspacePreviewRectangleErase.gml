
/// @function scrEditorWorkspacePreviewRectangleErase(_x0, _y0, _x1, _y1)
/// @description Временно стирает клетки внутри прямоугольника, обрабатывая только изменившиеся области.

function scrEditorWorkspacePreviewRectangleErase(_x0, _y0, _x1, _y1)
{
    var _browser = instance_find(objEditorAssetBrowser, 0);

    if (_browser == noone) return;
    if (!tile_history_active) return;

    var _layer_index = tile_history_layer;

    if (_layer_index < 0 || _layer_index >= array_length(_browser.tile_layers))
        return;

    var _layer = _browser.tile_layers[_layer_index];

    if (_layer.locked || !_layer.visible)
        return;

    var _cols = floor(floor_width / grid_cell_size);
    var _rows = floor(floor_height / grid_cell_size);

    var _min_x = min(_x0, _x1);
    var _max_x = max(_x0, _x1);
    var _min_y = min(_y0, _y1);
    var _max_y = max(_y0, _y1);

    if (_max_x < 0 || _min_x >= _cols || _max_y < 0 || _min_y >= _rows)
    {
        scrEditorWorkspaceRestoreRectanglePreview();
        return;
    }

    _min_x = clamp(_min_x, 0, _cols - 1);
    _max_x = clamp(_max_x, 0, _cols - 1);
    _min_y = clamp(_min_y, 0, _rows - 1);
    _max_y = clamp(_max_y, 0, _rows - 1);

    // === ПРОВЕРКА ПРЕДЫДУЩЕГО ПРЕДПРОСМОТРА ===

    if (rectangle_preview_layer != -1 && rectangle_preview_layer != _layer_index)
        scrEditorWorkspaceRestoreRectanglePreview();

    if (!ds_exists(rectangle_preview_lookup, ds_type_grid) ||
        ds_grid_width(rectangle_preview_lookup) != _cols ||
        ds_grid_height(rectangle_preview_lookup) != _rows)
    {
        if (array_length(rectangle_preview_cells) > 0)
            scrEditorWorkspaceRestoreRectanglePreview();

        if (ds_exists(rectangle_preview_lookup, ds_type_grid))
            ds_grid_destroy(rectangle_preview_lookup);

        rectangle_preview_lookup = ds_grid_create(_cols, _rows);
        ds_grid_clear(rectangle_preview_lookup, 0);
    }

    var _new_preview = rectangle_preview_layer == -1;

    if (_new_preview)
        ds_grid_clear(rectangle_preview_lookup, 0);

    var _old_min_x = rectangle_preview_min_x;
    var _old_max_x = rectangle_preview_max_x;
    var _old_min_y = rectangle_preview_min_y;
    var _old_max_y = rectangle_preview_max_y;

    rectangle_preview_layer = _layer_index;

    var _tilemap_count = array_length(_layer.tilemaps);

    // === ОБЛАСТИ, ВЫШЕДШИЕ ИЗ ПРЯМОУГОЛЬНИКА ===

    var _restore_regions = [];

    if (_old_min_x != -1)
    {
        // Верхняя полоса
        var _ry1 = _old_min_y;
        var _ry2 = min(_old_max_y, _min_y - 1);

        if (_ry1 <= _ry2)
            array_push(_restore_regions, {
                x1: _old_min_x, x2: _old_max_x,
                y1: _ry1, y2: _ry2
            });

        // Нижняя полоса
        _ry1 = max(_old_min_y, _max_y + 1);
        _ry2 = _old_max_y;

        if (_ry1 <= _ry2)
            array_push(_restore_regions, {
                x1: _old_min_x, x2: _old_max_x,
                y1: _ry1, y2: _ry2
            });

        // Левая полоса
        var _rx1 = _old_min_x;
        var _rx2 = min(_old_max_x, _min_x - 1);

        _ry1 = max(_old_min_y, _min_y);
        _ry2 = min(_old_max_y, _max_y);

        if (_rx1 <= _rx2 && _ry1 <= _ry2)
            array_push(_restore_regions, {
                x1: _rx1, x2: _rx2,
                y1: _ry1, y2: _ry2
            });

        // Правая полоса
        _rx1 = max(_old_min_x, _max_x + 1);
        _rx2 = _old_max_x;

        if (_rx1 <= _rx2 && _ry1 <= _ry2)
            array_push(_restore_regions, {
                x1: _rx1, x2: _rx2,
                y1: _ry1, y2: _ry2
            });
    }

    // === ВОССТАНОВЛЕНИЕ ВЫШЕДШИХ КЛЕТОК ===

    for (var _restore_region_index = 0;
         _restore_region_index < array_length(_restore_regions);
         _restore_region_index++)
    {
        var _region = _restore_regions[_restore_region_index];

        for (var _restore_x = _region.x1; _restore_x <= _region.x2; _restore_x++)
        {
            for (var _restore_y = _region.y1; _restore_y <= _region.y2; _restore_y++)
            {
                var _lookup_index = ds_grid_get(
                    rectangle_preview_lookup,
                    _restore_x,
                    _restore_y
                );

                if (_lookup_index <= 0)
                    continue;

                var _entry = rectangle_preview_cells[_lookup_index - 1];

                if (!_entry.active)
                    continue;

                for (var _j = 0; _j < min(_tilemap_count, array_length(_entry.tile_data)); _j++)
                {
                    tilemap_set(
                        _layer.tilemaps[_j].tilemap_id,
                        _entry.tile_data[_j],
                        _restore_x,
                        _restore_y
                    );
                }

                _entry.active = false;
            }
        }
    }

    // === ОБЛАСТИ, ВОШЕДШИЕ В ПРЯМОУГОЛЬНИК ===

    var _process_regions = [];

    if (_old_min_x == -1)
    {
        array_push(_process_regions, {
            x1: _min_x, x2: _max_x,
            y1: _min_y, y2: _max_y
        });
    }
    else
    {
        // Верхняя полоса
        var _py1 = _min_y;
        var _py2 = min(_max_y, _old_min_y - 1);

        if (_py1 <= _py2)
            array_push(_process_regions, {
                x1: _min_x, x2: _max_x,
                y1: _py1, y2: _py2
            });

        // Нижняя полоса
        _py1 = max(_min_y, _old_max_y + 1);
        _py2 = _max_y;

        if (_py1 <= _py2)
            array_push(_process_regions, {
                x1: _min_x, x2: _max_x,
                y1: _py1, y2: _py2
            });

        // Левая полоса
        var _px1 = _min_x;
        var _px2 = min(_max_x, _old_min_x - 1);

        _py1 = max(_min_y, _old_min_y);
        _py2 = min(_max_y, _old_max_y);

        if (_px1 <= _px2 && _py1 <= _py2)
            array_push(_process_regions, {
                x1: _px1, x2: _px2,
                y1: _py1, y2: _py2
            });

        // Правая полоса
        _px1 = max(_min_x, _old_max_x + 1);
        _px2 = _max_x;

        if (_px1 <= _px2 && _py1 <= _py2)
            array_push(_process_regions, {
                x1: _px1, x2: _px2,
                y1: _py1, y2: _py2
            });
    }

    // === ОБРАБОТКА НОВЫХ КЛЕТОК ===

    for (var _process_region_index = 0;
         _process_region_index < array_length(_process_regions);
         _process_region_index++)
    {
        var _process_region = _process_regions[_process_region_index];

        for (var _process_x = _process_region.x1;
             _process_x <= _process_region.x2;
             _process_x++)
        {
            for (var _process_y = _process_region.y1;
                 _process_y <= _process_region.y2;
                 _process_y++)
            {
                var _lookup_index = ds_grid_get(
                    rectangle_preview_lookup,
                    _process_x,
                    _process_y
                );

                // Клетка уже имеет запись
                if (_lookup_index > 0)
                {
                    var _entry = rectangle_preview_cells[_lookup_index - 1];

                    if (_entry.active)
                        continue;

                    // Повторно стираем восстановленную клетку
                    for (var _j = 0; _j < min(_tilemap_count, array_length(_entry.tile_data)); _j++)
                    {
                        tilemap_set(
                            _layer.tilemaps[_j].tilemap_id,
                            0,
                            _process_x,
                            _process_y
                        );
                    }

                    _entry.active = true;
                    continue;
                }

                // Новая клетка
                scrEditorHistoryTileOperationCapture(_process_x, _process_y);

                var _tile_data = array_create(_tilemap_count, 0);

                for (var _j = 0; _j < _tilemap_count; _j++)
                {
                    var _map = _layer.tilemaps[_j].tilemap_id;

                    _tile_data[_j] = tilemap_get(
                        _map,
                        _process_x,
                        _process_y
                    );

                    tilemap_set(_map, 0, _process_x, _process_y);
                }

                array_push(rectangle_preview_cells, {
                    x: _process_x,
                    y: _process_y,
                    tile_data: _tile_data,
                    active: true
                });

                ds_grid_set(
                    rectangle_preview_lookup,
                    _process_x,
                    _process_y,
                    array_length(rectangle_preview_cells)
                );
            }
        }
    }

    // === СОХРАНЕНИЕ ГРАНИЦ ===

    rectangle_preview_min_x = _min_x;
    rectangle_preview_max_x = _max_x;
    rectangle_preview_min_y = _min_y;
    rectangle_preview_max_y = _max_y;
}
