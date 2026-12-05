
/// @function scrEditorHistoryFloorLoad(_room_uid)
/// @description Загружает локальную историю этажа по его постоянному UID.

function scrEditorHistoryFloorLoad(_room_uid)
{
    var _timer_total = get_timer();

    var _editor = instance_find(objLevelEditor, 0);
    var _manager = instance_find(objEditorRoomManager, 0);

    if (_editor == noone || _manager == noone)
        return false;

    if (_room_uid <= 0)
        return false;

    var _history = _editor.editor_history;

    // === ПУТЬ К ФАЙЛУ ===

    var _path = game_save_id
        + "Levels/" + _manager.level_name
        + "/History/Floors/" + string(_room_uid)
        + "/history.dat";

    // === НОВЫЙ ЭТАЖ ===

    if (!file_exists(_path))
    {
        _history.actions = [];
        _history.position = 0;
        _history.active_room_uid = _room_uid;

        show_debug_message("========== HISTORY LOAD ==========");
        show_debug_message("Room UID: " + string(_room_uid));
        show_debug_message("No history file. Empty history created.");
        show_debug_message("TOTAL LOAD: " + string((get_timer() - _timer_total) / 1000) + " ms");
        show_debug_message("==================================");

        return true;
    }

    // === ЧТЕНИЕ ФАЙЛА ===

    var _timer_read = get_timer();

    var _timer_open = get_timer();

    var _file = file_text_open_read(_path);

    var _time_open = (get_timer() - _timer_open) / 1000;

    if (_file < 0)
        return false;

    var _timer_file_read = get_timer();

    var _json = file_text_read_string(_file);

    var _time_file_read = (get_timer() - _timer_file_read) / 1000;

    var _timer_close = get_timer();

    file_text_close(_file);

    var _time_close = (get_timer() - _timer_close) / 1000;

    var _time_read_total = (get_timer() - _timer_read) / 1000;

    if (_json == "")
        return false;

    // === JSON РАЗБОР ===

    var _timer_json = get_timer();

    var _loaded = json_parse(_json);

    var _time_json = (get_timer() - _timer_json) / 1000;

    if (!is_struct(_loaded))
        return false;

    // === ПРОВЕРКА СТРУКТУРЫ ===

    var _timer_validation = get_timer();

    if (!variable_struct_exists(_loaded, "version")
    || !variable_struct_exists(_loaded, "room_uid")
    || !variable_struct_exists(_loaded, "position")
    || !variable_struct_exists(_loaded, "actions"))
    {
        return false;
    }

    if (_loaded.version != 1)
        return false;

    if (_loaded.room_uid != _room_uid)
        return false;

    if (!is_array(_loaded.actions))
        return false;

    var _action_count = array_length(_loaded.actions);

    if (_loaded.position < 0 || _loaded.position > _action_count)
        return false;

    // === ПРОВЕРКА ДЕЙСТВИЙ ===

    for (var i = 0; i < _action_count; i++)
    {
        var _action = _loaded.actions[i];

        if (!is_struct(_action))
            return false;

        if (!variable_struct_exists(_action, "type")
        || !variable_struct_exists(_action, "data"))
        {
            return false;
        }

        if (!is_string(_action.type) || _action.type == "")
            return false;
    }

    var _time_validation = (get_timer() - _timer_validation) / 1000;

    // === ПРИМЕНЕНИЕ ИСТОРИИ ===

    var _timer_apply = get_timer();

    _history.actions = _loaded.actions;
    _history.position = _loaded.position;
    _history.active_room_uid = _room_uid;

    var _time_apply = (get_timer() - _timer_apply) / 1000;

    var _total_time = (get_timer() - _timer_total) / 1000;

    // === ВЫВОД РЕЗУЛЬТАТОВ ===

    show_debug_message("========== HISTORY LOAD ==========");
    show_debug_message("Room UID: " + string(_room_uid));
    show_debug_message("Actions: " + string(_action_count));
    show_debug_message("JSON size: " + string(string_length(_json)) + " characters");
    show_debug_message("File open: " + string(_time_open) + " ms");
    show_debug_message("File read: " + string(_time_file_read) + " ms");
    show_debug_message("File close: " + string(_time_close) + " ms");
    show_debug_message("Total file read: " + string(_time_read_total) + " ms");
    show_debug_message("JSON parse: " + string(_time_json) + " ms");
    show_debug_message("Validation: " + string(_time_validation) + " ms");
    show_debug_message("Apply: " + string(_time_apply) + " ms");
    show_debug_message("TOTAL LOAD: " + string(_total_time) + " ms");
    show_debug_message("==================================");

    return true;
}
