
/// @function scrEditorHistoryPush(_type, _data, _scope)
/// @description Добавляет действие в локальную или глобальную историю.

function scrEditorHistoryPush(_type, _data, _scope)
{
    var _editor = instance_find(objLevelEditor, 0);

    if (_editor == noone)
        return false;

    if (_type == "")
        return false;

    if (argument_count < 3)
        _scope = "FLOOR";

    if (_scope != "FLOOR" && _scope != "GLOBAL")
        return false;

    var _history = _editor.editor_history;

    // === ПРОВЕРКА ОБРАБОТЧИКА ===

    var _handler_found = false;

    for (var i = 0; i < array_length(_history.handlers); i++)
    {
        if (_history.handlers[i].type == _type)
        {
            _handler_found = true;
            break;
        }
    }

    if (!_handler_found)
        return false;

    // === ГЛОБАЛЬНАЯ ИСТОРИЯ ===

    if (_scope == "GLOBAL")
    {
        if (!is_array(_history.global_actions))
            return false;

        // Удаляем отменённую ветку.
        if (_history.global_position < array_length(_history.global_actions))
        {
            array_resize(
                _history.global_actions,
                _history.global_position
            );
        }

        array_push(_history.global_actions, {
            type: _type,
            data: _data
        });

        _history.global_position = array_length(_history.global_actions);
    }
    // === ЛОКАЛЬНАЯ ИСТОРИЯ ЭТАЖА ===
    else
    {
        if (!is_array(_history.actions))
            return false;

        // Удаляем отменённую ветку.
        if (_history.position < array_length(_history.actions))
        {
            array_resize(
                _history.actions,
                _history.position
            );
        }

        array_push(_history.actions, {
            type: _type,
            data: _data
        });

        _history.position = array_length(_history.actions);
    }

    return true;
}
