# Docs Workflow

用于 Calcit/Respo 项目的层级文档与 Markdown 页面组件。

Demo：http://repo.calcit-lang.org/docs-workflow/

在线浏览源码（Calcit Viewer）：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/docs-workflow" target="_blank" rel="noopener noreferrer">calcit-lang/docs-workflow</a>（基于本模板创建项目后，请将链接中的 `?repo=<owner>/<repo>` 替换为你的仓库）

## 使用者需要注意

**0.2.0** 配对 Calcit `>=0.80.1` 与 Caps `0.3.1`，升级至 Respo 0.21.0 多态 Hooks 技术栈（`reel.typed/bind-reel-states`、`respo-alerts.core/use-modal`、`respo.hooks/RespoPlugin` `.ui` 与 `OverlayOps` `.open!` / `.close!`），不再使用 `use-modal-with` 手动透传状态操作回调。公开 `comp-container`、`comp-container-with-links`、`DocNode`、`State`、`Store` 与 `Op` 合同保持兼容。

- Alerts 0.15.0、Reel 0.12.0、Markdown 0.9.30、Router 0.12.42。
- UI 0.17.0、Respo 0.21.0、JS FFI 0.2.55。

**0.1.10** 使用 Calcit / `@calcit/procs` 0.63.0。使用 Node.js 24 和 Yarn 4.18.0 重新安装完整依赖图并生成 JS，保留 Caps strict。`docs-workflow.main` 移除 `add-watch!` / `remove-watch!`，改为在 `dispatch!`、`on-control!` 与 `reload!` 更新 `*reel` 后显式调用 `render-app!`；文档导航和页面状态合同保持。

- Alerts 0.14.25、Reel 0.11.24、Markdown 0.9.21、Router 0.12.32。
- UI 0.16.18、Respo 0.20.16、JS FFI 0.2.47。

升级到 0.1.0 时，调用方给 `comp-container` 增加第三个参数 `on-control!`。文档导航使用具名 `Op`，Reel 面板使用 `reel.typed/Control`，调用方分别接入业务历史与调试控制。

### 0.0.40 历史说明

官方 formatter 转换 25 处旧类型形式，48 个定义的 schema 不变；函数提示、具名结构与附带测试中的类型使用新语法，原业务表达式和断言保持。
不新增强转、质量预算、验证脚本或 concurrently。不改变历史容量、默认路径、快捷键、Markdown/语音代码、公开导航回调或存档行为，保留实际 `hud!`。
升级完整图后请重新安装、重启开发服务并刷新；UI 升级可能带来样式差异，不承诺逐像素相同。
Quick Jump 保留 `.show` 的结果和 dispatcher 的泛型返回关系，不吞异常或改变调用次数。其他原有 Unit 尾值和开放边界不顺带改写。

默认 renderer slot 显式匹配原有 `Fn<Dynamic, Unit>` 适配器：非 Enum 仍在 renderer 拒绝，
业务 payload 仍在 dispatch 中检查并构造具名 Op。DocNode、State、Store、Op 及导航回调合同不变。
这记录既有开放入口，不表示所有 dispatch 都已静态证明；没有关闭审计、增加强转或放宽质量预算。

文档节点、路径与导航状态采用具名类型；调用方传入 `List<DocNode>` 和 `reel.typed/State<Op, Store>`。导航辅助组件的 `on-select` 合同为 `Fn(List<Tag>, Fn(Enum) -> Unit) -> Unit`，不再用裸 Fn 隐去 dispatch 的调用要求。

实际路径、历史顺序、重复访问不重新排序及五项历史容量保持不变。原 Store/State 与旧 Map 恢复入口仍按既有格式检查解码；不更改存储 key、定时器或原本禁用的恢复入口，不清空已有状态。本轮不合并、发版或部署。

## API

由调用方提供 Reel 状态、文档和 `Fn(reel.typed/Control) -> Unit` 回调。

```cirru.no-check
docs-workflow.comp.container/comp-container reel docs on-control!
docs-workflow.comp.container/comp-container-with-links reel docs on-control! doc-links
```

`docs-workflow.schema` 提供 `DocNode`、`State`、`Store`、`Op` 和示例 `doc-links`。内部导航发送单个 `Op :states cursor next-state`，不再依赖旧的双参数 dispatch 简写。状态 cursor 仍如实支持混合类型路径，不伪装为 Tag-only。

### 双前端相对 Markdown 链接支持合同

- **mdBook**：标准相对 Markdown 链接（如 `[Guide](guide.md)`）由 mdBook 构建时直接转换为对应 HTML 链接。
- **SPA 默认入口（`comp-container`）**：不猜测“文件名等于 `DocNode.:key`”，因此默认不拦截正文中的相对 `.md` 链接，避免产生隐式错误跳转。
- **SPA 受检映射入口（`comp-container-with-links`）**：调用方显式传入 `doc-links : Map String (List Tag)`（如 `|overview.md -> ([] :design :overview)`）。点击正文 `<a>` 时，仅当链接为相对 `.md` 路径（忽略前导 `./` 与尾部 `#hash`/`?query`）、命中 `doc-links` 且目标 `DocNode` 经 `find-target` 确认存在时，才调用 `preventDefault()` 并复用原有 `Op :navigate` 导航与历史记录。
- **明确不拦截的场景**：外链（`http://`、`https://`、`mailto:`、`//`）、纯页内锚点（`#...`）、根路径（`/...`）、非 `.md` 资源或图片、带 `download` 属性或非 `_self` `target`（如 `target="_blank"`）的链接、带修饰键（Ctrl/Meta/Alt/Shift）的点击，以及未映射或目标不存在的相对链接，一律保留浏览器默认行为。

