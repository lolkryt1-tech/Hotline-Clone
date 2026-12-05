
/// @function scrGameRoomUnloadTLS(_manager)
/// @description Удаляет игровые Tilemap и слои загруженной комнаты.

function scrGameRoomUnloadTLS(_manager)
{
    if (!instance_exists(_manager))
        return false;

    // === УДАЛЕНИЕ ИГРОВЫХ СЛОЁВ ===

    for (var i = 0; i < array_length(_manager.tile_layers); i++)
    {
        var _layer_data = _manager.tile_layers[i];

        for (var j = 0; j < array_length(_layer_data.tilemaps); j++)
        {
            var _tilemap_data = _layer_data.tilemaps[j];

            if (is_struct(_tilemap_data))
            {
                var _layer_id = _tilemap_data.layer_id;

                if (layer_exists(_layer_id))
                {
                    layer_destroy(_layer_id);
                }
            }
        }
    }

    // === СБРОС ДАННЫХ КОМНАТЫ ===

    _manager.tile_layers = [];

    _manager.room_data = undefined;

    _manager.map_width = 0;
    _manager.map_height = 0;

    _manager.room_loaded = false;

    return true;
}
