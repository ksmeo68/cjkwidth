///|
/// Unicode 18.0 East Asian Width 里的 Wide / Fullwidth，并补上
/// 标准规定默认视为宽字符的未分配区间。
/// 已去掉 Emoji_Presentation，也去掉了虽被标成 W、但实际是组合附加符号的
/// U+3099..U+309A。
let wide_ranges : Array[(Int32, Int32)] = [
  (0x1100, 0x115F),
  (0x2329, 0x232A),
  (0x2630, 0x2637),
  (0x268A, 0x268F),
  (0x2E80, 0x2E99),
  (0x2E9B, 0x2EF3),
  (0x2F00, 0x2FD5),
  (0x2FF0, 0x303E),
  (0x3041, 0x3096),
  (0x309B, 0x30FF),
  (0x3105, 0x312F),
  (0x3131, 0x318E),
  (0x3190, 0x31E5),
  (0x31EF, 0x321E),
  (0x3220, 0x3247),
  (0x3250, 0xA48C),
  (0xA490, 0xA4C6),
  (0xA960, 0xA97C),
  (0xAC00, 0xD7A3),
  (0xF900, 0xFAFF),
  (0xFE10, 0xFE19),
  (0xFE30, 0xFE52),
  (0xFE54, 0xFE66),
  (0xFE68, 0xFE6B),
  (0xFF01, 0xFF60),
  (0xFFE0, 0xFFE6),
  (0x16FE0, 0x16FE4),
  (0x16FF0, 0x16FF6),
  (0x17000, 0x18CDA),
  (0x18CFF, 0x18D20),
  (0x18D80, 0x18DF2),
  (0x18E00, 0x19191),
  (0x191A0, 0x191D2),
  (0x1AFF0, 0x1AFF3),
  (0x1AFF5, 0x1AFFB),
  (0x1AFFD, 0x1AFFE),
  (0x1B000, 0x1B128),
  (0x1B132, 0x1B132),
  (0x1B150, 0x1B152),
  (0x1B155, 0x1B155),
  (0x1B164, 0x1B168),
  (0x1B170, 0x1B2FB),
  (0x1D300, 0x1D356),
  (0x1D360, 0x1D376),
  (0x1F1AE, 0x1F1AE),
  (0x1F200, 0x1F200),
  (0x1F202, 0x1F202),
  (0x1F210, 0x1F219),
  (0x1F21B, 0x1F22E),
  (0x1F230, 0x1F231),
  (0x1F237, 0x1F237),
  (0x1F23B, 0x1F23B),
  (0x1F240, 0x1F248),
  (0x1F260, 0x1F265),
  (0x1F7DA, 0x1F7DA),
  (0x20000, 0x2FFFD),
  (0x30000, 0x3FFFD),
]

///|
/// 控制字符、常见组合附加符号、变体选择符和零宽格式字符。
/// 这不是完整的 Unicode 非间距字符类。
let zero_ranges : Array[(Int32, Int32)] = [
  (0x0000, 0x0008),
  (0x000A, 0x001F),
  (0x007F, 0x009F),
  (0x00AD, 0x00AD),
  (0x0300, 0x036F),
  (0x3099, 0x309A),
  (0x200B, 0x200F),
  (0x202A, 0x202E),
  (0x2060, 0x2064),
  (0x2066, 0x206F),
  (0x20D0, 0x20FF),
  (0xFE00, 0xFE0F),
  (0xFE20, 0xFE2F),
  (0xFEFF, 0xFEFF),
  (0x1AB0, 0x1AFF),
  (0x1DC0, 0x1DFF),
  (0xE0100, 0xE01EF),
]

///|
fn in_ranges(cp : Int32, ranges : Array[(Int32, Int32)]) -> Bool {
  for range in ranges {
    let (lo, hi) = range
    if cp < lo {
      break
    }
    if cp <= hi {
      return true
    }
  }
  false
}

///|
fn chars_of(text : String) -> Array[Char] {
  let chars : Array[Char] = []
  for ch in text.iter() {
    chars.push(ch)
  }
  chars
}

///|
fn slice_chars(chars : Array[Char], start : Int32, end : Int32) -> String {
  let out = StringBuilder()
  for i in start..<end {
    out.write_char(chars[i])
  }
  out.to_string()
}

///|
/// 一个 Unicode 标量在终端里占用的列数。
///
/// 宽字符和全角字符返回 2，ASCII 与其余窄字符返回 1，
/// 换行、组合附加符号和零宽格式字符返回 0。
/// 制表符按 1 列计算，不展开到制表位。
/// Ambiguous 字符按 1 列计算。单个 emoji 目前也按 1 列计算。
pub fn char_width(ch : Char) -> Int32 {
  let cp = ch.to_int()
  if in_ranges(cp, zero_ranges) {
    0
  } else if in_ranges(cp, wide_ranges) {
    2
  } else {
    1
  }
}

///|
/// 字符串里每个标量的列数之和。换行和回车的列数为 0。
pub fn width(text : String) -> Int32 {
  let mut total = 0
  for ch in text.iter() {
    total = total + char_width(ch)
  }
  total
}

///|
/// 最长一行的显示宽度。`\n`、`\r` 和 `\r\n` 都作为换行。
pub fn max_line_width(text : String) -> Int32 {
  let mut best = 0
  let mut current = 0
  let mut prev_cr = false
  for ch in text.iter() {
    if ch == '\r' {
      if current > best {
        best = current
      }
      current = 0
      prev_cr = true
    } else if ch == '\n' {
      if !prev_cr && current > best {
        best = current
      }
      current = 0
      prev_cr = false
    } else {
      current = current + char_width(ch)
      prev_cr = false
    }
  }
  if current > best {
    best = current
  }
  best
}
