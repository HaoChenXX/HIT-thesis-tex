# HIT-thesis-tex

哈尔滨工业大学本科毕业论文 LaTeX 模板 Skill：内置 `hithesis.sty` 实现全部书写格式规范，一条命令建工程、四遍编译出 PDF，附版面核验脚本。

按《哈尔滨工业大学本科毕业论文（设计）书写格式规范》排版，交付 `.tex` 与 `.pdf` 两个文件。版式已完全固化在宏包里，你只需写内容 + 调用环境，不必手工调字号行距。

---

## ⚡ 最快安装：把仓库地址发给你的 AI

复制下面的地址发给 AI Agent，再说一句「**帮我安装此 skill**」，它就会克隆仓库、把 `hit-thesis-tex` 放进 skills 目录并完成部署。

```
https://github.com/HaoChenXX/HIT-thesis-tex.git
```

一句话就装完了，**后面的部署步骤可以完全跳过**。只有你想搞清楚文件装到哪了、或要手动控制流程时，才需要往下看。

---

## 一、环境准备

### 1. 安装 TeX 发行版

任选其一，**必须包含 XeLaTeX 与 Biber**：

| 方案 | 说明 |
|---|---|
| **TeX Live**（推荐，全量） | <https://tug.org/texlive/> ，安装时勾选中文支持 |
| **TinyTeX**（轻量） | <https://yihui.org/tinytex/> ，Windows 用 `TinyTeX-1` |
| **MiKTeX** | <https://miktex.org/> ，首次编译会自动补装宏包 |

装完后验证：

```powershell
xelatex --version
biber --version
```

提示：Windows 上 TinyTeX 默认装在 `%APPDATA%\TinyTeX\bin\windows`，脚本会自动去这个路径找，没加 PATH 也能用。

### 2. 确认字体

本模板默认 **Windows 中文字体**（SimSun / SimHei / Times New Roman）。

- **Windows**：系统自带，无需操作。
- **macOS / Linux**：没有 SimSun，需要改字体集。打开 `hithesis.sty`，把 `fontset=windows` 改成 `fontset=fandol`（Fandol 是 TeX Live 自带开源中文字体，字形与宋体略有差异但可正常编译）。

### 3. Python（可选，仅版面核验需要）

```powershell
python --version
pip install pymupdf
```

只用于跑 `check_layout.py` 检查 PDF 页面几何。不装也不影响排版编译，脚本会打印 `SKIP` 后退出。

### 4. PowerShell 7（推荐）

脚本用了 `pwsh`（PowerShell 7）。Windows 自带的 5.1 大致能跑，但读中文报错可能乱码：

```powershell
winget install Microsoft.PowerShell
```

---

## 二、部署这个 Skill

Skill 是给 AI 助手（Claude Code、DeepSeek Harness 等支持 skills 的工具）读取的指令包。**整个目录放进 skills 目录即可**，无需编译、无需安装依赖。

> **最省事的方式**：把仓库地址发给你的 Agent，让它「帮我安装此 skill」即可，不用自己敲命令。下面两种方式供需要手动控制的人使用。

### 方式 A：命令行拷贝

```powershell
# 克隆到本地
git clone https://github.com/HaoChenXX/HIT-thesis-tex.git
cd HIT-thesis-tex

# Windows：复制 skill 目录到 skills 根目录
Copy-Item -Recurse -Force .\hit-thesis-tex "$env:USERPROFILE\.agents\skills\"

# macOS / Linux
cp -r ./hit-thesis-tex ~/.agents/skills/
```

### 方式 B：直接复制文件夹

在 GitHub 页面点 **Code → Download ZIP**，解压后把里面的 `hit-thesis-tex` 文件夹整个拖进你的 skills 目录。

### skills 目录在哪

| 工具 | 路径 |
|---|---|
| DeepSeek Harness | `~/.agents/skills/` |
| Claude Code | `~/.claude/skills/` |
| 其他 | 查该工具的 skills / agents 配置说明 |

### 验证部署成功

重启你的 AI 工具，确认技能列表里出现 `hit-thesis-tex`。或者在对话中直接说：

