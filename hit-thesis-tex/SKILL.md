---
name: hit-thesis-tex
description: 按《哈尔滨工业大学本科毕业论文（设计）书写格式规范》用 LaTeX(XeLaTeX) 排版论文，输出 .tex 源文件与渲染好的 .pdf。已内置版式宏包 hithesis.sty（A4、上下2.54cm/左右3.17cm、正文宋体小4号、固定行距20磅、章18pt/节16pt/条14pt/款12pt 黑体加粗、三线表、表题上图题下、公式(章-序)、GB/T 7714 参考文献上标引用、页眉小5号+居中页码）。当用户引用本 skill（如"用 hit-thesis-tex""按 HIT 规范排版""按哈工大格式排"）、要求把论文/毕设/限载论文内容排成 LaTeX 并出 PDF，或要求检查现有 tex/PDF 是否符合哈工大格式时使用。
user-invocable: true
---

# HIT 本科毕业论文 LaTeX 排版

把用户给的内容排成符合《哈尔滨工业大学本科毕业论文（设计）书写格式规范》的 LaTeX 工程。

**开始排版前先问用户两件事**：① 成品要不要摘要、目录、参考文献、附录、致谢、声明等部分（多选）；② 交付物是 `.tex`、`.pdf` 还是两者都要。课程/技术报告常用精简配置，正式毕设用完整配置。详见下面"工作流程"第 2 步。

版式已全部实现在 `assets/hithesis.sty` 里。不要重写版式，不要用 `\textbf`/`\vspace` 手工模拟字号行距——只写内容 + 用本文列出的环境。

## 资源位置

| 路径 | 用途 |
|---|---|
| `assets/hithesis.sty` | 版式宏包（已实现全部规范，勿改；只有用户明确要求改字号时才改这里） |
| `assets/template.tex` | 完整论文骨架，用 `%%PART:名字-起/止` 成对标记 8 个可删部分 |
| `assets/refs.bib` | GB/T 7714 参考文献库样例 |
| `references/format-spec.md` | 规范原文。格式有疑问时以它为准 |
| `scripts/new_project.ps1` | 在目标目录生成工程；`-Parts` 选择保留哪些部分，`-ListParts` 列出可选名 |
| `scripts/build.ps1` | 编译：xelatex → biber → xelatex ×2，并汇总错误/缺字/Overfull |
| `scripts/check_layout.py` | 核验 PDF：纸张、页边距、正文字号、章标题字号 |

## 工作流程

1. **定目录**：`<论文题目>` 或用户指定目录。已存在同名论文工程则直接在原工程上改。

2. **先问两件事**（用户已在需求里明确说过的就跳过，不要重复追问）：

   **（a）成品包含哪些部分**（多选）。按地位分三组，**没有"单选"选项，每个都问"要不要"**：

   | 组 | 部分名 | 说明 | 课程报告 |
   |---|---|---|---|
   | 前置 | `cover` | 封面 | 常要 |
   | | `cnabstract` | 中文摘要+关键词 | 常要 |
   | | `enabstract` | 英文摘要+Keywords | 常删 |
   | | `toc` | 目录 | 篇幅短可删 |
   | 主体 | `refs` | 参考文献 | 常要 |
   | 后置 | `appendix` | 附录 | 常删 |
   | | `acknowledgement` | 致谢 | 常删 |
   | | `declaration` | 原创性声明与使用授权书 | 常删 |

   **（b）交付物**：只出 `.tex`、只出 `.pdf`、还是 `.tex` + `.pdf`（默认推荐 `.tex` + `.pdf`）。

   提问方式：先说明"课程报告/技术报告通常不需要英文摘要、附录、致谢、声明，正式毕设需要全部"，再列出可选项让用户多选。用户说"都要"就传 `-Parts all`，说"不要这些"就按具体清单传。

