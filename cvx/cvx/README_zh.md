# CVX：一种用于规范凸编程的系统

#### [点击此处](https://github.com/cvxr/cvx/releases/latest) 下载此仓库的捆绑包，包括预编译的 MEX 文件。

### 重要更新

此仓库正在成为 CVX 的*官方*源代码。我们将更新[原始网站](https://cvxr.com/cvx)及其[下载页面](https://cvxr.com/cvx/download)，链接回此站点。当此工作完成后，此处托管的 CVX 捆绑包将为 Windows、Linux、macOS Intel 和 macOS Apple Silicon 提供预编译的 Matlab MEX 文件。此外，Mosek 和 Gurobi 求解器填充程序的开源版本将可用。请在此处和[网站](https://cvxr.com/cvx)上关注进一步进展。

### 介绍

CVX 是一个用于凸优化的 Matlab 软件包。
要了解更多关于 CVX 是什么以及如何使用它的信息，请访问我们的
[网站](https://cvxr.com/cvx)，阅读
[用户指南](https://cvxr.com/cvx/doc)，并浏览
[示例库](https://cvxr.com/cvx/examples)。

获取 CVX 的最佳方式是访问此仓库的
[发布页面](https://github.com/cvxr/CVX/releases/latest/)，并下载 `cvx.tgz` 或 `cvx.zip`。
这些归档文件包含：

- 完整的 CVX 代码库
- [SeDuMi](https://github.com/sqlp/sedumi) 和
  SDPT3 [SDPT3](https://github.com/sqlp/sdpt3) 求解器的完整副本
- Gurobi、Mosek 和 GLPK 的附加填充程序。求解器（以及
  任何所需的许可证）必须由用户提供。
- 适用于 Windows、macOS 和 Linux 的预编译 MEX 文件
- HTML 和 PDF 版本的文档

### 关于此仓库

目前，这是我们内部开发仓库主分支的*过滤*镜像。此内部仓库包括
尚未准备好或不可用于重新分发的代码。其中一些代码
严格构建用于支持我们的双源方法，因此
不再需要。然而，那里仍然有一些额外的代码，
可能对用户有价值，我们打算
随着时间的推移将其引入此处。

### 支持

有四种主要的获取 CVX 支持的机制：

- [用户指南](https://cvxr.com/cvx/doc)。PDF 和 HTML 版本
  的指南包含在 `cvx.zip` 和 `cvx.tgz` 捆绑包中。
  [文档源代码](https://github.com/cvxr/CVX/tree/master/doc)
  也可在仓库中找到。

- [示例库](https://cvxr.com/cvx/examples/)。许多用户
  问题可以通过对这些示例之一进行轻微修改来解决。
  示例代码也包含在 `cvx.zip`
  和 `cvx.tgz` 捆绑包的 `examples/` 子目录中，并且
  [在仓库中](https://github.com/cvxr/CVX/tree/master/examples)。

- [CVX 论坛](https://ask.cvxr.com/) 是一个基于 Discourse 的
  服务器，完全专注于 CVX 使用。

- [Computational Science Stack Exchange](https://scicomp.stackexchange.com/)
  是一个很棒的社区驱动的 Q&A 网站，涵盖各种
  计算科学主题，包括凸优化。
  对于不一定特定于 CVX 的问题，这是一个完美的选择。

CVX 论坛上最重要的一页是 FAQ：

> [***为什么 CVX 不接受我的模型？先读这个！***](https://ask.cvxr.com/t/why-isnt-cvx-accepting-my-model-read-this-first/570)

*每个*尝试使用 CVX 的人都应该阅读该页面！它将
节省大量挫败感。

支持 CVX 用户是一项具有挑战性的工作，因为使用软件时
会出现多个*类别*的问题；
包括但不限于：

1. 涉及凸优化的通用挑战，尤其是
   确定给定模型是否为凸模型的挑战。
   请参阅 [FAQ](https://ask.cvxr.com/t/why-isnt-cvx-accepting-my-model-read-this-first/570)。
2. 规范凸编程框架的严格性引起的困难。
   再次，请参阅
   [FAQ](https://ask.cvxr.com/t/why-isnt-cvx-accepting-my-model-read-this-first/570)。
3. 由模型缩放问题引起的数值问题，甚至是底层求解器软件的
   错误或限制。
   [论坛](https://ask.cvxr.com/) 有时可以在此提供帮助。
4. 由软件的*意外*行为引起的*实际错误*。

我们的经验是，*绝大多数*用户问题属于
前三个类别之一；一小部分属于
类别 4。换句话说，*大多数用户问题不是错误*。

这并不意味着 CVX 没有错误！如果您确实排除了
上述问题类别 1-3 的争议，包括彻底
理解
[FAQ](https://ask.cvxr.com/t/why-isnt-cvx-accepting-my-model-read-this-first/570)，
您可能希望向此仓库的
[问题跟踪器](https://github.com/cvxr/CVX/issues) 提交错误请求。

不幸的是，目前无法承诺对错误进行紧急处理，但
随着贡献者社区的培育，他们将开始能够
处理问题，甚至可能提供新功能。此外，
如果我们确定一个问题*不是*错误，它将被关闭，通常
没有回应。因此，我们真诚地建议用户在考虑提交问题之前
先使用 [CVX 论坛](https://ask.cvxr.com/)。

_此软件包的原始作者
无法直接提供协助。_ 发送给作者的
支持电子邮件将不会得到回复。

### 引用 CVX

您是否在将要发表的研究工作中使用 CVX？如果是，请在您的出版物中明确
提及我们的工作。我们在文档的
[引用 CVX](https://cvxr.com/cvx/doc/citing.html) 页面上提供了示例语言、引用
条目，甚至 BiBTeX 引用代码。

### 许可证

此仓库中的大多数文件受我们基于
[GPLv3](https://www.gnu.org/licenses/gpl-3.0.html) 的
[CVX 标准许可证](https://cvxr.com/cvx/doc/license.html) 条款约束。请
参阅分发中包含的文件
[LICENSE.txt](https://github.com/cvxr/CVX/blob/master/README.txt) 和
[GPL.txt](https://github.com/cvxr/CVX/blob/master/GPL.txt)，
以获取有关许可证的更多详细信息。

`examples/` 子目录中示例库的内容
是*公共领域*。我们要求如果您在自己的工作中使用任何此内容，
请注明出处和其中引用的任何特定作者。

感谢您对 CVX 的兴趣！
Michael Grant 和 Stephen Boyd