> 用 hit-thesis-tex 帮我把下面的内容排成论文

工具会读取 `SKILL.md` 并按其工作流程执行。

---

## 三、手动使用（不依赖 AI）

Skill 里的脚本也能脱离 AI 单独用，适合你想自己掌控排版流程的场景。

### 第 1 步：建工程

```powershell
# 完整毕设：封面 + 中英文摘要 + 目录 + 参考文献 + 附录 + 致谢 + 声明
pwsh scripts/new_project.ps1 -Target D:\thesis\my-paper -Parts all

# 课程/技术报告：只要封面 + 中文摘要 + 目录 + 参考文献
pwsh scripts/new_project.ps1 -Target D:\thesis\my-paper -Parts cover,cnabstract,toc,refs

# 只要正文与结论，不要任何前后置部分
pwsh scripts/new_project.ps1 -Target D:\thesis\my-paper -Parts none

# 查看全部可选部分名
pwsh scripts/new_project.ps1 -ListParts
```

参数：

| 参数 | 默认 | 说明 |
|---|---|---|
| `-Target` | 必填 | 论文工程目录，不存在会自动创建 |
| `-Parts` | `all` | 要保留的部分，逗号分隔；`none` 全删，`all` 全留 |
| `-Job` | `main` | 主文件名，生成 `<Job>.tex` |
| `-ListParts` | — | 列出可选部分名后退出，不需要 `-Target` |
| `-Force` | 关 | 目标目录已有 `.tex` 时强制覆盖 |

可选部分：

| 部分名 | 内容 | 课程报告 |
|---|---|---|
| `cover` | 封面 | 常要 |
| `cnabstract` | 中文摘要+关键词 | 常要 |
| `enabstract` | 英文摘要+Keywords | 常删 |
| `toc` | 目录 | 篇幅短可删 |
| `refs` | 参考文献 | 常要 |
| `appendix` | 附录 | 常删 |
| `acknowledgement` | 致谢 | 常删 |
| `declaration` | 原创性声明与使用授权书 | 常删 |

未选中的部分会被整段删除，`%%PART:` 标记也会一并清理，交付的 `.tex` 里看不到任何残留。

生成三个文件：

```
my-paper/
├── main.tex        ← 你只改这个：论文信息 + 正文
├── hithesis.sty    ← 版式实现，勿改
└── refs.bib        ← 参考文献库
```

> **注意**：如果删掉了 `refs`，正文里的 `\upcite{…}` 仍会渲染成 `[1]` 这样的上标编号，编译不报错，只是不再输出参考文献列表页，读者看不到编号对应的条目。所以要么保留 `refs`，要么把正文里的 `\upcite` 一并去掉。

### 第 2 步：填内容

打开 `main.tex`，先改导言区的论文信息宏：

```latex
\thesistitlecn{你的中文题目}
\thesistitleen{Your English Title}
\thesisauthor{你的名字}
\thesisschool{你的学院}
\thesismajor{你的专业}
\thesisclass{班级}
\thesisadvisor{指导教师}
\thesisdate{2026 年 6 月}
```

再把各章正文替换进去。Markdown 稿的对应关系：

| Markdown | LaTeX |
|---|---|
| `#` | `\chapter{}` |
| `##` | `\section{}` |
| `###` | `\subsection{}` |
| `####` | `\subsubsection{}` |

段落合并成自然段，**不要保留 Markdown 的硬换行**，否则排版会出现异常断行。

### 第 3 步：编译

```powershell
pwsh scripts/build.ps1 -Dir D:\thesis\my-paper -Job main
```

脚本自动跑 **xelatex → biber → xelatex ×2** 四遍（参考文献和目录需要多遍才能稳定）。首次可加 `-Clean` 清掉旧中间文件。

结束时打印验收报告：

```
===== 编译结果 =====
PDF      : main.pdf  (42 页, 1830.5 KB)
错误     : 0
缺字警告 : 0
Overfull : 2
```

**验收标准：错误 0、缺字 0。** Overfull 尽量为 0（脚本会指出是哪个 `\hbox`）。

### 交付形式