3. **建工程**：按上一步选择传参。

   ```powershell
   # 完整毕设（全部部分）
   pwsh scripts/new_project.ps1 -Target <目录> -Parts all

   # 课程/技术报告：封面 + 中文摘要 + 目录 + 参考文献
   pwsh scripts/new_project.ps1 -Target <目录> -Parts cover,cnabstract,toc,refs

   # 只要正文（连封面都不要）
   pwsh scripts/new_project.ps1 -Target <目录> -Parts none
   ```

   不传 `-Parts` 等同 `all`。脚本会删掉模板中未选部分，并把 `%%PART:` 标记一并清理，交付物里不会残留。查看全部可选名：`pwsh scripts/new_project.ps1 -ListParts`。

   若手工复制：把 `assets/{hithesis.sty,refs.bib,template.tex}` 拷过去，`template.tex` 改名 `main.tex`，再手工删掉 `%%PART:` 成对包裹的未选部分（以及标记本身）。

4. **填内容**：改 `main.tex` 的论文信息宏（`\thesistitlecn`、`\thesistitleen`、`\thesisauthor`、`\thesisschool`、`\thesismajor`、`\thesisclass`、`\thesisadvisor`、`\thesisdate`），再把各章正文替换进去。
   - 用户给 Markdown/Word 稿：`#` → `\chapter`，`##` → `\section`，`###` → `\subsection`，`####` → `\subsubsection`；段落合并为自然段，不要保留硬换行。
   - 用户只给题目或大纲：用模板骨架起稿，缺内容处写占位文字并明确告诉用户哪些待补。
   - **删了 `cover` 时**：`\begin{titlepage}` 整段已被移除，`\thesistitlecn` 等宏仍保留在导言区（无害），不用管。
   - **删了 `refs` 时**：正文里的 `\upcite{…}` 仍会正常渲染成 `[1]` 这样的上标编号，编译不报错。区别只是**不再输出参考文献列表页**，读者看不到编号对应的条目。所以要提醒用户：要么保留 `refs`，要么把正文里的 `\upcite` 一并去掉。

5. **编译**：`pwsh scripts/build.ps1 -Dir <目录> -Job main`（首次可加 `-Clean`）。
   验收硬指标：**错误 0、缺字警告 0、Overfull 尽量 0**，并生成 `main.pdf`。

6. **自检**：`python scripts/check_layout.py <目录>/main.pdf`；再抽看 PDF 的封面（若保留）、摘要（若保留）、目录（若保留）、含图表的一页，确认字号/三线表/题注位置/编号正常。
   **按用户选的部分逐项核对**：选了 `cnabstract` 就必须有中文摘要页，删掉的 `enabstract` 就不能出现。

7. **交付**：按第 2 步选定的交付形式给出文件。

   | 用户选择 | 交付内容 |
   |---|---|
   | `.tex` | 给出 `main.tex` 与 `hithesis.sty`、`refs.bib` 的路径；**仍需跑一遍编译**以确认源码无误，但 PDF 不作为交付物（可留在目录里） |
   | `.pdf` | 给出 `main.pdf` 路径 |
   | `.tex` + `.pdf` | 两者都给完整路径 |

   另需说明：本次排版依据的规范条目、本次包含/排除了哪些部分、用户还需补什么。


## 内容写法对照

| 要写的东西 | 写法 |
|---|---|
| 章（第1章） | `\chapter{绪论}\label{chap:intro}` |
| 节 / 条 / 款 | `\section{}` / `\subsection{}` / `\subsubsection{}`，各带 `\label{}` |
| 中文摘要 | `\begin{cnabstract} … \cnkeywords{词1；词2}\end{cnabstract}` |
| 英文摘要 | `\begin{enabstract} … \enkeywords{word1; word2}\end{enabstract}` |
| 三线表（表题在上） | `\begin{hittable}{表题}\label{tab:x}` + `\toprule/\midrule/\bottomrule` + `\end{hittable}` |
| 插图（图题在下） | `\begin{hitfigure}` + `\includegraphics` + `\caption{图题}\label{fig:x}` + `\end{hitfigure}` |
| 多子图 (a)(b) | `\begin{hitfigure}` 内放多个 `\begin{subfigure}{0.46\textwidth}`，各自 `\caption`，外层再 `\caption` |
| 公式 | `\begin{equation}…\label{eq:x}\end{equation}`，引用 `\eqref{eq:x}` → (2-1) |
| 表/图引用 | `表\ref{tab:x}`、`图\ref{fig:x}`（`\ref` 已输出 `1-1` 型编号） |
| 文献引用 | `\upcite{key}` → 上标 `[1]`；多条 `\upcite{key1,key2}` |
| 参考文献 | `refs.bib` 里写条目，正文 `\printbibliography` 自动按出现顺序编号 |
| 附录 | `\appendix` 后 `\chapter{…}`，编号变 A、式 (A-1) |
| 致谢/声明 | `\chapter*{致\quad 谢}` + `\addcontentsline{toc}{chapter}{致谢}` |
| 粗斜体向量 | `\bm{F}`（宏包内已映射为 `\symbfit`，不要 load `bm` 宏包） |

