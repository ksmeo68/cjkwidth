///|
fn split_lines(text : String) -> Array[String] {
  let lines : Array[String] = []
  let buf = StringBuilder()
  let chars = chars_of(text)
  let n = chars.length()
  let mut i = 0
  while i < n {
    let ch = chars[i]
    if ch == '\r' || ch == '\n' {
      lines.push(buf.to_string())
      buf.reset()
      if ch == '\r' && i + 1 < n && chars[i + 1] == '\n' {
        i = i + 1
      }
    } else {
      buf.write_char(ch)
    }
    i = i + 1
  }
  lines.push(buf.to_string())
  lines
}

///|
fn each_line(text : String, f : (String) -> String) -> String {
  let lines = split_lines(text)
  let out = StringBuilder()
  let mut first = true
  for line in lines {
    if first {
      first = false
    } else {
      out.write_char('\n')
    }
    out.write_string(f(line))
  }
  out.to_string()
}

///|
fn join_lines(lines : Array[String]) -> String {
  let out = StringBuilder()
  let mut first = true
  for line in lines {
    if first {
      first = false
    } else {
      out.write_char('\n')
    }
    out.write_string(line)
  }
  out.to_string()
}
