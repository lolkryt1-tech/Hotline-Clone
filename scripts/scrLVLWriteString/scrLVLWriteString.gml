/// @function scrLVLWriteString(_buffer, _value)
/// @description Записывает строку UTF-8 с длиной uint32.

function scrLVLWriteString(_buffer, _value)
{
    if (!is_string(_value))
        return false;

    var _length = string_byte_length(_value);

    if (_length < 0 || _length > 2147483647)
        return false;

    if (buffer_write(_buffer, buffer_u32, _length) != 0)
        return false;

    if (_length > 0)
    {
        if (buffer_write(_buffer, buffer_text, _value) != 0)
            return false;
    }

    return true;
}