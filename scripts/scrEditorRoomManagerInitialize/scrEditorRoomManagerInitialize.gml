
/// @function scrEditorRoomManagerInitialize(_level_name)
/// @description Инициализирует список этажей из бинарного файла LVL или создаёт первый этаж.

function scrEditorRoomManagerInitialize(_level_name)
{
    if (_level_name == "")
        return false;

    var _manager = instance_find(objEditorRoomManager, 0);

    if (_manager == noone)
        return false;

    // === ПУТЬ К ПАПКЕ УРОВНЯ ===

    var _levels_directory = "Levels/";
    var _directory = _levels_directory + _level_name + "/";

    if (!directory_exists(game_save_id + _levels_directory))
        directory_create(_levels_directory);

    if (!directory_exists(game_save_id + _directory))
        directory_create(_directory);

    if (!directory_exists(game_save_id + _directory))
        return false;

    // === СБРАСЫВАЕМ СОСТОЯНИЕ МЕНЕДЖЕРА ===

    _manager.level_name = _level_name;
    _manager.rooms = [];

    _manager.active_room_index = -1;
    _manager.active_room_id = "";
    _manager.start_room_id = "";

    _manager.next_room_uid = 1;

    _manager.is_room_loaded = false;
    _manager.is_switching = false;

    // === ЗАГРУЖАЕМ ДАННЫЕ УРОВНЯ ===

    var _result = scrEditorLoadLVL(_level_name);
    var _level_data;

    // === ЕСЛИ LVL ЕЩЁ НЕ СУЩЕСТВУЕТ ===

    if (!_result.success)
    {
        if (_result.error != "Level file does not exist.")
        {
            show_debug_message(
                "ROOM MANAGER ERROR: " + _result.error
            );

            return false;
        }

        // === ПОЛУЧАЕМ РАБОЧУЮ ОБЛАСТЬ ===

        var _workspace = instance_find(objEditorWorkspace, 0);

        if (_workspace == noone)
        {
            show_debug_message(
                "ROOM MANAGER ERROR: Editor workspace not found."
            );

            return false;
        }

        // === СОЗДАЁМ ПЕРВЫЙ ЭТАЖ ===

        var _first_room = {
            id: "lvl0",
            room_uid: 1,
            name: "lvl0",

            width: _workspace.floor_width,
            height: _workspace.floor_height,

            transitions: []
        };

        _level_data = {
            name: _level_name,
            start_room_id: "lvl0",
            next_room_uid: 2,
            rooms: [_first_room]
        };

        // === СОХРАНЯЕМ НОВЫЙ LVL ===

        if (!scrEditorSaveLVL(_level_name, _level_data))
        {
            show_debug_message(
                "ROOM MANAGER ERROR: Cannot create initial LVL file."
            );

            return false;
        }

        show_debug_message(
            "ROOM MANAGER: Created initial floor = lvl0"
        );
    }
    else
    {
        _level_data = _result.level_data;
    }

    // === ВОССТАНАВЛИВАЕМ СЧЁТЧИК UID ===

    _manager.next_room_uid = _level_data.next_room_uid;

    // === ФОРМИРУЕМ СПИСОК ЭТАЖЕЙ ===

    for (var i = 0; i < array_length(_level_data.rooms); i++)
    {
        var _room = _level_data.rooms[i];

        var _file = _room.id + ".tls";

        var _exists = file_exists(
            game_save_id + _directory + _file
        );

        array_push(_manager.rooms, {
            id: _room.id,
            room_uid: _room.room_uid,
            name: _room.name,
            file: _file,
            exists: _exists,

            width: _room.width,
            height: _room.height,

            transitions: _room.transitions
        });

        show_debug_message(
            "ROOM MANAGER: Floor loaded from LVL = " + _room.id
        );
    }

    // === ВЫБИРАЕМ СТАРТОВЫЙ ЭТАЖ ===

    var _start_room_id = _level_data.start_room_id;

    _manager.start_room_id = _start_room_id;

    for (var i = 0; i < array_length(_manager.rooms); i++)
    {
        if (_manager.rooms[i].id == _start_room_id)
        {
            _manager.active_room_index = i;
            _manager.active_room_id = _start_room_id;
            break;
        }
    }

    if (_manager.active_room_index == -1)
    {
        show_debug_message(
            "ROOM MANAGER ERROR: Start floor not found."
        );

        return false;
    }

    _manager.is_switching = false;

    // === ЗАГРУЖАЕМ ИСТОРИЮ СТАРТОВОГО ЭТАЖА ===

    var _active_room_uid = _manager.rooms[
        _manager.active_room_index
    ].room_uid;

    if (!scrEditorHistoryFloorLoad(_active_room_uid))
    {
        show_debug_message(
            "ROOM MANAGER ERROR: Cannot load initial floor history."
        );

        return false;
    }

    show_debug_message(
        "ROOM MANAGER: Floors loaded from LVL = "
        + string(array_length(_manager.rooms))
    );

    show_debug_message(
        "ROOM MANAGER: Start floor = " + _manager.active_room_id
    );

    return true;
}
