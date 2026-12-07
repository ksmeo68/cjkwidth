# cjkwidth

`cjkwidth` 是一个 MoonBit 小库，外加一个命令行工具。它按终端列数计算中日韩文字和 ASCII 的显示宽度，并据此做对齐、截断和换行。截断或换行时，一个汉字会整字保留或整字移走，不会从中间切开。

模块名是 `ksmeo68/cjkwidth`，许可证是仓库里原有的 MIT。

## 宽度规则

宽度按 Unicode 18.0 的 East Asian Width 计算，单位是终端列：

| 字符 | 列数 | 例子 |
| --- | --- | --- |
| 汉字、平假名、片假名、谚文、注音、全角形式 | 2 | `你`、`あ`、`ア`、`한`、`Ａ` |
| 表意文字空格 U+3000 | 2 | `　` |
| CJK 扩展区，含扩展 B 及以后 | 2 | U+20000 |
| ASCII 可打印字符、半角片假名 | 1 | `A`、`ｱ` |
| Ambiguous（如 `é`、多数符号） | 1 | 默认不按宽字符处理 |
| 换行、回车 | 0 | `\n`、`\r`、`\r\n` |
| 制表符 | 1 | 不展开到下一个制表位 |
| 常见组合附加符号、变体选择符、零宽格式字符 | 0 | `U+0301`、`U+3099`、`U+200D` |

`width` 把每个标量的列数加起来，换行本身不加列。`max_line_width` 返回最长一行的列数。

这一版**不处理完整 emoji**：

- 有 Emoji_Presentation 属性的码位按 1 列计算，即使不少终端把它们画成 2 列。
- 不合并 ZWJ 序列、肤色修饰、国旗区域指示符或其他字形簇。每个标量单独计宽。
- 零宽连接符和变体选择符本身是 0 列，所以组合 emoji 的总宽度目前不准确。
- 组合附加符号只覆盖了常见区间，不是完整的 Unicode 非间距字符类。

## 库

在其他 MoonBit 模块里依赖本包后，可以这样用：

```moonbit
let columns = @cjkwidth.width("姓名")
let padded = @cjkwidth.align("姓名", 8, align=@cjkwidth.Align::Right)
let cut = @cjkwidth.truncate("你好世界", 5, ellipsis="…")
let lines = @cjkwidth.wrap("你好世界", 4)
```

公开接口：

- `char_width(ch)`：一个字符的列数，结果是 `0`、`1` 或 `2`。
- `width(text)`：全部标量的列数之和。
- `max_line_width(text)`：最长一行的列数。
- `align(text, target, align=Left, fill=' ')`：把每一行补到 `target` 列。已经更宽的行保持原样，不会顺便截断。
- `truncate(text, max_width, ellipsis="")`：把每一行截到不超过 `max_width` 列。
- `wrap(text, max_width)`：按列数拆成行，返回 `Array[String]`。

对齐方式是 `Align::Left`、`Align::Right` 和 `Align::Center`。居中时如果两侧列数不能均分，多出来的一列放在右边。

多行文本按 `\n`、`\r` 或 `\r\n` 分段，对齐和截断逐行处理，再使用 `\n` 接回去。

### 截断

截断看的是剩余列数，不是字节，也不是 UTF-16 码元：

- `truncate("你好", 3)` 得到 `"你"`。`好` 需要 2 列，剩下的 1 列放不下，于是整字丢掉。
- `truncate("你好", 1)` 得到 `""`。第一个汉字就要 2 列。
- `truncate("e\u{0301}你", 1)` 得到 `"e\u{0301}"`。组合附加符号是 0 列，会跟在已经收下的基字后面，不会单独被切掉。
- 省略号占用目标宽度。`truncate("你好世界", 4, ellipsis="…")` 得到 `"你…"`。
- 省略号本身比目标更宽时，先把省略号截到目标宽度。

### 换行

`wrap` 先保留原有换行，再在每一段里按列数折行：

- 能在空格或制表符处断开时，优先在那里断开，并去掉断点上的空白。`wrap("hello world", 5)` 得到 `["hello", "world"]`。
- 没有空白时硬折。`wrap("你好世界", 4)` 得到 `["你好", "世界"]`。
- 行尾剩下的列不够放下下一个汉字时，这个汉字整字进入下一行。`wrap("你好世界", 3)` 得到四个单字行。
- 单个字符比 `max_width` 还宽时，它单独成行，该行会超过给定宽度。`wrap("你", 1)` 仍然得到 `["你"]`。
- `max_width <= 0` 时返回空数组。

### 填充

`fill` 可以是宽字符。它不会把行撑过目标宽度；最后不够一个填充字符的列用空格补上。`align("a", 4, fill='你')` 得到 `"a你 "`。宽度为 0 的填充字符会改成空格。

## 命令行

`cmd/main` 只负责读参数和打印结果。逻辑都在库的 `execute` 里，方便测试。

```text
cjkwidth width <文本>
cjkwidth align <left|right|center> <宽度> <文本> [填充字符]
cjkwidth truncate <宽度> <文本> [省略号]
cjkwidth wrap <宽度> <文本>
cjkwidth help
```

`left`、`right`、`center` 也可以写成 `l`、`r`、`c`。文本是一个参数，中间有空格时需要由外壳加引号。

在仓库根目录：

```bash
moon run cmd/main -- width "你好"
moon run cmd/main -- align right 8 "姓名"
moon run cmd/main -- truncate 5 "你好世界" "…"
moon run cmd/main -- wrap 4 "你好世界"
```

成功时结果写到标准输出。参数错误写到标准错误，退出码为 1。不带参数或传入 `help` 时打印用法，退出码为 0。

默认编译目标是 `wasm-gc`，不需要另装 C 编译器。要生成本机可执行文件，系统里需要有 `cc`、`gcc` 或 `clang`：

```bash
moon build --target native
```

本机产物在 `_build/native/release/build/cmd/main/`。

## 开发

需要 [MoonBit 工具链](https://www.moonbitlang.com/download/)。本仓库用当前的 `moon.mod` / `moon.pkg` 格式。

```bash
moon check
moon test
moon fmt
```

`moon test` 覆盖宽度、对齐、截断、换行和命令行解析。默认目标是 `wasm-gc`。

## 许可

MIT License。版权声明见仓库中的 [LICENSE](LICENSE)。
