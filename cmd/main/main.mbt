///|
/// 读取命令行参数并调用库。错误写到标准错误，退出码为 1。
fn main {
  let argv = @env.args()
  let args : Array[String] = []
  for i in 1..<argv.length() {
    args.push(argv[i])
  }
  match @cjkwidth.execute(args) {
    Ok(text) => println(text)
    Err(err) => {
      eprintln(err)
      @env.exit(1)
    }
  }
}
