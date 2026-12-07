///|
/// 按显示宽度补齐一行时，多出来的列放在哪一侧。
pub(all) enum Align {
  /// 文本靠左，填充在右侧。
  Left
  /// 文本靠右，填充在左侧。
  Right
  /// 两侧分摊。列数为奇数时，右侧多一列。
  Center
}

///|
fn repeat_columns(columns : Int32, fill : Char) -> String {
  if columns <= 0 {
    return ""
  }
  let mut unit = fill
  let mut unit_width = char_width(unit)
  if unit_width <= 0 {
    unit = ' '
    unit_width = 1
  }
  let out = StringBuilder()
  let mut left = columns
  while left >= unit_width {
    out.write_char(unit)
    left = left - unit_width
  }
  while left > 0 {
    out.write_char(' ')
    left = left - 1
  }
  out.to_string()
}

///|
fn align_line(
  line : String,
  target : Int32,
  align : Align,
  fill : Char,
) -> String {
  let gap = target - width(line)
  if gap <= 0 {
    return line
  }
  let (left, right) = match align {
    Left => (0, gap)
    Right => (gap, 0)
    Center => {
      let left_columns = gap / 2
      (left_columns, gap - left_columns)
    }
  }
  repeat_columns(left, fill) + line + repeat_columns(right, fill)
}

///|
/// 把每一行补到 `target` 列。已经达到或超过目标宽度的行保持原样，不会被截断。
///
/// `target <= 0` 时原样返回。宽度为 0 的填充字符会改成空格，避免补不完。
/// 填充字符比剩余列更宽时，最后不足的列用空格补齐。
pub fn align(
  text : String,
  target : Int32,
  align~ : Align = Left,
  fill~ : Char = ' ',
) -> String {
  if target <= 0 {
    return text
  }
  each_line(text, fn(line) { align_line(line, target, align, fill) })
}
