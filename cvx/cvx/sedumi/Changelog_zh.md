# SeDuMi 更新日志

## SeDuMi 1.3.7 (2023-03-18)

> https://github.com/sqlp/sedumi/compare/v1.3.6...v1.3.7

- 修复的错误：
  - [#79: sedumi.m: 使用 Matlab 续行符](https://github.com/sqlp/sedumi/issues/79)

## SeDuMi 1.3.6 (2023-03-17)

> https://github.com/sqlp/sedumi/compare/v1.3.5...v1.3.6

- 修复的错误：
  - [#73: 修复缩进以消除编译警告](https://github.com/sqlp/sedumi/issues/73)
  - [#74: 修复复数接口](https://github.com/sqlp/sedumi/issues/74)
  - [#75: 移除函数句柄矩阵的 eigs 警告](https://github.com/sqlp/sedumi/issues/75)
  - [#76: install_sedumi.m: 移除 try-catch 块](https://github.com/sqlp/sedumi/issues/76)
  - [#77: sedumi_version.m: 使 SeDuMi 版本可检测](https://github.com/sqlp/sedumi/issues/77)
  - [#78: 添加复数单元测试](https://github.com/sqlp/sedumi/issues/78)

非常感谢 @araujoms 对此版本的主要贡献。

## SeDuMi 1.3.5 (2021-06-15)

> https://github.com/sqlp/sedumi/compare/v1.3.4...v1.3.5

- 合并了 Michael C. Grant 的 "MEX-free implementation of pretransfo and posttransfo" 分支。
- 改进了 `install_sedumi.m` 函数。
- 使用 GitHub Actions 进行 CI 测试。
- 修复的错误：
  - [#64: minpsdeig.m 中的函数句柄问题](https://github.com/sqlp/sedumi/issues/64)
  - [#18: eigK.m 中的拼写错误](https://github.com/sqlp/sedumi/issues/18)
  - [#15: 结果显然不是确定性的？](https://github.com/sqlp/sedumi/issues/15)

## SeDuMi 1.3.4 (2020-01-09)

> https://github.com/sqlp/sedumi/compare/v1.3.2...v1.3.4
>
> 注意：版本 1.3.3 未正式发布。

- 七年中的许多错误修复。

## SeDuMi 1.3.2 (2013-07-24, Michael Grant)

> https://github.com/sqlp/sedumi/compare/v1.3.1...v1.3.2

- 将 CVX 和 SeDuMi/Octave 的更改合并到发行版中。
- 进一步更改以抑制 Matlab 代码分析器警告。
- 为 Octave 兼容性移除了 `givens.h` 对 `matrix.h` 的依赖；
  修复了 `givensrot.c` 的断言问题。

## SeDuMi 1.3.1 (2013-04-04)

> https://github.com/sqlp/sedumi/compare/v1.3.0...v1.3.1

- 更正了 `sedumi.m` 和 `getada.m` 中的错误。
- 根据 mlint 建议更新了 .m 文件。
- 在 pretransfo 中注释了 `length(b)` 与 `length(c)` 的检查。
- 重新编译了 Windows mex 文件，为 MATLAB v8 更新了 `install_sedumi.m`

## SeDuMi 1.1 自 1.05R5 以来的新功能

- 2010-02-15 修复：全局变量用于一些大型数据结构（ADA, At）。

- 2010-02-15 修复：`getada1` 和 `getada2` 已回溯到 Matlab，
  由于并行 BLAS，这实际上提高了速度。

- 2009-11-25 修复：`getsymbada.m` 中的计算已重新组织以提高速度。

- 2009-11-15 修复：`psdeig`、`psdinvscale`、`psdjmulv`、`psdfactor`、
  `psdscale` 和 `triumtriu` mex 文件已被纯 Matlab 等效物替换。

- 2009-09-05 修复：SeDuMi 现在使用挂钟时间而不是 cputime，因为
  在并行处理环境中 CPU 时间具有误导性。
  它在 `info.walltime` 中报告。`info.cpusec` 包含总 CPU 时间，
  可能超过挂钟时间。

- 2009-08-05 修复：根据 Didier Henrion 和其他人的反馈，排名
  和不可行性检测代码已被修改。

- 2009-05-10 修复：Michael C. Grant 修改了一些文件以在 64 位版本下编译。

- 2009-05-10 修复：Michael C. Grant 提供了一个新的安装程序脚本。

- 2009-05-10 修复：`blkaux.c` 中的一些 BLAS 调用已修复。

- 2008-04-09 修复：使用 BLAS 提高性能。

- 2008-04-09 修复：SeDuMi 现在可在 64 位操作系统上运行。

- 2006-10-14 修复：Michael C. Grant 贡献了一个关于处理 2 维 Lorentz 锥的错误修复。

- 2006-10-10 修复：转换文件夹中提供了一个全新的、完全重写的 SDPA 格式阅读器。
  它速度快且遵循 SDPA 标准。

- 2006-10-10 修复：Michael Grant 更正了后处理阶段的一个错误。

- 2006-10-10 修复：半定预处理假设没有自由变量。

- 2006-10-10 修复：Matlab R2006b 不支持 `fid=0` 的 `fprintf`
  （即无输出）。提供了一个解决方法。感谢 Johan Löfberg。

- 2006-10-10 修复：如果打开错误度量，则解决方案不正确。

- 2006-07-12 修复：Paul Tseng 在使用自由变量与旋转 Lorentz 锥时发现了一个错误。

- 2005-06-22 修复：Johan Löfberg 报告了一个关于自由变量处理的错误，
  现已发布修复版本。

- 2005-06-21 修复：Michael C. Grant 报告了一个关于复变量的错误，
  现已提供正确版本。

- 2005-06-10 修复：`&&` 和 `||` 被替换为 `&` 和 `|`，以使
  软件包与 Matlab 6.0（R12）兼容。

- 2005-05-10 功能：二进制文件现在从 Matlab 构建，有关详细信息，请参阅 `Install.txt`。

- 2005-03-02 修复：帮助部分末尾的 `'See also'` 引用现在可点击。

- 2005-03-02 修复：如果 ADA 实际上是密集的，则不执行符号 Cholesky
  分解和最小度排序。
  此外，在这种情况下，`SYMBADA` 直接创建为完全密集的 1 矩阵，
  存储为稀疏。

- 2005-03-02 功能：包含一个简单的启发式方法来打开/关闭步长微分。

- 2005-03-02 功能：控制预处理的新选项：`pars.free`、`pars.sdp`。

- 2005-03-02 功能：现在包含预处理例程。
  对角 SDP 块被转换为非负变量。
  自由变量在二次锥中处理，
  在线性部分检测到拆分的自由变量。
  在预处理结束时更正 A 的稀疏结构。

- 2005-03-02 修复：新默认值。
  `pars.eps = 1e-8`、`pars.stepdif = 2`、`pars.cg.qprec = 1`。

- 2005-02-02 功能：如果 `pars.errors=1`，则 SeDuMi 输出
  在可用的第 7 届 DIMACS 挑战论文中定义的六个错误度量
  <http://plato.asu.edu/dimacs/node3.html>。
  这些在 `info.err1`、...、`info.err6` 中。

- 2005-01-20 修复：`sdmaux*` 文件中的微小速度改进（循环展开）。

- 2005-01-10 修复：`popK.m` 中的微小速度改进。

- 2005-01-10 修复：`blkchol` 现在直接从 `SeDuMi.m` 调用，无需
  `sparchol`。

- 2005-01-10 修复：`Amul.m` 中的一个小更改导致了中等规模问题的
  显著速度提升。
  此外，如果 `c` 和 `x` 是稀疏的，`sum(c.*x)` 比 `c'*x` 快得多。
  教训是：对稀疏矩阵进行转置很慢。

- 2004-01-03 修复：修复了 `wregion.m` 中关于除以零的一个小错误。
  （Johan Löfberg）

- 2004-11-29 修复：C 代码中许多检查数据有效性的 if-then 语句被替换为 `mxAssert` 语句。
  唯一的例外是内存失败检查。

- 2004-11-29 功能：计时已更改。
  到目前为止，SeDuMi 报告了在主 IPM 循环中花费的 CPU 时间。
  现在 `info.timing` 是一个向量，分别包含在预处理、
  IPM 和后处理中花费的时间。
  旧的 `info.cpusec` 包含算法的总时间。
  现在这没有太大区别，因为 99% 的时间花费在
  IPM 循环中，但如果在预处理和后处理中添加更多内容，
  这可能是一个问题。

- 2004-11-11 修复：使用 M-Lint 清理了代码。
  所有未使用的变量和从未使用的赋值已被移除。
  所有可能的 `|` 和 `&` 都被替换为 `||` 和 `&&`。
  这加快了预处理阶段的条件语句。
  未使用的 .m 和 .c 文件已从发行版中移除。

- 2004-11-03 功能：pars.stopat 现在可以是一个向量。
  算法在 `pars.stopat` 中指定的每次迭代时进入调试模式。
  顺序无关紧要，无效值将被忽略。