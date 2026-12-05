
/// @function scrEditorHistoryFloorSave(_room_uid)
/// @description Сохраняет локальную историю этажа по его постоянному UID.

function scrEditorHistoryFloorSave(_room_uid)
{
    var _timer_total = get_timer();

    var _editor = instance_find(objLevelEditor, 0);
    var _manager = instance_find(objEditorRoomManager, 0);

    if (_editor == noone || _manager == noone)
        return false;

    if (_room_uid <= 0)
        return false;

    var _history = _editor.editor_history;

    if (_history.active_room_uid != _room_uid)
        return false;

    // === ПУТИ И СОЗДАНИЕ ПАПОК ===

    var _timer_folders = get_timer();

    var _base_folder = game_save_id
        + "Levels/" + _manager.level_name + "/History";

    var _floors_folder = _base_folder + "/Floors";
    var _folder = _floors_folder + "/" + string(_room_uid);

    if (!directory_exists(_base_folder))
        directory_create(_base_folder);

    if (!directory_exists(_floors_folder))
        directory_create(_floors_folder);

    if (!directory_exists(_folder))
        directory_create(_folder);

    if (!directory_exists(_base_folder)
    || !directory_exists(_floors_folder)
    || !directory_exists(_folder))
    {
        return false;
    }

    var _time_folders = (get_timer() - _timer_folders) / 1000;

    // === ПОДГОТОВКА ДАННЫХ ===

    var _timer_prepare = get_timer();

    var _save_data = {
        version: 1,
        room_uid: _room_uid,
        position: _history.position,
        actions: _history.actions
    };

    var _time_prepare = (get_timer() - _timer_prepare) / 1000;

    // === JSON СЕРИАЛИЗАЦИЯ ===

    var _timer_json = get_timer();

    var _json = json_stringify(_save_data);

    var _time_json = (get_timer() - _timer_json) / 1000;

    if (_json == "")
        return false;

    // === ЗАПИСЬ ===

    var _path = _folder + "/history.dat";

    var _timer_open = get_timer();

    var _file = file_text_open_write(_path);

    var _time_open = (get_timer() - _timer_open) / 1000;

    if (_file < 0)
        return false;

    var _timer_write = get_timer();

    file_text_write_string(_file, _json);

    var _time_write = (get_timer() - _timer_write) / 1000;

    var _timer_close = get_timer();

    file_text_close(_file);

    var _time_close = (get_timer() - _timer_close) / 1000;

    var _total_time = (get_timer() - _timer_total) / 1000;

    // === ВЫВОД РЕЗУЛЬТАТОВ ===

    show_debug_message("========== HISTORY SAVE ==========");
    show_debug_message("Room UID: " + string(_room_uid));
    show_debug_message("Actions: " + string(array_length(_history.actions)));
    show_debug_message("JSON size: " + string(string_length(_json)) + " characters");
    show_debug_message("Folders: " + string(_time_folders) + " ms");
    show_debug_message("Prepare: " + string(_time_prepare) + " ms");
    show_debug_message("JSON stringify: " + string(_time_json) + " ms");
    show_debug_message("File open: " + string(_time_open) + " ms");
    show_debug_message("File write: " + string(_time_write) + " ms");
    show_debug_message("File close: " + string(_time_close) + " ms");
    show_debug_message("TOTAL SAVE: " + string(_total_time) + " ms");
    show_debug_message("==================================");

    return file_exists(_path);
}