## 规范要点（已在 sty 实现，改动前先确认确实需要）

- 纸张 A4；上下 2.54cm，左右 3.17cm；正文宋体小4号(12pt)，行距固定 20 磅。
- 章标题：第1章，小2号(18pt) 黑体加粗居中；节 3号(16pt)、条 4号(14pt)、款 小4号(12pt) 黑体加粗顶格；编号与标题间空 1 格，标题末尾不加标点。
- 表题在上、图题在下，题注黑体 5 号(10.5pt)；表内文字 5 号宋体；三线表，禁止竖线；编号 `表2-1`、`图2-1`。
- 公式居中、编号右对齐，`(2-1)`；变量斜体，矩阵向量粗斜体。
- 参考文献 GB/T 7714-2015，5 号宋体，按正文出现顺序编号，上标引用；中文文献在前、英文在后。
- 页眉宋体小5号(9pt)，页码居中阿拉伯数字。
- 结构顺序：封面 → 中文摘要+关键词 → 英文摘要+Keywords → 目录 → 正文 → 参考文献 → 附录 → 致谢 → 原创性声明。

## 排错

| 现象 | 处理 |
|---|---|
| `Missing character` / PDF 里方框 | 该字符在 SimSun/Times 中不存在，换等价字符（如 `×`→`\times`、`≤`→`$\le$`）；`build.ps1` 会列出 |
| 参考文献为空 / 编号不变 | 缺 biber 遍：必须跑 `build.ps1`（四遍），不要只 `xelatex` 一次 |
| `! LaTeX Error: Command ... already defined` | 内容里重复定义了 sty 已有的命令，删掉自己的定义 |
| 表格超宽 | 缩列文字、`\zihao{5}` 已设，必要时改 `tabularx` 或缩小 `\tabcolsep`；`build.ps1` 报 Overfull 会指出行号 |
| 目标机器没有 SimSun/SimHei | 把 `\documentclass` 的 `fontset=windows` 改成 `fontset=fandol`（字形不同但可编译），并告知用户 |
| 目录页码/条目不对 | 再跑一遍 `build.ps1`（目录需要三遍）；新增章后必须重编译 |
| 删了 `refs` 后看不到文献列表 | 这是预期行为：`\upcite` 仍渲染成 `[1]`，但不输出参考文献页。要么保留 `refs`，要么把正文里的 `\upcite` 一并删掉 |
| `-Parts` 报"未知部分名" | 名字拼错。可用名：`cover` `cnabstract` `enabstract` `toc` `refs` `appendix` `acknowledgement` `declaration`，或 `all` / `none` |
| 交付的 `.tex` 里能看到 `%%PART:` | 用了手工复制方式建工程。手工删掉这些成对标记包裹的段落时，标记本身也要删 |

## 注意

- 只交付排版结果，不改写用户的研究内容；删改文字前先问。
- 不要为了让版面好看而违反规范（例如缩小页边距、改字号、去掉题注）。
- **按用户选定的部分交付，不要擅自加回被删掉的部分**（例如用户不要英文摘要，就别再塞一个）。
- 编译产物只保留 `main.tex`、`hithesis.sty`、`refs.bib`、`main.pdf` 与用户图片；临时文件可清理。
