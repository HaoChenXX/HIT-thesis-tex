---
name: hit-thesis-tex
description: 按《哈尔滨工业大学本科毕业论文（设计）书写格式规范》用 LaTeX(XeLaTeX) 排版论文，输出 .tex 源文件与渲染好的 .pdf。已内置版式宏包 hithesis.sty（A4、上下2.54cm/左右3.17cm、正文宋体小4号、固定行距20磅、章18pt/节16pt/条14pt/款12pt 黑体加粗、三线表、表题上图题下、公式(章-序)、GB/T 7714 参考文献上标引用、页眉小5号+居中页码）。当用户引用本 skill（如"用 hit-thesis-tex""按 HIT 规范排版""按哈工大格式排"）、要求把论文/毕设/限载论文内容排成 LaTeX 并出 PDF，或要求检查现有 tex/PDF 是否符合哈工大格式时使用。
user-invocable: true
---

# HIT 本科毕业论文 LaTeX 排版

把用户给的内容排成符合《哈尔滨工业大学本科毕业论文（设计）书写格式规范》的 LaTeX 工程，**交付 .tex 与 .pdf 两个文件**。

版式已全部实现在 `assets/hithesis.sty` 里。不要重写版式，不要用 `\textbf`/`\vspace` 手工模拟字号行距——只写内容 + 用本文列出的环境。

## 资源位置

| 路径 | 用途 |
|---|---|
| `assets/hithesis.sty` | 版式宏包（已实现全部规范，勿改；只有用户明确要求改字号时才改这里） |
| `assets/template.tex` | 完整论文骨架：封面→摘要→Abstract→目录→正文→参考文献→附录→致谢→声明 |
| `assets/refs.bib` | GB/T 7714 参考文献库样例 |
| `references/format-spec.md` | 规范原文。格式有疑问时以它为准 |
| `scripts/new_project.ps1` | 在目标目录生成工程（复制 sty/bib/template） |
| `scripts/build.ps1` | 编译：xelatex → biber → xelatex ×2，并汇总错误/缺字/Overfull |
| `scripts/check_layout.py` | 核验 PDF：纸张、页边距、正文字号、章标题字号 |

## 工作流程

1. **定目录**：`<论文题目>` 或用户指定目录。已存在同名论文工程则直接在原工程上改。
2. **建工程**：`pwsh scripts/new_project.ps1 -Target <目录>`（生成 `main.tex`、`hithesis.sty`、`refs.bib`）。
   若手工复制：把 `assets/{hithesis.sty,refs.bib,template.tex}` 拷过去，`template.tex` 改名 `main.tex`。
3. **填内容**：改 `main.tex` 的论文信息宏（`\thesistitlecn`、`\thesistitleen`、`\thesisauthor`、`\thesisschool`、`\thesismajor`、`\thesisclass`、`\thesisadvisor`、`\thesisdate`），再把各章正文替换进去。
   - 用户给 Markdown/Word 稿：`#` → `\chapter`，`##` → `\section`，`###` → `\subsection`，`####` → `\subsubsection`；段落合并为自然段，不要保留硬换行。
   - 用户只给题目或大纲：用模板骨架起稿，缺内容处写占位文字并明确告诉用户哪些待补。
4. **编译**：`pwsh scripts/build.ps1 -Dir <目录> -Job main`（首次可加 `-Clean`）。
   验收硬指标：**错误 0、缺字警告 0、Overfull 尽量 0**，并生成 `main.pdf`。
5. **自检**：`python scripts/check_layout.py <目录>/main.pdf`；再抽看 PDF 的封面、摘要、目录、含图表的一页，确认字号/三线表/题注位置/编号正常。
6. **交付**：给出 `.tex` 与 `.pdf` 的完整路径链接，说明本次排版依据（规范条目）、以及用户还需补什么。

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

## 注意

- 只交付排版结果，不改写用户的研究内容；删改文字前先问。
- 不要为了让版面好看而违反规范（例如缩小页边距、改字号、去掉题注）。
- 编译产物只保留 `main.tex`、`hithesis.sty`、`refs.bib`、`main.pdf` 与用户图片；临时文件可清理。
