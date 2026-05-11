# SeDuMi 示例问题

此文件夹包含一些您可以使用 SeDuMi 尝试的示例问题。
更多问题请参见 Hans D. Mittelmann 的主页
http://plato.asu.edu/sub/testcases.html。

- **arch0.mat**：来自 Biran Borchers 维护的 SDPLIB 集的中等规模 SDP 问题。
  此特定问题是一个桁架拓扑设计问题，
  由 Katsuki Fujisawa 贡献。有关详细信息，请参阅

  > T. Nakamura and M. Ohsaki. A Natural Generator of Optimum Topology of
  > Plane Trusses for Specified Fundamental Frequency.  Computer Methods in
  > Applied Mechanics and Engineering 94(1992):113-129.
  > DOI: [10.1016/0045-7825(92)90159-H](https://doi.org/10.1016/0045-7825(92)90159-H).

  最优值为 `-5.66517e-01`。

- **control07.mat**：同样来自 SDPLIB，一个来自控制和系统理论的问题，
  由 Katsuki Fujisawa 贡献。有关详细信息，请参阅

  > K. Fujisawa, M. Fukuda, M. Kojima, and K. Nakata.  Numerical Evaluation
  > of SDPA (Semidefinite Programming Algorithm)  Technical Report B-330,
  > Department of Mathematical and Computing Sciences, Tokyo Institute of
  > Technology, September, 1997.

  最优值为 `-2.06251e+01`。

- **nb.mat**：此问题由 Robert Vanderbei 提供，曾在
  [第 7 届 DIMACS 计算挑战赛](http://archive.dimacs.rutgers.edu/Challenges/Seventh/) 中使用。
  这是一个中等规模的混合二阶/线性问题。

  最优值为 `-0.05070309`。

- **OH_2Pi_STO-6GN9r12g1T2.mat**：这是一个来自
  电子结构计算的中等规模 SDP 问题。有关详细信息，请参阅

  > Z. Zhao, B. J. Braams, M. Fukuda, M. L. Overton, and J. K. Percus,
  > "The reduced density matrix method for electronic structure calculations
  > and the role of three-index representability", October, 2003.
  > DOI: [10.1063/1.1636721](https://doi.org/10.1063/1.1636721).

  以及 http://mf.c.titech.ac.jp/mituhiro/software.html。报告的能量为
  `-75.1014` 减去排斥能 `4.3656986614` 并由于问题表述而取负。

  最优值为 `7.946708e+01`。

- **trto3.mat**：Kocvara 的问题，来自单载荷桁架拓扑设计。
  通常表述为 LP，此处为测试目的重新表述为 SDP。
  有关详细信息，请参阅

  > A. Ben-Tal and A. Nemirovski. Lectures on Modern Convex Optimization.
  > MPS-SIAM Series on Optimization. SIAM Philadelphia, 2001.
  > DOI: [10.1137/1.9780898718829](https://doi.org/10.1137/1.9780898718829).

  > M. Kocvara and J. Zowe. How mathematics can help in design of mechanical
  > structures. In D.F. Griffiths and G.A. Watson, eds., Numerical Analysis
  > 1995, Longman, Harlow, 1996, pp. 76--93.

- **quantum.mat**：来自量子信息理论的传统问题，
  它计算成功区分两种量子态的概率。
  用于测试 SeDuMi 对复数的支持。
  有关详细信息，请参阅

  > [Quantum state discrimination](https://en.wikipedia.org/wiki/Quantum_state_discrimination)

  最优值为 `-0.75395345`