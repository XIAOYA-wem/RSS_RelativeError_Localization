## SDPT3 版本 4.0：用于半定-二次-线性规划的 MATLAB/Octave 软件
### [Kim-Chuan Toh](https://blog.nus.edu.sg/mattohkc/)、[Michael J. Todd](https://people.orie.cornell.edu/miketodd/todd.html) 和 [Reha H. Tütüncü](https://www.math.cmu.edu/~reha/)

#### [点击此处](https://github.com/sqlp/sdpt3/releases/latest) 下载最新的 SDPT3 捆绑包。这些捆绑包现在包含适用于 Windows、Linux 和 macOS（Intel 和 Apple Silicon）的预编译 MATLAB 和 Octave MEX 文件。

SDPT3 是一个用于解决涉及线性方程和不等式、二阶锥约束以及半定约束（线性矩阵不等式）的凸优化问题的 Matlab 软件包。

这是 SDPT3 的*非官方*仓库。[官方 SDPT3 网站](https://blog.nus.edu.sg/mattohkc/softwares/sdpt3/) 和 [另一个 GitHub 仓库](https://github.com/Kim-ChuanToh/SDPT3) 由 SDPT3 的合著者、新加坡国立大学数学教授 [Kim-Chuan Toh](https://blog.nus.edu.sg/mattohkc/) 管理。

此仓库由 MATLAB 凸优化贡献者社区管理，包括：

- [Michael Grant](http://cvxr.com/bio)，
  [CVX](http://cvxr.com/cvx) 的开发者
- [Johan Löfberg](https://liu.se/en/employee/johlo46)，
  [YALMIP](https://yalmip.github.io/) 的开发者

*我们的意图不是让此仓库成为 SDPT3 的独立分支*。为此：

   + 我们将定期监控[官方站点](https://blog.nus.edu.sg/mattohkc/softwares/sdpt3/)的更新，并将找到的任何更新合并到此仓库中。
   + 我们进行的任何改进都将提交给作者，以便包含在官方发布中。

话虽如此，此发行版与目前发布在主站点上的版本在几个方面*确实*不同：

   + 添加了*初步*的 Octave 3.8.0 及更高版本支持。虽然我们发现它运行良好，
     但由于缺乏测试，您可能会遇到偶尔的错误或不兼容。
   + 安装程序已被替换。新的安装程序仅当 MEX 文件尚不存在时才会构建它们
     （除非给出 "-rebuild" 标志）。它还会在必要时设置 MATLAB 路径。
     *目前，Octave 用户需要构建自己的 MEX 文件。*
   + ".dll" 文件已被删除。使用非常旧版本 MATLAB 的用户需要重新构建它们。
     维护者不再保留那么旧的 MATLAB 版本，因此它们无法再被验证。
   + 代码已重新格式化和清理，以消除 MATLAB 代码分析器的所有警告。
   + 已删除不再使用的旧文件。（这就是仓库的用途！）

欢迎您在此仓库的 [GitHub 问题页面](https://github.com/sqlp/sdpt3/issues) 上提交错误报告，但我们不能保证它们会得到及时处理。

引用：

   + K.C. Toh, M.J. Todd, and R.H. Tutuncu, SDPT3 — a Matlab software package for semidefinite programming, Optimization Methods and Software, 11 (1999), pp. 545–581.
   + R.H Tutuncu, K.C. Toh, and M.J. Todd, Solving semidefinite-quadratic-linear programs using SDPT3, Mathematical Programming Ser. B, 95 (2003), pp. 189–217.

此版本的 SDPT3 根据 GNU 通用公共许可证 2.0 分发。有关更多详细信息，请参阅包含的文件 [Copyright](https://github.com/sqlp/sdpt3/blob/master/Copyright) 和 [GNU_General_Public_License_v2](https://github.com/sqlp/sdpt3/blob/master/GNU_General_Public_License_v2)。

### 开发说明

截至 2024 年 4 月，此仓库使用
[GitHub Actions](https://github.com/features/actions) 为 Linux、Windows 和 macOS（包括 Intel 和 Apple
Silicon 变体）编译 MEX 文件。每当新的 Git 标签被推送到
仓库时，这些操作会自动创建该版本代码的 `.zip` 和 `.tgz`
捆绑包，包括那些编译好的 MEX 文件，并将这些捆绑包发布到
[发布页面](https://github.com/sqlp/sdpt3/releases)。

如果您希望为此仓库贡献修复或改进，请随时提交
[拉取请求](https://github.com/sqlp/sdpt3/pulls)。