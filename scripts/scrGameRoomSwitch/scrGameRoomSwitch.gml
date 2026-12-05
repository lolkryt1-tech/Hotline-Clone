
/// @function scrGameRoomSwitch(_room_id)
/// @description Переключает игровую TLS-комнату.

function scrGameRoomSwitch(_room_id)
{
    // === ПОЛУЧАЕМ ИГРОВОЙ МЕНЕДЖЕР ===

    var _manager = instance_find(objGameRoomManager, 0);

    if (_manager == noone)
        return false;

    if (_manager.loading)
        return false;

    if (_manager.level_name == "")
        return false;

    // === ПРОВЕРЯЕМ ТЕКУЩУЮ КОМНАТУ ===

    if (_manager.room_loaded)
    {
        if (_manager.room_id == _room_id)
            return true;
    }

    // === ЗАГРУЖАЕМ ЦЕЛЕВУЮ КОМНАТУ ===

    var _loaded = scrGameRoomLoadTLS(
        _manager.level_name,
        _room_id
    );

    if (!_loaded)
        return false;

    return true;
}
