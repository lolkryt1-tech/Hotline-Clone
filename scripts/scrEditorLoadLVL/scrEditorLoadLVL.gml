
/// @function scrEditorLoadLVL(_level_name)
/// @description Загружает и полностью проверяет бинарный файл LVL.

function scrEditorLoadLVL(_level_name)
{
    // === ПРОВЕРКА ИМЕНИ ===

    if (!scrLVLValidateID(_level_name))
        return {
            success: false,
            error: "Invalid level name."
        };

    // === ПРОВЕРКА ФАЙЛА ===

    var _file_path = "Levels/"
        + _level_name
        + "/level.lvl";

    if (!file_exists(game_save_id + _file_path))
    {
        return {
            success: false,
            error: "Level file does not exist."
        };
    }

    var _buffer = buffer_load(_file_path);

    if (_buffer < 0)
    {
        return {
            success: false,
            error: "Cannot open level file."
        };
    }

    var _success = true;
    var _error_message = "";
    var _level_data = undefined;

    try
    {
        // === ПРОВЕРКА СИГНАТУРЫ ===

        if (buffer_get_size(_buffer) < 3)
        {
            _success = false;
            _error_message = "File is too small.";
        }

        if (_success)
        {
            var _signature_1 = buffer_read(_buffer, buffer_u8);
            var _signature_2 = buffer_read(_buffer, buffer_u8);
            var _signature_3 = buffer_read(_buffer, buffer_u8);

            if (_signature_1 != ord("L")
            || _signature_2 != ord("V")
            || _signature_3 != ord("L"))
            {
                _success = false;
                _error_message = "Invalid LVL signature.";
            }
        }

        // === НАЗВАНИЕ УРОВНЯ ===

        var _name_result;
        var _start_result;

        if (_success)
        {
            _name_result = scrLVLReadString(_buffer);

            if (!_name_result.success || _name_result.value == "")
            {
                _success = false;
                _error_message = "Invalid level name data.";
            }
        }

        // === СТАРТОВЫЙ ЭТАЖ ===

        if (_success)
        {
            _start_result = scrLVLReadString(_buffer);

            if (!_start_result.success
            || !scrLVLValidateID(_start_result.value))
            {
                _success = false;
                _error_message = "Invalid start floor ID.";
            }
        }

        // === СЛЕДУЮЩИЙ UID ЭТАЖА ===

        var _next_room_uid = 0;

        if (_success)
        {
            if (buffer_get_size(_buffer) - buffer_tell(_buffer) < 4)
            {
                _success = false;
                _error_message = "Missing next floor UID.";
            }
            else
            {
                _next_room_uid = buffer_read(_buffer, buffer_u32);

                if (_next_room_uid <= 0)
                {
                    _success = false;
                    _error_message = "Invalid next floor UID.";
                }
            }
        }

        // === КОЛИЧЕСТВО ЭТАЖЕЙ ===

        var _room_count = 0;

        if (_success)
        {
            if (buffer_get_size(_buffer) - buffer_tell(_buffer) < 4)
            {
                _success = false;
                _error_message = "Missing floor count.";
            }
            else
            {
                _room_count = buffer_read(_buffer, buffer_u32);

                var _remaining = buffer_get_size(_buffer) - buffer_tell(_buffer);

                // Минимальная запись этажа занимает 20 байт.
                if (_room_count <= 0 || _room_count > floor(_remaining / 20))
                {
                    _success = false;
                    _error_message = "Invalid floor count.";
                }
            }
        }

        // === ПОДГОТАВЛИВАЕМ ДАННЫЕ ===

        var _rooms = [];
        var _max_room_uid = 0;

        // === ЧИТАЕМ ЭТАЖИ ===

        for (var i = 0; i < _room_count && _success; i++)
        {
            // ID этажа.

            var _id_result = scrLVLReadString(_buffer);

            if (!_id_result.success
            || !scrLVLValidateID(_id_result.value))
            {
                _success = false;
                _error_message = "Invalid floor ID.";
                break;
            }

            var _room_id = _id_result.value;

            // Проверяем уникальность ID.

            for (var j = 0; j < array_length(_rooms); j++)
            {
                if (_rooms[j].id == _room_id)
                {
                    _success = false;
                    _error_message = "Duplicate floor ID: " + _room_id;
                    break;
                }
            }

            if (!_success)
                break;

            // === ЧИТАЕМ UID ЭТАЖА ===

            if (buffer_get_size(_buffer) - buffer_tell(_buffer) < 4)
            {
                _success = false;
                _error_message = "Missing floor UID: " + _room_id;
                break;
            }

            var _room_uid = buffer_read(_buffer, buffer_u32);

            if (_room_uid <= 0 || _room_uid >= _next_room_uid)
            {
                _success = false;
                _error_message = "Invalid floor UID: " + _room_id;
                break;
            }

            // Проверяем уникальность UID.

            for (var j = 0; j < array_length(_rooms); j++)
            {
                if (_rooms[j].room_uid == _room_uid)
                {
                    _success = false;
                    _error_message = "Duplicate floor UID: " + string(_room_uid);
                    break;
                }
            }

            if (!_success)
                break;

            if (_room_uid > _max_room_uid)
                _max_room_uid = _room_uid;

            // === РАЗМЕРЫ И КОЛИЧЕСТВО ПЕРЕХОДОВ ===

            if (buffer_get_size(_buffer) - buffer_tell(_buffer) < 12)
            {
                _success = false;
                _error_message = "Incomplete floor data: " + _room_id;
                break;
            }

            var _width = buffer_read(_buffer, buffer_s32);
            var _height = buffer_read(_buffer, buffer_s32);
            var _transition_count = buffer_read(_buffer, buffer_u32);

            if (_width <= 0 || _height <= 0)
            {
                _success = false;
                _error_message = "Invalid floor dimensions: " + _room_id;
                break;
            }

            // Минимальная запись перехода занимает 28 байт.

            var _remaining = buffer_get_size(_buffer) - buffer_tell(_buffer);

            if (_transition_count > floor(_remaining / 28))
            {
                _success = false;
                _error_message = "Invalid transition count: " + _room_id;
                break;
            }

            var _transitions = [];

            // === ЧИТАЕМ ПЕРЕХОДЫ ===

            for (var j = 0; j < _transition_count; j++)
            {
                if (buffer_get_size(_buffer) - buffer_tell(_buffer) < 8)
                {
                    _success = false;
                    _error_message = "Incomplete transition data: " + _room_id;
                    break;
                }

                var _x = buffer_read(_buffer, buffer_s32);
                var _y = buffer_read(_buffer, buffer_s32);

                var _target_result = scrLVLReadString(_buffer);

                if (!_target_result.success
                || !scrLVLValidateID(_target_result.value))
                {
                    _success = false;
                    _error_message = "Invalid transition target: " + _room_id;
                    break;
                }

                if (buffer_get_size(_buffer) - buffer_tell(_buffer) < 16)
                {
                    _success = false;
                    _error_message = "Incomplete transition coordinates: " + _room_id;
                    break;
                }

                var _player_x = buffer_read(_buffer, buffer_s32);
                var _player_y = buffer_read(_buffer, buffer_s32);
                var _effector_x = buffer_read(_buffer, buffer_s32);
                var _effector_y = buffer_read(_buffer, buffer_s32);

                array_push(_transitions, {
                    x: _x,
                    y: _y,

                    target_floor_id: _target_result.value,

                    player_x: _player_x,
                    player_y: _player_y,

                    effector_x: _effector_x,
                    effector_y: _effector_y
                });
            }

            if (!_success)
                break;

            array_push(_rooms, {
                id: _room_id,
                room_uid: _room_uid,
                name: _room_id,

                width: _width,
                height: _height,

                transitions: _transitions,

                file: _room_id + ".tls",
                exists: file_exists(
                    game_save_id
                    + "Levels/"
                    + _level_name
                    + "/"
                    + _room_id
                    + ".tls"
                )
            });
        }

        // === ПРОВЕРЯЕМ СЧЁТЧИК UID ===

        if (_success)
        {
            if (_next_room_uid <= _max_room_uid)
            {
                _success = false;
                _error_message = "Invalid next floor UID counter.";
            }
        }

        // === ПРОВЕРЯЕМ СТАРТОВЫЙ ЭТАЖ ===

        if (_success)
        {
            var _start_found = false;

            for (var i = 0; i < array_length(_rooms); i++)
            {
                if (_rooms[i].id == _start_result.value)
                {
                    _start_found = true;
                    break;
                }
            }

            if (!_start_found)
            {
                _success = false;
                _error_message = "Start floor does not exist.";
            }
        }

        // === ПРОВЕРЯЕМ ССЫЛКИ ПЕРЕХОДОВ ===

        if (_success)
        {
            for (var i = 0; i < array_length(_rooms); i++)
            {
                var _room = _rooms[i];

                for (var j = 0; j < array_length(_room.transitions); j++)
                {
                    var _transition = _room.transitions[j];
                    var _target_found = false;

                    for (var k = 0; k < array_length(_rooms); k++)
                    {
                        if (_rooms[k].id == _transition.target_floor_id)
                        {
                            _target_found = true;
                            break;
                        }
                    }

                    if (!_target_found)
                    {
                        _success = false;

                        _error_message =
                            "Unknown transition target "
                            + _transition.target_floor_id
                            + " in floor "
                            + _room.id;

                        break;
                    }
                }

                if (!_success)
                    break;
            }
        }

        // === ПРОВЕРЯЕМ КОНЕЦ ФАЙЛА ===

        if (_success)
        {
            if (buffer_tell(_buffer) != buffer_get_size(_buffer))
            {
                _success = false;
                _error_message = "Unexpected data at the end of LVL file.";
            }
        }

        // === СОБИРАЕМ РЕЗУЛЬТАТ ===

        if (_success)
        {
            _level_data = {
                name: _name_result.value,
                start_room_id: _start_result.value,
                next_room_uid: _next_room_uid,
                rooms: _rooms
            };
        }
    }
    catch (_error)
    {
        _success = false;
        _error_message = "Unexpected error while reading LVL file.";
    }

    buffer_delete(_buffer);

    // === ВОЗВРАЩАЕМ РЕЗУЛЬТАТ ===

    if (!_success)
    {
        show_debug_message("LVL LOAD ERROR: " + _error_message);

        return {
            success: false,
            error: _error_message
        };
    }

    show_debug_message("LVL LOAD: Level loaded successfully.");

    return {
        success: true,
        level_data: _level_data
    };
}
