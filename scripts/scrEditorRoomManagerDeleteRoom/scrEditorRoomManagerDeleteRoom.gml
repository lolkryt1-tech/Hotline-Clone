
/// @function scrEditorRoomManagerDeleteRoom()
/// @description Удаляет текущий этаж, перенумеровывает оставшиеся этажи и обновляет переходы на них.

function scrEditorRoomManagerDeleteRoom()
{
    // === ПОЛУЧАЕМ МЕНЕДЖЕР ===

    var _manager = instance_find(objEditorRoomManager, 0);

    if (_manager == noone)
        return false;

    if (_manager.is_switching || !_manager.is_room_loaded)
        return false;

    if (_manager.level_name == "")
        return false;

    // === ПРОВЕРЯЕМ КОЛИЧЕСТВО ЭТАЖЕЙ ===

    var _room_count = array_length(_manager.rooms);

    if (_room_count <= 1)
        return false;

    // === ПОЛУЧАЕМ РАБОЧУЮ ОБЛАСТЬ ===

    var _workspace = instance_find(objEditorWorkspace, 0);

    if (_workspace == noone)
        return false;

    // === ЗАПОМИНАЕМ УДАЛЯЕМЫЙ ЭТАЖ ===

    var _delete_id = _manager.active_room_id;
    var _delete_index = _manager.active_room_index;

    if (_delete_index < 0 || _delete_index >= _room_count)
        return false;

    // === ВЫБИРАЕМ ЭТАЖ ДЛЯ ПЕРЕКЛЮЧЕНИЯ ===

    var _target_index = _delete_index - 1;

    // Если удаляется первый этаж,
    // выбираем следующий.

    if (_target_index < 0)
        _target_index = 1;

    var _target_room = _manager.rooms[_target_index];

    if (!_target_room.exists)
        return false;

    // === ЗАПОМИНАЕМ ПРЕЖНИЕ РАЗМЕРЫ ===

    var _old_width = _workspace.floor_width;
    var _old_height = _workspace.floor_height;

    // === УСТАНАВЛИВАЕМ РАЗМЕРЫ ЦЕЛЕВОГО ЭТАЖА ===

    if (!scrEditorRoomManagerSetFloorSize(_target_room))
        return false;

    // === ЗАГРУЖАЕМ ЦЕЛЕВОЙ ЭТАЖ ===

    var _loaded = scrEditorLoadTLS(
        _manager.level_name,
        _target_room.id
    );

    if (!_loaded)
    {
        _workspace.floor_width = _old_width;
        _workspace.floor_height = _old_height;

        return false;
    }

    // === ПОДГОТАВЛИВАЕМ НОВУЮ НУМЕРАЦИЮ ===

    var _old_ids = array_create(_room_count, "");
    var _new_ids = array_create(_room_count, "");

    var _new_index = 0;

    for (var i = 0; i < _room_count; i++)
    {
        if (i == _delete_index)
            continue;

        _old_ids[i] = _manager.rooms[i].id;
        _new_ids[i] = "lvl" + string(_new_index);

        _new_index++;
    }

    // === ПОДГОТАВЛИВАЕМ НОВЫЙ СПИСОК ЭТАЖЕЙ ===

    var _new_rooms = [];

    for (var i = 0; i < _room_count; i++)
    {
        if (i == _delete_index)
            continue;

        var _room = _manager.rooms[i];

        var _new_transitions = [];

        // === ОБНОВЛЯЕМ ПЕРЕХОДЫ ===

        for (var j = 0; j < array_length(_room.transitions); j++)
        {
            var _transition = _room.transitions[j];

            // Удаляем переходы на удаляемый этаж.

            if (_transition.target_floor_id == _delete_id)
                continue;

            // Находим новый ID целевого этажа.

            var _new_target_id = _transition.target_floor_id;

            for (var k = 0; k < _room_count; k++)
            {
                if (_old_ids[k] == _transition.target_floor_id)
                {
                    _new_target_id = _new_ids[k];
                    break;
                }
            }

            // Создаём переход с обновлённым ID.

            array_push(_new_transitions, {
                x: _transition.x,
                y: _transition.y,
                target_floor_id: _new_target_id,
                player_x: _transition.player_x,
                player_y: _transition.player_y,
                effector_x: _transition.effector_x,
                effector_y: _transition.effector_y
            });
        }

        // === ПРОВЕРЯЕМ НАЛИЧИЕ TLS ===

        var _old_file = _room.id + ".tls";

        var _file_exists = file_exists(
            game_save_id
            + "Levels/"
            + _manager.level_name
            + "/"
            + _old_file
        );

        // === ДОБАВЛЯЕМ ЭТАЖ В НОВЫЙ СПИСОК ===

        array_push(_new_rooms, {
            id: _new_ids[i],
            room_uid: _room.room_uid,
            name: _room.name,
            file: _new_ids[i] + ".tls",
            exists: _file_exists,

            width: _room.width,
            height: _room.height,

            transitions: _new_transitions
        });
    }

    // === ОПРЕДЕЛЯЕМ НОВЫЙ СТАРТОВЫЙ ЭТАЖ ===

    var _new_start_room_id = _manager.start_room_id;

    if (_new_start_room_id == _delete_id)
    {
        _new_start_room_id = _new_ids[_target_index];
    }
    else
    {
        for (var i = 0; i < _room_count; i++)
        {
            if (_old_ids[i] == _manager.start_room_id)
            {
                _new_start_room_id = _new_ids[i];
                break;
            }
        }
    }

    // === ПОДГОТАВЛИВАЕМ ВРЕМЕННЫЕ ИМЕНА ФАЙЛОВ ===

    var _directory = "Levels/"
        + _manager.level_name
        + "/";

    var _temp_files = array_create(_room_count, "");
    var _staged = array_create(_room_count, false);
    var _moved = array_create(_room_count, false);

    // === ПЕРЕМЕЩАЕМ TLS ВО ВРЕМЕННЫЕ ФАЙЛЫ ===

    for (var i = 0; i < _room_count; i++)
    {
        var _room = _manager.rooms[i];

        var _old_file = _room.id + ".tls";

        var _old_path = game_save_id
            + _directory
            + _old_file;

        if (!file_exists(_old_path))
            continue;

        var _temp_number = 0;
        var _temp_file = "";

        repeat (1000)
        {
            _temp_file = "__room_rename_"
                + string(_room.room_uid)
                + "_"
                + string(_temp_number)
                + ".tmp";

            if (!file_exists(game_save_id + _directory + _temp_file))
                break;

            _temp_number++;
        }

        if (file_exists(game_save_id + _directory + _temp_file))
        {
            show_debug_message(
                "ROOM MANAGER ERROR: Cannot create temporary TLS filename."
            );

            // Восстанавливаем ранее перемещённые файлы.

            for (var j = 0; j < i; j++)
            {
                if (_staged[j])
                {
                    file_rename(
                        game_save_id + _directory + _temp_files[j],
                        game_save_id + _directory + _manager.rooms[j].file
                    );
                }
            }

            _workspace.floor_width = _old_width;
            _workspace.floor_height = _old_height;

            scrEditorLoadTLS(
                _manager.level_name,
                _delete_id
            );

            return false;
        }

        if (!file_rename(
            _old_path,
            game_save_id + _directory + _temp_file
        ))
        {
            show_debug_message(
                "ROOM MANAGER ERROR: Cannot move TLS to temporary file."
            );

            // Восстанавливаем ранее перемещённые файлы.

            for (var j = 0; j < i; j++)
            {
                if (_staged[j])
                {
                    file_rename(
                        game_save_id + _directory + _temp_files[j],
                        game_save_id + _directory + _manager.rooms[j].file
                    );
                }
            }

            _workspace.floor_width = _old_width;
            _workspace.floor_height = _old_height;

            scrEditorLoadTLS(
                _manager.level_name,
                _delete_id
            );

            return false;
        }

        _temp_files[i] = _temp_file;
        _staged[i] = true;
    }

    // === ПЕРЕИМЕНОВЫВАЕМ ОСТАВШИЕСЯ TLS ===

    for (var i = 0; i < _room_count; i++)
    {
        // Удаляемый этаж не переносим обратно.

        if (i == _delete_index)
            continue;

        if (!_staged[i])
            continue;

        var _new_file = _new_ids[i] + ".tls";

        var _temp_path = game_save_id
            + _directory
            + _temp_files[i];

        var _new_path = game_save_id
            + _directory
            + _new_file;

        if (!file_rename(_temp_path, _new_path))
        {
            show_debug_message(
                "ROOM MANAGER ERROR: Cannot rename TLS file."
            );

            // Возвращаем уже переименованные файлы во временные имена.

            for (var j = 0; j < i; j++)
            {
                if (_moved[j])
                {
                    file_rename(
                        game_save_id + _directory + _new_ids[j] + ".tls",
                        game_save_id + _directory + _temp_files[j]
                    );
                }
            }

            // Восстанавливаем первоначальные имена всех файлов.

            for (var j = 0; j < _room_count; j++)
            {
                if (_staged[j])
                {
                    file_rename(
                        game_save_id + _directory + _temp_files[j],
                        game_save_id + _directory + _manager.rooms[j].file
                    );
                }
            }

            _workspace.floor_width = _old_width;
            _workspace.floor_height = _old_height;

            scrEditorLoadTLS(
                _manager.level_name,
                _delete_id
            );

            return false;
        }

        _moved[i] = true;
    }
	
	
    // === ОБНОВЛЯЕМ ROOM ID В ЗАГОЛОВКАХ TLS ===

    var _headers_rewritten = array_create(_room_count, false);

    for (var i = 0; i < _room_count; i++)
    {
        if (i == _delete_index)
            continue;

        if (!_staged[i])
            continue;

        var _rewritten = scrTLSRewriteRoomID(
            _manager.level_name,
            _new_ids[i],
            _old_ids[i],
            _new_ids[i]
        );

        if (!_rewritten)
        {
            show_debug_message(
                "ROOM MANAGER ERROR: Cannot rewrite TLS room ID."
            );

            // Возвращаем прежние ID уже изменённых заголовков.

            for (var j = 0; j < _room_count; j++)
            {
                if (_headers_rewritten[j])
                {
                    scrTLSRewriteRoomID(
                        _manager.level_name,
                        _new_ids[j],
                        _new_ids[j],
                        _old_ids[j]
                    );
                }
            }

            // Возвращаем файлы во временные имена.

            for (var j = 0; j < _room_count; j++)
            {
                if (_moved[j])
                {
                    file_rename(
                        game_save_id + _directory + _new_ids[j] + ".tls",
                        game_save_id + _directory + _temp_files[j]
                    );
                }
            }

            // Восстанавливаем первоначальные имена.

            for (var j = 0; j < _room_count; j++)
            {
                if (_staged[j])
                {
                    file_rename(
                        game_save_id + _directory + _temp_files[j],
                        game_save_id + _directory + _manager.rooms[j].file
                    );
                }
            }

            _workspace.floor_width = _old_width;
            _workspace.floor_height = _old_height;

            scrEditorLoadTLS(
                _manager.level_name,
                _delete_id
            );

            return false;
        }

        _headers_rewritten[i] = true;
    }


    // === СОХРАНЯЕМ ОБНОВЛЁННЫЙ LVL ===

    var _level_data = {
        name: _manager.level_name,
        start_room_id: _new_start_room_id,
        next_room_uid: _manager.next_room_uid,
        rooms: _new_rooms
    };

    var _level_saved = scrEditorSaveLVL(
        _manager.level_name,
        _level_data
    );

    if (!_level_saved)
    {
        show_debug_message(
            "ROOM MANAGER ERROR: Cannot save LVL after floor renumbering."
        );
		
        // Возвращаем прежние ID в заголовках TLS.

        for (var i = 0; i < _room_count; i++)
        {
            if (_headers_rewritten[i])
            {
                scrTLSRewriteRoomID(
                    _manager.level_name,
                    _new_ids[i],
                    _new_ids[i],
                    _old_ids[i]
                );
            }
        }


        // Возвращаем переименованные файлы во временные имена.

        for (var i = 0; i < _room_count; i++)
        {
            if (_moved[i])
            {
                file_rename(
                    game_save_id + _directory + _new_ids[i] + ".tls",
                    game_save_id + _directory + _temp_files[i]
                );
            }
        }

        // Восстанавливаем первоначальные имена файлов.

        for (var i = 0; i < _room_count; i++)
        {
            if (_staged[i])
            {
                file_rename(
                    game_save_id + _directory + _temp_files[i],
                    game_save_id + _directory + _manager.rooms[i].file
                );
            }
        }

        _workspace.floor_width = _old_width;
        _workspace.floor_height = _old_height;

        scrEditorLoadTLS(
            _manager.level_name,
            _delete_id
        );

        return false;
    }

    // === УДАЛЯЕМ ВРЕМЕННЫЙ ФАЙЛ УДАЛЁННОГО ЭТАЖА ===

    if (_staged[_delete_index])
    {
        file_delete(
            game_save_id
            + _directory
            + _temp_files[_delete_index]
        );
    }

    // === ОБНОВЛЯЕМ МЕНЕДЖЕР ===

    _manager.rooms = _new_rooms;

    var _new_active_index = _target_index;

    if (_delete_index > 0)
        _new_active_index = _delete_index - 1;
    else
        _new_active_index = 0;

    _manager.active_room_index = _new_active_index;
    _manager.active_room_id = _new_ids[_target_index];
    _manager.start_room_id = _new_start_room_id;

    // === ЗАГРУЗКА ИСТОРИИ АКТИВНОГО ЭТАЖА ===

	var _editor = instance_find(objLevelEditor, 0);

	if (_editor == noone)
	    return false;

	if (!scrEditorHistoryFloorLoad(_target_room.room_uid))
	    return false;

    return true;
}
