
/// @function scrEditorHistoryLayerCapture(_index)
/// @description Создаёт разреженный снимок логического слоя для Undo/Redo.

function scrEditorHistoryLayerCapture(_index)
{
    var _browser = instance_find(objEditorAssetBrowser, 0);
    var _workspace = instance_find(objEditorWorkspace, 0);

    if (_browser == noone || _workspace == noone)
        return undefined;

    var _layer_count = array_length(_browser.tile_layers);

    if (_index < 0 || _index >= _layer_count)
        return undefined;

    var _layer = _browser.tile_layers[_index];

    var _map_width = _workspace.floor_width div 16;
    var _map_height = _workspace.floor_height div 16;

    var _tilemap_count = array_length(_layer.tilemaps);
    var _cells = [];

    // === СОХРАНЕНИЕ ЗАНЯТЫХ КЛЕТОК ===

	for (var _cell_y = 0; _cell_y < _map_height; _cell_y++)
	{
	    for (var _cell_x = 0; _cell_x < _map_width; _cell_x++)
	    {
	        var _tile_data = array_create(_tilemap_count, 0);
	        var _has_data = false;

	        for (var i = 0; i < _tilemap_count; i++)
	        {
	            var _map = _layer.tilemaps[i].tilemap_id;
	            var _data = tilemap_get(_map, _cell_x, _cell_y);

	            _tile_data[i] = _data;

	            if (_data != 0)
	                _has_data = true;
	        }

	        if (_has_data)
	        {
	            array_push(_cells, {
	                x: _cell_x,
	                y: _cell_y,
	                tile_data: _tile_data
	            });
	        }
	    }
	}

    // === ФОРМИРОВАНИЕ СНИМКА ===

    return {
        index: _index,

        uid: _layer.uid,
        name: _layer.name,

        visible: _layer.visible,
        locked: _layer.locked,

        map_width: _map_width,
        map_height: _map_height,

        tilemap_count: _tilemap_count,
        cells: _cells
    };
}