让 AI 帮你排版时，它会先问你两件事：要包含哪些部分（多选）、以及交付物要 `.tex`、`.pdf` 还是两者都要。自己用脚本时由你直接决定：要 PDF 就正常编译；只要 `.tex` 源文件时，同样建议先编译一遍确认源码无误，再把 `main.tex`、`hithesis.sty`、`refs.bib` 交给对方。

### 第 4 步：版面核验（可选）

```powershell
python scripts/check_layout.py D:\thesis\my-paper\main.pdf
```

检查纸张是否 A4、页边距、正文字号、章标题字号是否符合规范。

---

## 四、内容写法速查

| 要写的东西 | 写法 |
|---|---|
| 章 | `\chapter{绪论}\label{chap:intro}` |
| 节 / 条 / 款 | `\section{}` / `\subsection{}` / `\subsubsection{}` |
| 中文摘要 | `\begin{cnabstract}…\cnkeywords{词1；词2}\end{cnabstract}` |
| 英文摘要 | `\begin{enabstract}…\enkeywords{word1; word2}\end{enabstract}` |
| 三线表（表题在上） | `\begin{hittable}{表题}\label{tab:x}` + `\toprule/\midrule/\bottomrule` |
| 插图（图题在下） | `\begin{hitfigure}` + `\includegraphics` + `\caption{}` + `\end{hitfigure}` |
| 公式 | `\begin{equation}…\label{eq:x}\end{equation}`，引用 `\eqref{eq:x}` → (2-1) |
| 文献引用 | `\upcite{key}` → 上标 `[1]` |
| 附录 | `\appendix` 后 `\chapter{…}`，编号变 A、式 (A-1) |
| 向量/矩阵 | `\bm{F}`（宏包内已映射，**不要**再 load `bm`） |

完整写法见 `references/format-spec.md`，那是规范原文。

---

## 五、规范要点（已在 hithesis.sty 实现）

- **纸张**：A4，上下 2.54 cm，左右 3.17 cm
- **正文**：宋体小四号（12 pt），固定行距 20 磅
- **标题**：章 18 pt、节 16 pt、条 14 pt、款 12 pt，黑体加粗
- **图表**：表题在上、图题在下，题注黑体五号；三线表禁竖线
- **公式**：居中，编号右对齐，按（章-序）编号
- **参考文献**：GB/T 7714-2015，按正文出现顺序编号，上标引用
- **页眉**：宋体小五号，页码居中阿拉伯数字

---

## 六、常见问题

**PDF 里出现方框 / `Missing character`**

该字符在 SimSun 或 Times 中不存在。换等价写法：`×` → `$\times$`、`≤` → `$\le$`。`build.ps1` 会列出全部缺失字符。

**参考文献没编号 / 列表为空**

只跑了 `xelatex` 一遍。必须用 `build.ps1`，它包含 biber 和后续多遍。

**`! LaTeX Error: Command ... already defined`**

正文里重复定义了 `hithesis.sty` 已有的命令，删掉你自己那份定义。

**表格超宽 / `Overfull \hbox`**

缩短列文字，或缩小列间距 `\tabcolsep`。表内字号已经是五号，不要再改小。

**目录页码不对**

新增了章，需要重编译。`build.ps1` 会跑三遍 xelatex，正常情况下已足够。

**目标机器没有 SimSun / SimHei**

把 `hithesis.sty` 里的 `fontset=windows` 改成 `fontset=fandol`。

---

## 目录结构

```
hit-thesis-tex/
├── SKILL.md                  # Skill 入口，给 AI 读的工作流程
├── assets/
│   ├── hithesis.sty          # 版式宏包，规范全在这里
│   ├── template.tex          # 完整论文骨架
│   └── refs.bib              # GB/T 7714 参考文献样例
├── references/
│   └── format-spec.md        # 规范原文，格式有疑问以它为准
└── scripts/
    ├── new_project.ps1       # 建工程
    ├── build.ps1             # 四遍编译 + 结果汇总
    └── check_layout.py       # PDF 版面核验
```

---

## 许可

MIT License，见 [LICENSE](LICENSE)。
