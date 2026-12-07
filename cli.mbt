///|
/// 命令行帮助。
pub fn usage() -> String {
  (
    #|cjkwidth — 按终端显示宽度处理中日韩字符和 ASCII
    #|
    #|用法：
    #|  cjkwidth width <文本>
    #|  cjkwidth align <left|right|center> <宽度> <文本> [填充字符]
    #|  cjkwidth truncate <宽度> <文本> [省略号]
    #|  cjkwidth wrap <宽度> <文本>
    #|  cjkwidth help
    #|
    #|宽度以列为单位。汉字、平假名、片假名、谚文和全角字符占 2 列，
    #|ASCII 占 1 列。截断和换行不会把一个汉字拆开。
  )
}

///|
fn parse_width(text : String) -> Result[Int32, String] {
  if text.length() == 0 {
    return Err("宽度必须是非负整数")
  }
  let mut n = 0
  for ch in text.iter() {
    if !ch.is_ascii_digit() {
      return Err("宽度必须是非负整数：\{text}")
    }
    let digit = ch.to_int() - '0'.to_int()
    if n > (2147483647 - digit) / 10 {
      return Err("宽度超出范围：\{text}")
    }
    n = n * 10 + digit
  }
  Ok(n)
}

///|
fn parse_align_name(name : String) -> Result[Align, String] {
  match name {
    "left" | "l" => Ok(Left)
    "right" | "r" => Ok(Right)
    "center" | "c" => Ok(Center)
    _ => Err("对齐方式必须是 left、right 或 center")
  }
}

///|
fn one_char(text : String) -> Result[Char, String] {
  let chars = chars_of(text)
  if chars.length() != 1 {
    Err("填充符必须是一个字符")
  } else {
    Ok(chars[0])
  }
}

///|
fn cmd_width(args : Array[String]) -> Result[String, String] {
  if args.length() != 2 {
    return Err("用法：cjkwidth width <文本>\n\n\{usage()}")
  }
  Ok(width(args[1]).to_string())
}

///|
fn cmd_align(args : Array[String]) -> Result[String, String] {
  if args.length() != 4 && args.length() != 5 {
    return Err(
      "用法：cjkwidth align <left|right|center> <宽度> <文本> [填充字符]\n\n\{usage()}",
    )
  }
  let align_to = match parse_align_name(args[1]) {
    Ok(value) => value
    Err(err) => return Err(err)
  }
  let columns = match parse_width(args[2]) {
    Ok(value) => value
    Err(err) => return Err(err)
  }
  let fill = if args.length() == 5 {
    match one_char(args[4]) {
      Ok(value) => value
      Err(err) => return Err(err)
    }
  } else {
    ' '
  }
  Ok(align(args[3], columns, align=align_to, fill~))
}

///|
fn cmd_truncate(args : Array[String]) -> Result[String, String] {
  if args.length() != 3 && args.length() != 4 {
    return Err(
      "用法：cjkwidth truncate <宽度> <文本> [省略号]\n\n\{usage()}",
    )
  }
  let columns = match parse_width(args[1]) {
    Ok(value) => value
    Err(err) => return Err(err)
  }
  let mark = if args.length() == 4 { args[3] } else { "" }
  Ok(truncate(args[2], columns, ellipsis=mark))
}

///|
fn cmd_wrap(args : Array[String]) -> Result[String, String] {
  if args.length() != 3 {
    return Err("用法：cjkwidth wrap <宽度> <文本>\n\n\{usage()}")
  }
  let columns = match parse_width(args[1]) {
    Ok(value) => value
    Err(err) => return Err(err)
  }
  Ok(join_lines(wrap(args[2], columns)))
}

///|
/// 执行去掉程序名之后的参数。成功时返回要打印的文本，失败时返回错误说明。
pub fn execute(args : Array[String]) -> Result[String, String] {
  if args.length() == 0 {
    return Ok(usage())
  }
  match args[0] {
    "help" | "-h" | "--help" => Ok(usage())
    "width" => cmd_width(args)
    "align" => cmd_align(args)
    "truncate" => cmd_truncate(args)
    "wrap" => cmd_wrap(args)
    command => Err("未知命令：\{command}\n\n\{usage()}")
  }
}
