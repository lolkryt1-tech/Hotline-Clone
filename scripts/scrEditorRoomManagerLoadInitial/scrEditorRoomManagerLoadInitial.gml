
/// @function scrEditorRoomManagerLoadInitial()
/// @description Загружает стартовый этаж уровня или использует пустую рабочую область.

function scrEditorRoomManagerLoadInitial()
{
    // === ПОЛУЧАЕМ МЕНЕДЖЕР ===

    var _manager = instance_find(objEditorRoomManager, 0);

    if (_manager == noone)
        return false;

    if (array_length(_manager.rooms) <= 0)
        return false;

    if (_manager.is_room_loaded)
        return false;

    // === ПОЛУЧАЕМ СТАРТОВЫЙ ЭТАЖ ===

    var _room_index = _manager.active_room_index;

    if (_room_index < 0 || _room_index >= array_length(_manager.rooms))
        return false;

    var _room = _manager.rooms[_room_index];

    // === УСТАНАВЛИВАЕМ РАЗМЕРЫ ЭТАЖА ===

    if (!scrEditorRoomManagerSetFloorSize(_room))
        return false;

    // === ЕСЛИ TLS СУЩЕСТВУЕТ, ЗАГРУЖАЕМ ЕГО ===

    if (_room.exists)
    {
        var _loaded = scrEditorLoadTLS(
            _manager.level_name,
            _room.id
        );

        if (!_loaded)
            return false;
    }

    // === ОБНОВЛЯЕМ СОСТОЯНИЕ ===

    _manager.active_room_index = _room_index;
    _manager.active_room_id = _room.id;

    _manager.is_room_loaded = true;
    _manager.is_switching = false;

    return true;
}
