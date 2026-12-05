
/// @function scrEditorHistoryGlobalUndo()
/// @description Отменяет последнее глобальное действие уровня.

function scrEditorHistoryGlobalUndo()
{
    var _editor = instance_find(objLevelEditor, 0);

    if (_editor == noone)
        return false;

    var _history = _editor.editor_history;

    if (_history.global_position <= 0)
        return false;

    var _action_index = _history.global_position - 1;
    var _action = _history.global_actions[_action_index];

    for (var i = 0; i < array_length(_history.handlers); i++)
    {
        var _handler = _history.handlers[i];

        if (_handler.type == _action.type)
        {
            if (!_handler.undo(_action.data))
                return false;

            _history.global_position -= 1;
            return true;
        }
    }

    return false;
}
