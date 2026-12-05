
/// @function scrEditorRoomManagerSwitch(_room_id)
/// @description Сохраняет текущий этаж и переключается на выбранный.

function scrEditorRoomManagerSwitch(_room_id)
{
    // === ПОЛУЧАЕМ МЕНЕДЖЕР ===

    var _manager = instance_find(objEditorRoomManager, 0);

    if (_manager == noone)
        return false;

    if (_manager.is_switching)
        return false;

    if (_manager.level_name == "")
        return false;

    // === НАХОДИМ ЦЕЛЕВОЙ ЭТАЖ ===

    var _target_index = -1;

    for (var i = 0; i < array_length(_manager.rooms); i++)
    {
        if (_manager.rooms[i].id == _room_id)
        {
            _target_index = i;
            break;
        }
    }

    if (_target_index == -1)
        return false;

    // === ПРОВЕРЯЕМ ТЕКУЩИЙ ЭТАЖ ===

    if (_manager.is_room_loaded)
    {
        if (_manager.active_room_id == _room_id)
            return true;
    }

    _manager.is_switching = true;

    // === ЗАПОМИНАЕМ ПРЕЖНИЙ ЭТАЖ ===

    var _old_room_id = _manager.active_room_id;
    var _old_room_index = _manager.active_room_index;
    var _old_start_room_id = _manager.start_room_id;

    var _old_room_uid = 0;

    if (_manager.is_room_loaded)
    {
        if (_old_room_index < 0
        || _old_room_index >= array_length(_manager.rooms))
        {
            _manager.is_switching = false;
            return false;
        }

        _old_room_uid = _manager.rooms[_old_room_index].room_uid;
    }

    // === ПОЛУЧАЕМ РАБОЧУЮ ОБЛАСТЬ ===

    var _workspace = instance_find(objEditorWorkspace, 0);

    if (_workspace == noone)
    {
        _manager.is_switching = false;
        return false;
    }

    var _old_width = _workspace.floor_width;
    var _old_height = _workspace.floor_height;

    // === СОХРАНЯЕМ ТЕКУЩИЙ ЭТАЖ ===

    if (_manager.is_room_loaded)
    {
        var _editor = instance_find(objLevelEditor, 0);

        if (_editor == noone)
        {
            _manager.is_switching = false;
            return false;
        }

        var _history = _editor.editor_history;

        if (_history.active_room_uid != _old_room_uid)
        {
            _manager.is_switching = false;
            return false;
        }

        if (!scrEditorHistoryFloorSave(_old_room_uid))
        {
            _manager.is_switching = false;
            return false;
        }

        var _saved = scrEditorSaveTLS(
            _manager.level_name,
            _old_room_id
        );

        if (!_saved)
        {
            _manager.is_switching = false;
            return false;
        }

        _manager.rooms[_old_room_index].exists = true;
    }

    // === ПОЛУЧАЕМ ЦЕЛЕВОЙ ЭТАЖ ===

    var _target_room = _manager.rooms[_target_index];
    var _target_room_uid = _target_room.room_uid;

    if (!_target_room.exists)
    {
        _manager.is_switching = false;
        return false;
    }

    // === УСТАНАВЛИВАЕМ РАЗМЕРЫ ЦЕЛЕВОГО ЭТАЖА ===

    if (!scrEditorRoomManagerSetFloorSize(_target_room))
    {
        _manager.is_switching = false;
        return false;
    }

    // === ЗАГРУЖАЕМ ЦЕЛЕВОЙ TLS ===

    var _loaded = scrEditorLoadTLS(
        _manager.level_name,
        _target_room.id
    );

    if (!_loaded)
    {
        _workspace.floor_width = _old_width;
        _workspace.floor_height = _old_height;

        _manager.is_switching = false;
        return false;
    }

    // === ЗАГРУЖАЕМ ИСТОРИЮ ЦЕЛЕВОГО ЭТАЖА ===

    if (!scrEditorHistoryFloorLoad(_target_room_uid))
    {
        // Возвращаем прежний TLS.

        if (_old_room_id != "")
        {
            scrEditorLoadTLS(
                _manager.level_name,
                _old_room_id
            );
        }

        _workspace.floor_width = _old_width;
        _workspace.floor_height = _old_height;

        _manager.is_switching = false;
        return false;
    }

    // === ПОДГОТАВЛИВАЕМ ДАННЫЕ LVL ===

    var _level_data = {
        name: _manager.level_name,
        start_room_id: _target_room.id,
        next_room_uid: _manager.next_room_uid,
        rooms: _manager.rooms
    };

    // === СОХРАНЯЕМ LVL ===

    var _level_saved = scrEditorSaveLVL(
        _manager.level_name,
        _level_data
    );

    if (!_level_saved)
    {
        // Возвращаем прежний TLS.

        if (_old_room_id != "")
        {
            scrEditorLoadTLS(
                _manager.level_name,
                _old_room_id
            );
        }

        _workspace.floor_width = _old_width;
        _workspace.floor_height = _old_height;

        // Возвращаем прежнюю историю.

        if (_old_room_uid > 0)
        {
            scrEditorHistoryFloorLoad(_old_room_uid);
        }

        _manager.is_switching = false;
        return false;
    }

    // === ОБНОВЛЯЕМ АКТИВНЫЙ ЭТАЖ ===

    _manager.active_room_index = _target_index;
    _manager.active_room_id = _target_room.id;
    _manager.start_room_id = _target_room.id;
    _manager.is_room_loaded = true;

    _manager.is_switching = false;

    return true;
}
