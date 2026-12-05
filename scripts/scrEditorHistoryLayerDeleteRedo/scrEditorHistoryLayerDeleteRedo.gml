/// @function scrEditorHistoryLayerDeleteRedo(_data)
/// @description Повторяет удаление логического слоя.

function scrEditorHistoryLayerDeleteRedo(_data)
{
    return scrEditorAssetBrowserDeleteLayer(_data.index, false);
}