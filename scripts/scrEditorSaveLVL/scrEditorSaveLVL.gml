
/// @function scrEditorSaveLVL(_level_name, _level_data)
/// @description Проверяет данные уровня и сохраняет их в бинарный файл LVL.

function scrEditorSaveLVL(_level_name, _level_data)
{
    // === ПРОВЕРКА ИМЕНИ УРОВНЯ ===

    if (!scrLVLValidateID(_level_name))
        return false;

    // === ПРОВЕРКА СТРУКТУРЫ ===

    if (!is_struct(_level_data))
        return false;

    if (!variable_struct_exists(_level_data, "name"))
        return false;

    if (!variable_struct_exists(_level_data, "start_room_id"))
        return false;

    if (!variable_struct_exists(_level_data, "rooms"))
        return false;

    if (!variable_struct_exists(_level_data, "next_room_uid"))
        return false;

    if (!is_string(_level_data.name) || !scrLVLValidateID(_level_data.name))
        return false;

    if (!scrLVLValidateID(_level_data.start_room_id))
        return false;

    if (!is_array(_level_data.rooms))
        return false;

    // === ПРОВЕРКА СЧЁТЧИКА UID ===

    var _next_room_uid = _level_data.next_room_uid;

    if ((!is_real(_next_room_uid) && !is_int32(_next_room_uid) && !is_int64(_next_room_uid)) ||
        _next_room_uid != floor(_next_room_uid))
        return false;

    if (_next_room_uid <= 0 || _next_room_uid > 4294967295)
        return false;

    var _rooms = _level_data.rooms;
    var _room_count = array_length(_rooms);

    if (_room_count <= 0 || _room_count > 2147483647)
        return false;

    // === ПРОВЕРКА ЭТАЖЕЙ ===

    var _start_found = false;
    var _max_room_uid = 0;

    for (var i = 0; i < _room_count; i++)
    {
        var _room = _rooms[i];

        if (!is_struct(_room))
            return false;

        if (!variable_struct_exists(_room, "id"))
            return false;

        if (!variable_struct_exists(_room, "room_uid"))
            return false;

        if (!variable_struct_exists(_room, "width"))
            return false;

        if (!variable_struct_exists(_room, "height"))
            return false;

        if (!variable_struct_exists(_room, "transitions"))
            return false;

        if (!scrLVLValidateID(_room.id))
            return false;

        if (_room.id == _level_data.start_room_id)
            _start_found = true;

        // === ПРОВЕРКА UID ===

        var _room_uid = _room.room_uid;

        if ((!is_real(_room_uid) && !is_int32(_room_uid) && !is_int64(_room_uid)) ||
            _room_uid != floor(_room_uid))
            return false;

        if (_room_uid <= 0 || _room_uid >= _next_room_uid)
            return false;

        if (_room_uid > _max_room_uid)
            _max_room_uid = _room_uid;

        // === ПРОВЕРКА РАЗМЕРОВ ===

        if ((!is_real(_room.width) && !is_int32(_room.width) && !is_int64(_room.width)) ||
            (!is_real(_room.height) && !is_int32(_room.height) && !is_int64(_room.height)))
            return false;

        if (_room.width <= 0 || _room.height <= 0)
            return false;

        if (_room.width != floor(_room.width) ||
            _room.height != floor(_room.height))
            return false;

        if (_room.width > 2147483647 ||
            _room.height > 2147483647)
            return false;

        // === ПРОВЕРКА МАССИВА ПЕРЕХОДОВ ===

        if (!is_array(_room.transitions))
            return false;
    }

    if (!_start_found)
        return false;

    // === ПРОВЕРКА УНИКАЛЬНОСТИ ID ЭТАЖЕЙ И UID ===

    for (var i = 0; i < _room_count; i++)
    {
        for (var j = i + 1; j < _room_count; j++)
        {
            if (_rooms[i].id == _rooms[j].id)
                return false;

            if (_rooms[i].room_uid == _rooms[j].room_uid)
                return false;
        }
    }

    // === ПРОВЕРКА СЧЁТЧИКА UID ===

    if (_next_room_uid <= _max_room_uid)
        return false;

    // === ПРОВЕРКА ПЕРЕХОДОВ ===

    for (var i = 0; i < _room_count; i++)
    {
        var _room = _rooms[i];
        var _transitions = _room.transitions;

        for (var j = 0; j < array_length(_transitions); j++)
        {
            var _transition = _transitions[j];

            if (!is_struct(_transition))
                return false;

            if (!variable_struct_exists(_transition, "x"))
                return false;

            if (!variable_struct_exists(_transition, "y"))
                return false;

            if (!variable_struct_exists(_transition, "target_floor_id"))
                return false;

            if (!variable_struct_exists(_transition, "player_x"))
                return false;

            if (!variable_struct_exists(_transition, "player_y"))
                return false;

            if (!variable_struct_exists(_transition, "effector_x"))
                return false;

            if (!variable_struct_exists(_transition, "effector_y"))
                return false;

            if (!scrLVLValidateID(_transition.target_floor_id))
                return false;

            // === ПРОВЕРКА КООРДИНАТ ===

            var _values = [
                _transition.x,
                _transition.y,
                _transition.player_x,
                _transition.player_y,
                _transition.effector_x,
                _transition.effector_y
            ];

            for (var k = 0; k < array_length(_values); k++)
            {
                if (!is_real(_values[k]) && !is_int32(_values[k]) && !is_int64(_values[k]))
                    return false;

                if (_values[k] != floor(_values[k]))
                    return false;

                if (_values[k] < -2147483648 ||
                    _values[k] > 2147483647)
                    return false;
            }

            // === ПРОВЕРКА СУЩЕСТВОВАНИЯ ЦЕЛЕВОГО ЭТАЖА ===

            var _target_found = false;

            for (var k = 0; k < _room_count; k++)
            {
                if (_rooms[k].id == _transition.target_floor_id)
                {
                    _target_found = true;
                    break;
                }
            }

            if (!_target_found)
                return false;
        }
    }

    // === СОЗДАНИЕ ПАПКИ ===

    var _directory = "Levels/" + _level_name;

    if (!directory_exists(game_save_id + _directory))
        directory_create(game_save_id + _directory);

    if (!directory_exists(game_save_id + _directory))
        return false;

    // === СОЗДАНИЕ БУФЕРА ===

    var _buffer = buffer_create(1, buffer_grow, 1);
    var _write_success = true;

    // === СИГНАТУРА ===

    buffer_write(_buffer, buffer_text, "LVL");

    // === НАЗВАНИЕ УРОВНЯ ===

    if (!scrLVLWriteString(_buffer, _level_data.name))
        _write_success = false;

    // === ПОСЛЕДНИЙ ОТКРЫТЫЙ ЭТАЖ ===

    if (_write_success)
    {
        if (!scrLVLWriteString(_buffer, _level_data.start_room_id))
            _write_success = false;
    }

    // === СЛЕДУЮЩИЙ UID ЭТАЖА ===

    if (_write_success)
        buffer_write(_buffer, buffer_u32, _next_room_uid);

    // === КОЛИЧЕСТВО ЭТАЖЕЙ ===

    if (_write_success)
        buffer_write(_buffer, buffer_u32, _room_count);

    // === ЗАПИСЬ ЭТАЖЕЙ ===

    for (var i = 0; i < _room_count && _write_success; i++)
    {
        var _room = _rooms[i];
        var _transitions = _room.transitions;
        var _transition_count = array_length(_transitions);

        // ID этажа

        if (!scrLVLWriteString(_buffer, _room.id))
        {
            _write_success = false;
            break;
        }

        // UID этажа

        buffer_write(_buffer, buffer_u32, _room.room_uid);

        // Размеры этажа

        buffer_write(_buffer, buffer_s32, _room.width);
        buffer_write(_buffer, buffer_s32, _room.height);

        // Количество переходов

        buffer_write(_buffer, buffer_u32, _transition_count);

        // === ЗАПИСЬ ПЕРЕХОДОВ ===

        for (var j = 0; j < _transition_count; j++)
        {
            var _transition = _transitions[j];

            buffer_write(_buffer, buffer_s32, _transition.x);
            buffer_write(_buffer, buffer_s32, _transition.y);

            if (!scrLVLWriteString(_buffer, _transition.target_floor_id))
            {
                _write_success = false;
                break;
            }

            buffer_write(_buffer, buffer_s32, _transition.player_x);
            buffer_write(_buffer, buffer_s32, _transition.player_y);

            buffer_write(_buffer, buffer_s32, _transition.effector_x);
            buffer_write(_buffer, buffer_s32, _transition.effector_y);
        }
    }

    // === СОХРАНЕНИЕ ФАЙЛА ===

    var _path = game_save_id + _directory + "/level.lvl";

    if (_write_success)
    {
        buffer_save(_buffer, _path);

        if (!file_exists(_path))
            _write_success = false;
    }

    buffer_delete(_buffer);

    // === РЕЗУЛЬТАТ ===

    if (!_write_success)
        return false;

    return true;
}
