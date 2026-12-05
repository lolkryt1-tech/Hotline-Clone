// === UNDO DEBUG ===

if (keyboard_check_pressed(ord("Z")) && keyboard_check(vk_control))
{
    var _history = editor_history;

    show_debug_message("========== UNDO ==========");
    show_debug_message("Actions: " + string(array_length(_history.actions)));
    show_debug_message("Position: " + string(_history.position));
    show_debug_message("Handlers: " + string(array_length(_history.handlers)));

    if (_history.position > 0)
    {
        var _action = _history.actions[_history.position - 1];

        show_debug_message("Action type: " + string(_action.type));
    }

    var _result = scrEditorHistoryUndo();

    show_debug_message("Undo result: " + string(_result));
    show_debug_message("Position after: " + string(_history.position));
}

// === REDO ===

if (keyboard_check_pressed(ord("Y")) && keyboard_check(vk_control))
{
    scrEditorHistoryRedo();
}

// === ЗАПУСК ИГРЫ ===

if (keyboard_check_pressed(vk_f5))
{
    var _room_manager = instance_find(objEditorRoomManager, 0);

    if (_room_manager != noone && _room_manager.is_room_loaded)
    {
        var _saved = scrEditorSaveTLS(
            _room_manager.level_name,
            _room_manager.active_room_id
        );

        if (_saved)
        {
            global.startup_room = rmLevelEditorGamePlay;
            room_goto(Start);
        }
    }
}