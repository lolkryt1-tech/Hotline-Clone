
/// @function scrEditorHistoryGlobalClear()
/// @description Очищает глобальную историю уровня.

function scrEditorHistoryGlobalClear()
{
    var _editor = instance_find(objLevelEditor, 0);

    if (_editor == noone)
        return false;

    var _history = _editor.editor_history;

    _history.global_actions = [];
    _history.global_position = 0;

    return true;
}
