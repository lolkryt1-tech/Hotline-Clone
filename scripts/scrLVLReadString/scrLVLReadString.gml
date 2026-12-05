/// @function scrLVLReadString(_buffer)
/// @description Читает строку UTF-8 с длиной uint32.

function scrLVLReadString(_buffer)
{
    var _remaining = buffer_get_size(_buffer) - buffer_tell(_buffer);

    if (_remaining < 4)
        return {success: false};

    var _length = buffer_read(_buffer, buffer_u32);

    // Ограничиваем длину одной строки 1 МБ.
    if (_length > 1048576)
        return {success: false};

    _remaining = buffer_get_size(_buffer) - buffer_tell(_buffer);

    if (_length > _remaining)
        return {success: false};

    if (_length == 0)
        return {
            success: true,
            value: ""
        };

    var _offset = buffer_tell(_buffer);
    var _temp = buffer_create(_length, buffer_fixed, 1);

    buffer_copy(
        _buffer,
        _offset,
        _length,
        _temp,
        0
    );

    buffer_seek(
        _buffer,
        buffer_seek_relative,
        _length
    );

    var _value;

    try
    {
        _value = buffer_read(_temp, buffer_text);
    }
    catch (_error)
    {
        buffer_delete(_temp);
        return {success: false};
    }

    buffer_delete(_temp);

    return {
        success: true,
        value: _value
    };
}