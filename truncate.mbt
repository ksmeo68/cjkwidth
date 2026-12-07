///|
fn truncate_line(line : String, max_width : Int32, ellipsis : String) -> String {
  if max_width <= 0 {
    return ""
  }
  if width(line) <= max_width {
    return line
  }
  let mark = if width(ellipsis) > max_width {
    truncate_line(ellipsis, max_width, "")
  } else {
    ellipsis
  }
  let budget = max_width - width(mark)
  let chars = chars_of(line)
  let mut used = 0
  let mut end = 0
  for i in 0..<chars.length() {
    let columns = char_width(chars[i])
    if used + columns > budget {
      break
    }
    used = used + columns
    end = i + 1
  }
  slice_chars(chars, 0, end) + mark
}

///|
/// 按显示宽度截断每一行。放不下的字符整字丢掉，不会留下半个汉字。
///
/// 省略号占用目标宽度。省略号本身比目标更宽时，会先把省略号截到目标宽度。
/// `max_width <= 0` 时每一行都变成空字符串，行数保持不变。
pub fn truncate(
  text : String,
  max_width : Int32,
  ellipsis~ : String = "",
) -> String {
  each_line(text, fn(line) { truncate_line(line, max_width, ellipsis) })
}
