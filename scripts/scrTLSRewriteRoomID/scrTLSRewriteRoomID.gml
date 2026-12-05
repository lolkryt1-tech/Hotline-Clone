
/// @function scrTLSRewriteRoomID(_level_name, _file_id, _expected_room_id, _new_room_id)
/// @description Изменяет room_id в заголовке TLS, сохраняя бинарные данные без изменений.

function scrTLSRewriteRoomID(_level_name, _file_id, _expected_room_id, _new_room_id)
{
    // === ПРОВЕРКА ИМЁН ===

    if (_level_name == ""
    || _file_id == ""
    || _expected_room_id == ""
    || _new_room_id == "")
        return false;

    var _invalid_chars = ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"];

    for (var i = 0; i < array_length(_invalid_chars); i++)
    {
        if (string_pos(_invalid_chars[i], _level_name) > 0)
            return false;

        if (string_pos(_invalid_chars[i], _file_id) > 0)
            return false;

        if (string_pos(_invalid_chars[i], _expected_room_id) > 0)
            return false;

        if (string_pos(_invalid_chars[i], _new_room_id) > 0)
            return false;
    }

    // === ПУТИ ФАЙЛОВ ===

    var _directory = "Levels/" + _level_name + "/";

    var _file_path = _directory + _file_id + ".tls";

    var _temp_file = _file_id + ".rewrite.tmp";
    var _backup_file = _file_id + ".rewrite.bak";

    var _temp_path = _directory + _temp_file;
    var _backup_path = _directory + _backup_file;

    // Не перезаписываем оставшиеся временные файлы.

    if (file_exists(game_save_id + _temp_path)
    || file_exists(game_save_id + _backup_path))
        return false;

    if (!file_exists(game_save_id + _file_path))
        return false;

    // === ОТКРЫВАЕМ TLS ===

    var _buffer = buffer_load(_file_path);

    if (_buffer < 0)
    {
        show_debug_message("TLS REWRITE: Cannot open source file.");
        return false;
    }

    // === ЧИТАЕМ ЗАГОЛОВОК ===

    var _json;

    try
    {
        _json = buffer_read(_buffer, buffer_string);
    }
    catch (_error)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS REWRITE: Cannot read header.");
        return false;
    }

    var _room_data;

    try
    {
        _room_data = json_parse(_json);
    }
    catch (_error)
    {
        buffer_delete(_buffer);
        show_debug_message("TLS REWRITE: Invalid JSON.");
        return false;
    }

    if (!is_struct(_room_data))
    {
        buffer_delete(_buffer);
        return false;
    }

    if (!variable_struct_exists(_room_data, "format")
    || !variable_struct_exists(_room_data, "version")
    || !variable_struct_exists(_room_data, "room_id"))
    {
        buffer_delete(_buffer);
        return false;
    }

    // === ПРОВЕРЯЕМ ФОРМАТ И ID ===

    if (_room_data.format != "TLS"
    || _room_data.version != 3
    || _room_data.room_id != _expected_room_id)
    {
        buffer_delete(_buffer);

        show_debug_message(
            "TLS REWRITE: Source room ID does not match."
        );

        return false;
    }

    // === ЗАПОМИНАЕМ ПОЗИЦИЮ БИНАРНЫХ ДАННЫХ ===

    var _source_offset = buffer_tell(_buffer);

    var _remaining_bytes = buffer_get_size(_buffer) - _source_offset;

    if (_remaining_bytes < 0)
    {
        buffer_delete(_buffer);
        return false;
    }

    // === ИЗМЕНЯЕМ ID В ЗАГОЛОВКЕ ===

    _room_data.room_id = _new_room_id;

    var _new_json = json_stringify(_room_data);

    // === СОЗДАЁМ НОВЫЙ BUFFER ===

    var _new_buffer = buffer_create(1, buffer_grow, 1);

    buffer_write(_new_buffer, buffer_string, _new_json);

    var _destination_offset = buffer_tell(_new_buffer);

    // Переносим бинарную часть без изменений.

    buffer_copy(
        _buffer,
        _source_offset,
        _remaining_bytes,
        _new_buffer,
        _destination_offset
    );

    buffer_delete(_buffer);

    // === СОХРАНЯЕМ ВРЕМЕННЫЙ ФАЙЛ ===

    buffer_save(_new_buffer, _temp_path);

    buffer_delete(_new_buffer);

    if (!file_exists(game_save_id + _temp_path))
    {
        show_debug_message(
            "TLS REWRITE: Temporary file was not created."
        );

        return false;
    }

    // === СОЗДАЁМ РЕЗЕРВНУЮ КОПИЮ ===

    if (!file_rename(
        game_save_id + _file_path,
        game_save_id + _backup_path
    ))
    {
        file_delete(game_save_id + _temp_path);

        show_debug_message(
            "TLS REWRITE: Cannot create backup file."
        );

        return false;
    }

    // === ЗАМЕНЯЕМ ИСХОДНЫЙ ФАЙЛ ===

    if (!file_rename(
        game_save_id + _temp_path,
        game_save_id + _file_path
    ))
    {
        // Восстанавливаем исходный файл.

        file_rename(
            game_save_id + _backup_path,
            game_save_id + _file_path
        );

        file_delete(game_save_id + _temp_path);

        show_debug_message(
            "TLS REWRITE: Cannot replace source file."
        );

        return false;
    }

    // === УДАЛЯЕМ РЕЗЕРВНУЮ КОПИЮ ===

    file_delete(game_save_id + _backup_path);

    show_debug_message(
        "TLS REWRITE: "
        + _expected_room_id
        + " -> "
        + _new_room_id
    );

    return true;
}
