///|
test "ASCII and CJK widths" {
  inspect(@cjkwidth.char_width('A'), content="1")
  inspect(@cjkwidth.char_width('\t'), content="1")
  inspect(@cjkwidth.char_width('\n'), content="0")
  inspect(@cjkwidth.char_width('\u{0301}'), content="0")
  inspect(@cjkwidth.width("hello"), content="5")
  inspect(@cjkwidth.width("你好"), content="4")
  inspect(@cjkwidth.width("A你B"), content="4")
  inspect(@cjkwidth.width("あア한"), content="6")
  inspect(@cjkwidth.width("Ａ"), content="2")
  inspect(@cjkwidth.width("ｱ"), content="1")
  inspect(@cjkwidth.width("\u{3000}"), content="2")
  inspect(@cjkwidth.width("\u{20000}"), content="2")
  inspect(@cjkwidth.width("é"), content="1")
  inspect(@cjkwidth.width("😀"), content="1")
  inspect(@cjkwidth.width("e\u{0301}"), content="1")
  inspect(@cjkwidth.width("か\u{3099}"), content="2")
  inspect(@cjkwidth.width("a\nb"), content="2")
  inspect(@cjkwidth.max_line_width("你\nhello"), content="5")
  inspect(@cjkwidth.max_line_width("a\r\n你"), content="2")
}

///|
test "align pads columns without truncating" {
  inspect(@cjkwidth.align("你", 4), content="你  ")
  inspect(
    @cjkwidth.align("你", 4, align=@cjkwidth.Align::Right),
    content="  你",
  )
  inspect(
    @cjkwidth.align("你", 5, align=@cjkwidth.Align::Center),
    content=" 你  ",
  )
  inspect(@cjkwidth.align("你好", 2), content="你好")
  inspect(@cjkwidth.align("a", 4, fill='你'), content="a你 ")
  inspect(
    @cjkwidth.align("a", 5, align=@cjkwidth.Align::Center, fill='你'),
    content="你a你",
  )
  inspect(@cjkwidth.align("a", 3, fill='\u{0301}'), content="a  ")
  inspect(@cjkwidth.align("你\na", 4), content="你  \na   ")
  inspect(@cjkwidth.align("你", 0), content="你")
}

///|
test "truncate keeps a han character whole" {
  inspect(@cjkwidth.truncate("hello", 3), content="hel")
  inspect(@cjkwidth.truncate("你好", 4), content="你好")
  inspect(@cjkwidth.truncate("你好", 3), content="你")
  inspect(@cjkwidth.truncate("你好", 1), content="")
  inspect(@cjkwidth.truncate("a你", 2), content="a")
  inspect(@cjkwidth.truncate("你a", 2), content="你")
  inspect(@cjkwidth.truncate("e\u{0301}你", 1), content="e\u{0301}")
  inspect(
    @cjkwidth.truncate("你好世界", 5, ellipsis="…"),
    content="你好…",
  )
  inspect(
    @cjkwidth.truncate("你好世界", 4, ellipsis="…"),
    content="你…",
  )
  inspect(
    @cjkwidth.truncate("你好世界", 2, ellipsis="……"),
    content="……",
  )
  inspect(@cjkwidth.truncate("你好\n世界", 2), content="你\n世")
  inspect(@cjkwidth.truncate("ab", 0), content="")
}

///|
test "wrap breaks on width and spaces" {
  let han = @cjkwidth.wrap("你好世界", 4)
  inspect(han.length(), content="2")
  inspect(han[0], content="你好")
  inspect(han[1], content="世界")
  let words = @cjkwidth.wrap("hello world", 5)
  inspect(words.length(), content="2")
  inspect(words[0], content="hello")
  inspect(words[1], content="world")
  let narrow = @cjkwidth.wrap("你好世界", 3)
  inspect(narrow[0], content="你")
  inspect(narrow[1], content="好")
  inspect(narrow.length(), content="4")
  let mixed = @cjkwidth.wrap("a你b", 2)
  inspect(mixed[0], content="a")
  inspect(mixed[1], content="你")
  inspect(mixed[2], content="b")
  let forced = @cjkwidth.wrap("你", 1)
  inspect(forced.length(), content="1")
  inspect(forced[0], content="你")
  let kept = @cjkwidth.wrap("你好\n世界", 4)
  inspect(kept.length(), content="2")
  inspect(kept[0], content="你好")
  inspect(kept[1], content="世界")
  inspect(@cjkwidth.wrap("x", 0).length(), content="0")
}

///|
test "cli commands" {
  match @cjkwidth.execute(["width", "你好"]) {
    Ok(text) => inspect(text, content="4")
    Err(err) => fail(err)
  }
  match @cjkwidth.execute(["align", "right", "4", "你"]) {
    Ok(text) => inspect(text, content="  你")
    Err(err) => fail(err)
  }
  match @cjkwidth.execute(["truncate", "3", "你好世界", "…"]) {
    Ok(text) => inspect(text, content="你…")
    Err(err) => fail(err)
  }
  match @cjkwidth.execute(["wrap", "4", "你好世界"]) {
    Ok(text) => inspect(text, content="你好\n世界")
    Err(err) => fail(err)
  }
  match @cjkwidth.execute(["nope"]) {
    Ok(_) => fail("expected an error")
    Err(err) => inspect(err.length() > 0, content="true")
  }
  match @cjkwidth.execute([]) {
    Ok(text) => inspect(text.length() > 0, content="true")
    Err(err) => fail(err)
  }
}
