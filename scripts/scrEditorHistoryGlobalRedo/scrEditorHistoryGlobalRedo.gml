
/// @function scrEditorHistoryGlobalRedo()
/// @description Повторяет следующее глобальное действие уровня.

function scrEditorHistoryGlobalRedo()
{
    var _editor = instance_find(objLevelEditor, 0);

    if (_editor == noone)
        return false;

    var _history = _editor.editor_history;

    if (_history.global_position >= array_length(_history.global_actions))
        return false;

    var _action = _history.global_actions[_history.global_position];

    for (var i = 0; i < array_length(_history.handlers); i++)
    {
        var _handler = _history.handlers[i];

        if (_handler.type == _action.type)
        {
            if (!_handler.redo(_action.data))
                return false;

            _history.global_position += 1;
            return true;
        }
    }

    return false;
}
