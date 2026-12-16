# 编码指南 {#guides}

这一节是**观点**而非规范：让代码更短、更清晰、更快的一些习惯。

## 惯用法 {#idiomatic}

| 习惯 | 原因 |
|---|---|
| 用表达式代替 `return` | `if`/`match`/循环本身有值，函数体最后一行就是返回值。 |
| 用 `Option[T]` 代替哨兵值 | `-1`、`""`、`null` 都不如 `None` 明确。 |
| 用 `match` 穷尽分支 | 编译器强制覆盖所有构造器，新增分支时不会漏。 |
| 用 `guard ... else` 提前退出 | 把异常路径放前面，主流程保持平铺。 |
| 错误类型用 `suberror` 枚举 | 调用方可以按构造器分支，而不是匹配错误字符串。 |
| 解析时用 `StringView` | `s[a:b]`、`split` 都不复制，适合处理大输入。 |
| 公共结构体默认 `pub`，需要外部构造才 `pub(all)` | 缩小 API 面，避免外部绕过不变量。 |
| 给类型加 `#derive(Debug, Eq)` | 调试输出与比较几乎总是需要。 |
| 参数多时用标签参数 | 调用点可读：`create_window(title="x", width=800)`。 |
| 一个目录一个内聚的包 | 包是可见性边界，也是编译与缓存单位。 |

```moonbit
// 推荐：表达式 + guard + match
fn classify(x : Int) -> String {
  guard x >= 0 else { return "negative" }
  match x {
    0 => "zero"
    1..=9 => "digit"
    _ => "large"
  }
}
```

## 性能 {#performance}

| 建议 | 说明 |
|---|---|
| 循环拼接用 `StringBuilder` | `s = s + piece` 每次都分配新字符串。 |
| 大数组遍历用 `ArrayView` | `a[:]` 与 `a[1:3]` 不复制底层数据。 |
| 长度固定的缓冲区用 `FixedArray` | 避免动态扩容与额外的容量字段。 |
| 需要频繁按下标访问时用 `Array` | `Map` 有哈希开销，适合稀疏键。 |
| 避免不必要的 `to_string` | 字符串分配是常见热点；日志级别关闭时不要构造消息。 |
| 热路径用具体类型而非泛型 | 泛型会单态化，通常没问题；但过度泛化会增加编译产物。 |
| 发布构建加 `--release` | 关闭调试检查并获得优化。 |
| 用 `moon bench` 量化 | 不要凭直觉优化；先测量再改。 |

> **提醒** — MoonBit 的数组、Map 是引用语义，函数签名不会复制数据；真正需要副本时才调用 `copy()`，不要习惯性地防御性复制。

## 常见陷阱 {#pitfalls}

| 陷阱 | 正确做法 |
|---|---|
| 用 `s.length()` 数「字符」 | 用 `s.char_length()`；`length()` 是 UTF-16 code unit。 |
| 重复消费同一个 `Iter` | 迭代器是一次性的；多次遍历请先 `collect()`。 |
| 以为数组传参是复制 | 数组是引用，函数内修改会影响调用方。 |
| 在顶层写 `let mut` | 顶层绑定不可变；用 `Ref` 或结构体字段。 |
| `let Some(x) = opt` | 可失败解构用 `match` / `guard ... else` / `if ... is`。 |
| `42.to_string()` | 整数字面量调用方法要加括号：`(42).to_string()`。 |
| 结构体字面量类型歧义 | 加类型标注或写 `Type::{ ... }`。 |
| 在 `for` 外使用 `0..<n` | 区间可直接用于 `for .. in` 和列表推导；其他位置需先收集成数组。 |
| 忘记 `mut` 字段 | 字段默认不可变，修改前先在声明处加 `mut`。 |
| 整数除法当浮点用 | `7 / 2 == 3`；需要小数先转 `Double`。 |

## 从旧版本迁移 {#migration}

| 旧写法 {{dep}} | 新写法 |
|---|---|
| `try? expr` | `try Ok(expr) catch { e => Err(e) }` |
| `derive(Show, Eq)` | `#derive(Debug, Eq)`（放在声明前） |
| `fn f[T](x : T)` | `fn[T] f(x : T)` |
| `Map::new()` | `Map([])` |
| `Iter` 字面量 `[("a", 1)]` | `[\|("a", 1)\|]` |
| `Set::new()` | `@hashset.HashSet([])` |
| `StringBuilder::new()` | `StringBuilder()` |
| `s.starts_with(x)` | `s.has_prefix(x)` |
| `s.ends_with(x)` | `s.has_suffix(x)` |
| `s.substring(start=, end=)` | `s[a:b]` |
| `m.size()` | `m.length()` |
| `opt.is_some()` | `opt is Some(_)` |
| `loop { ... }` | `for state = init { ... }` 或 `while true { ... }` |
| 视图上的 `.to_string()` | `.to_owned()` |

> **建议** — 升级工具链后先跑 `moon fmt` 统一格式，再跑 `moon fix`（实验性）自动应用可迁移的弃用修复，然后 `moon check`，按剩余弃用警告逐条替换；`moon explain --diagnostic <编号或名称>` 可以查看每条诊断的官方说明。
