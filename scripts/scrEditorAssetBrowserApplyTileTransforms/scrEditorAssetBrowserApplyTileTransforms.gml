/// @function scrEditorAssetBrowserApplyTileTransforms()
/// @description Применяет трансформации к Tile Data.

function scrEditorAssetBrowserApplyTileTransforms(_tile_data, _browser)
{
    var _rotation_180 =
        _browser.tile_transform_rotation == 180
        || _browser.tile_transform_rotation == 270;

    var _rotation_90 =
        _browser.tile_transform_rotation == 90
        || _browser.tile_transform_rotation == 270;

    _tile_data = tile_set_flip(
        _tile_data,
        _browser.tile_transform_flip != _rotation_180
    );

    _tile_data = tile_set_mirror(
        _tile_data,
        _browser.tile_transform_mirror != _rotation_180
    );

    _tile_data = tile_set_rotate(
        _tile_data,
        _rotation_90
    );

    return _tile_data;
}