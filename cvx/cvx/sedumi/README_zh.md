# SeDuMi：对称锥优化

#### [点击此处](https://github.com/sqlp/sedumi/releases/latest) 下载最新的 SeDuMi 捆绑包。这些捆绑包现在包含适用于 Windows、Linux 和 macOS（Intel 和 Apple Silicon）的预编译 MATLAB 和 Octave MEX 文件。

**SeDuMi（自对偶最小化）** 是一个用于解决
涉及线性方程和不等式、
二阶锥约束以及半定约束（线性矩阵
不等式）的凸优化问题的 Matlab/GNU Octave 软件包。

请注意，这是 SeDuMi 的*非官方*仓库。
[官方 SeDuMi 站点](https://sedumi.ie.lehigh.edu/) 由
[CORAL 实验室](https://coral.ise.lehigh.edu/) 在
[Lehigh University](https://www.lehigh.edu/) 的
[工业与系统工程系](https://engineering.lehigh.edu/ise) 托管。
此仓库最初并不打算成为最后一个官方 SeDuMi 版本的永久分支。
然而，此仓库包含一个仍在维护的 SeDuMi 版本。

此版本的 SeDuMi 根据
[GNU 通用公共许可证 2.0](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html) 分发。

## 安装说明

下载并将解压后的 SeDuMi 目录添加到 Matlab 加载路径，
然后运行

    install_sedumi

此版本的 SeDuMi 附带适用于 Matlab（MS Windows、
Linux 和 macOS）的预编译二进制文件。如果二进制文件在您的系统上无法工作，
请尝试运行

    install_sedumi -rebuild

请注意，您可能需要先为 Matlab 安装编译器。
使用 GNU Octave 时，二进制文件会自动编译。

## 开发历史

原始版本由 Jos. F. Sturm 开发，他不幸于 2003 年去世。
开发在 [Prof. Tamás Terlaky](https://coral.ise.lehigh.edu/terlaky/) 的指导下由前
博士生 Imre Pólik 和 Oleksandr Romanko 继续。

当然，像许多开源项目一样，它从其他人的贡献中受益匪浅，
包括 [YALMIP](https://yalmip.github.io/) 和 [CVX](http://cvxr.com) 的开发者，
这两个使用 SeDuMi 作为求解器的优化建模框架。
这些软件包的作者与奥克兰理工大学的 [Jonathan Currie](http://www.i2c2.aut.ac.nz/) 共同管理此仓库。

有关每个 SeDuMi 版本的更改列表，请查看文件
[Changelog.md](https://github.com/sqlp/sedumi/blob/master/Changelog.md)。

## 引用

如果您发现此软件有用，请在您的出版物中按如下方式引用：

```
@article{doi:10.1080/10556789908805766,
  author = {Sturm, Jos F.},
  title = {Using SeDuMi 1.02, A {MATLAB} toolbox for optimization over symmetric cones},
  journal = {Optimization Methods and Software},
  volume = {11},
  number = {1-4},
  pages = {625-653},
  year  = {1999},
  doi = {10.1080/10556789908805766},
  URL = {https://doi.org/10.1080/10556789908805766}
}
```

原始来源说明：

文件 `ordmmd.c` 和 `symfct.c` 是 Esmond G. Ng 和 Barry W. Peyton（橡树岭国家实验室，1994 年）的 Fortran 模块的 C 语言版本，
其中大部分基于 Joseph W.H. Liu（滑铁卢大学，1984 年）的 SPARSPAK-A RELEASE III。

此发行版中的所有其他文件由 Jos F. Sturm（蒂尔堡大学，2001 年）编写，
由 Imre Polik（加拿大汉密尔顿麦克马斯特大学）更新和进一步开发。

## 报告问题

欢迎您在 [GitHub 问题页面](https://github.com/sqlp/sedumi/issues) 上提交错误报告或请求帮助。
我们不能保证它们会得到及时处理，
但我们会尽力而为。

### 开发说明

截至 2024 年 4 月，此仓库使用
[GitHub Actions](https://github.com/features/actions) 为 Linux、Windows 和 macOS（包括 Intel 和 Apple
Silicon 变体）编译 MEX 文件。每当新的 Git 标签被推送到
仓库时，这些操作会自动创建该版本代码的 `.zip` 和 `.tgz`
捆绑包，包括那些编译好的 MEX 文件，并将这些捆绑包发布到
[发布页面](https://github.com/sqlp/sedumi/releases)。

如果您希望为此仓库贡献修复或改进，请随时提交
[拉取请求](https://github.com/sqlp/sedumi/pulls)。