### 样式入口与源码模块消费配置

当作为 Caps 源码模块消费（`.calcit/modules/docs-workflow` 指向无 `node_modules` 的干净只读模块缓存）时，支持以下两种样式接入方式，均无需为模块缓存安装 npm 包或复制样式文件：

- **方式一：独立模块样式入口 `assets/docs-workflow.css`（无需修改 Vite symlink 解析）**

  `assets/docs-workflow.css` 仅包含模块自有样式（`./github-gist.css`、输入框 placeholder 与 `./calcit-tile.png`），不含 bare npm `@import`。消费者在项目中安装 `github-markdown-css` 与 `cirru-color`，并在自己的 CSS 入口分别导入：

  ```css
  @import url("github-markdown-css/github-markdown.css");
  @import url("cirru-color/assets/cirru.css");
  @import url("../.calcit/modules/docs-workflow/assets/docs-workflow.css");
  ```

- **方式二：直接复用聚合入口 `assets/main.css`（配合 Vite `resolve.preserveSymlinks`）**

  `assets/main.css` 保持向后兼容，聚合导入 `github-markdown-css`、`cirru-color` 与 `./docs-workflow.css`。若直接导入 `.calcit/modules/docs-workflow/assets/main.css`，需在消费者 `vite.config.mjs` 中启用：

  ```js
  export default defineConfig({
    resolve: {
      preserveSymlinks: true,
    },
  });
  ```

  启用 `preserveSymlinks: true` 后，Vite 会沿符号链接路径从消费者自身的 `node_modules` 解析 bare npm `@import`，并避免开发服务器中 `calcit-tile.png` 的 realpath 超出项目根目录而放宽 `server.fs.allow`。

## 开发

项目只维护 `calcit.cirru` / `deps.cirru`。Snapshot 必须通过 Calcit CLI 查询、编辑，不直接文本修改。

```bash
caps --strict --ci
yarn install --immutable
caps verify --toolchain
yarn dev
```

`yarn dev` 编译一次后启动 Vite。需要持续编译时另开终端运行 `calcit -w calcit.cirru`，不新增 concurrently 或 watcher 脚本。语法与迁移指南使用 `calcit docs agents --contract` 和当前 CLI 文档。

```bash
calcit --check-only --all-defs
calcit fix --workflow strict --verify
calcit test --require-match --summary-only
yarn build
node --test test/navigation.test.mjs test/css-entry.test.mjs
```

保留原两项定义内路径/历史测试；Node 回归执行实际生成的组件事件，按当前 Respo 直接传入 dispatcher 的方式进入原 updater，覆盖页面、子页面、父级、历史及快速导航。原业务断言保留；它不替代真实浏览器的 DOM、样式或键盘验收。

事件回调接收 `RespoEvent`，导航发送具名 `Op` 并返回 Unit。此前事件合同问题见 [Respo #275](https://github.com/Respo/respo.calcit/issues/275)。

内部 Option helper 使用公开 `.unwrap` / `.unwrap-or`，保留环境变量 fallback 和空路径失败行为；`md` 使用构造函数承诺的 `RemarkableHost` schema，不增加强转。

快速跳转的键盘回调接收 `RespoEvent`，检查 `:key/:ctrl?/:meta?`，保留 Ctrl+P 和 Escape 行为；现有导航测试覆盖该入口，背景见 [#94](https://github.com/calcit-lang/docs-workflow/issues/94)。

unsafe、废弃调用和动态方法分派保持为 0；状态/FFI 及部分 nil 边界仍真实开放，不宣称全模块类型闭合。沿用完整 strict 和类型定位视图，不新增 quality 预算、验证脚本或编译器 fix/proof 规则。

Remarkable linkify 使用安装包声明的 `remarkable/dist/cjs/linkify.js` 发布入口，不使用 Node 24 不支持的目录导入。

## 构建与部署边界

`yarn build` 生成前端资源。CI 另构建 mdBook，保留 `mdbook.html` 入口，二进制下载仍验证原 SHA256。仓库通过 `theme/highlight.js` 为 mdBook 注册 `cirru`（别名 `calcit`）与 `clojure`（别名 `clj`、`edn`）语法高亮，下游 mdBook 项目可在 `book.toml` 中配置 `[output.html]` 下的 `theme = ".calcit/modules/docs-workflow/theme"` 复用同一份高亮配置。

PR 只检查和构建，不上传 COS 或部署；保存原始双前端构建 artifact，使用本地相对路径验收，不改写生成 HTML。生产部署串行完成，资源与页面发布前分别核对 main HEAD。前端 COS 仅上传 `dist/assets`；mdBook 保留原公开前缀。两者都使用 COS Action v1.3.0 自身的 verify，不增加重复校验脚本。原两个服务器目录及 CDN 前缀不变。Actions 使用精确正式 tag，接受 tag 可移动风险。

正式 0.58.2 工具链配对及原 mdBook 双前端构建以 PR Linux CI 的精确提交结果为准。生产部署和正式 tag 发布仍需独立验收。

## License

MIT
