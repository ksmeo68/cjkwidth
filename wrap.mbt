///|
fn is_break_space(ch : Char) -> Bool {
  ch == ' ' || ch == '\t'
}

///|
fn trim_trailing_spaces(
  chars : Array[Char],
  start : Int32,
  end : Int32,
) -> Int32 {
  let mut end = end
  while end > start && is_break_space(chars[end - 1]) {
    end = end - 1
  }
  end
}

///|
fn wrap_line(line : String, max_width : Int32) -> Array[String] {
  let chars = chars_of(line)
  let out : Array[String] = []
  let n = chars.length()
  if n == 0 {
    out.push("")
    return out
  }
  let mut i = 0
  let mut continued = false
  while i < n {
    if continued {
      while i < n && is_break_space(chars[i]) {
        i = i + 1
      }
      if i == n {
        break
      }
    }
    let mut column = 0
    let mut j = i
    let mut last_space = -1
    while j < n {
      let ch = chars[j]
      let columns = char_width(ch)
      if column + columns > max_width {
        break
      }
      if is_break_space(ch) {
        last_space = j
      }
      column = column + columns
      j = j + 1
    }
    if j == i {
      out.push(slice_chars(chars, i, i + 1))
      i = i + 1
      continued = true
      continue
    }
    if j == n {
      out.push(slice_chars(chars, i, j))
      break
    }
    if last_space > i {
      let end = trim_trailing_spaces(chars, i, last_space)
      if end > i {
        out.push(slice_chars(chars, i, end))
        i = last_space + 1
        continued = true
        continue
      }
    }
    out.push(slice_chars(chars, i, j))
    i = j
    continued = true
  }
  if out.length() == 0 {
    out.push("")
  }
  out
}

///|
/// 按显示宽度换行。已有的 `\n`、`\r` 和 `\r\n` 会保留为分段。
///
/// 优先在空格或制表符处断开，并去掉断点上的空白。没有空白时按字符硬换行。
/// 一个汉字要么留在当前行，要么整个移到下一行。单个字符比行宽还宽时，
/// 它单独占一行，这一行会超过 `max_width`。
/// `max_width <= 0` 时返回空数组。
pub fn wrap(text : String, max_width : Int32) -> Array[String] {
  if max_width <= 0 {
    return []
  }
  let out : Array[String] = []
  for line in split_lines(text) {
    for part in wrap_line(line, max_width) {
      out.push(part)
    }
  }
  out
}
