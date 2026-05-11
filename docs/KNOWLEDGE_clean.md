


---


Pasted text.txtDocument

---


我会先围绕“节点、场景、边、通信半径、真实/仿真部署”抽取跨文献信息，然后只生成第 01 章，不展开 RSS 模型和 LSRE 推导。

---


01_WSN定位场景与节点布局

本章只建立“问题发生在哪里”：WSN 网络、节点、锚点、未知节点、非协作、协作、通信边、通信半径、全连接、仿真/真实部署等基础场景。不展开 RSS 模型细节，不推 LSRE，不写 SDP。该范围对应你指定的第 1 步目标。

1. WSN 节点定位问题的人话解释
无线传感器网络 WSN 可以理解为一组分布在某个区域内的无线节点。部分节点的位置已知，称为锚节点；部分节点的位置未知，需要通过无线测量来估计，称为未知节点、目标节点或源节点。
RSS 定位场景中，节点之间不需要额外测距硬件，只要能接收到信号强度，就可以根据“信号强度随距离增大而衰减”这一规律反推节点距离，再进一步估计未知节点坐标。Wang 2019、Tomic 2015、Ouyang 2010 都把 RSS/RSSI 定位放在 WSN 或 wireless localization 背景下，并且都区分非协作与协作定位场景。  
【综合推断】对本毕业设计而言，WSN 定位不是一个抽象数学问题，而是一个“已知锚点 + 待定位节点 + 节点间 RSS 测量边 + 中心处理器求解位置”的网络估计问题。后续 RSS 模型、相对误差准则、SDP 松弛都建立在这个场景层之上。
数学上，本章统一把二维 WSN 定位场景写成：
A={1,…,M}\mathcal{A}=\{1,\dots,M\}
S={1,…,N}\mathcal{S}=\{1,\dots,N\}
其中：

A\mathcal{A}：锚节点集合；

S\mathcal{S}：未知节点 / source node / target node 集合；

ai∈R2\mathbf{a}_i\in\mathbb{R}^2：第 ii 个锚节点位置，已知；

xj∈R2\mathbf{x}_j\in\mathbb{R}^2：第 jj 个未知节点位置，待估计；

MM：锚节点数量；

NN：未知节点数量。

本项目第一版建议默认二维静态场景，即：
ai=[ai,bi]T,xj=[xj,yj]T\mathbf{a}_i=[a_i,b_i]^T,\quad \mathbf{x}_j=[x_j,y_j]^T
3D 场景在多篇文献中被说明可以扩展，但主要推导和实验通常集中在 2D；因此第一版以 2D 为主是合理的。Wang 2019、Tomic 2015、Ouyang 2010 均以 2D 为主体，并说明或暗示 3D 可扩展。  

2. 节点类型
2.1 锚节点
锚节点是位置已知的节点。它们相当于定位系统中的“参照物”。未知节点能否被定位，很大程度取决于它能否从足够多、几何分布足够好的锚节点处获得 RSS 测量。
常见文献术语包括：
术语含义典型文献用法anchor node锚节点，位置已知Wang 2019、Tomic 2015、Ding 2022reference node / RN参考节点，位置已知Ouyang 2010sensor有时表示锚节点，有时表示普通传感器节点Shi 2020 中 sensors 用作已知位置测量节点base station基站型参考节点Ouyang 2010 的 wireless localization 语境
在本项目知识库中，统一使用：
ai=[ai,bi]T,i∈A\mathbf{a}_i=[a_i,b_i]^T,\quad i\in\mathcal{A}
表示锚节点坐标。
锚节点坐标默认已知且精确。Tomic 2015、Wang 2019、Ouyang 2010、Ding 2022 的第一版主线都采用锚节点位置已知设定。   
锚点位置误差属于后续拓展方向，不进入本章主线。卡片中关于 anchor uncertainty 的内容有限，第一版只标记为未来工作，不在 01 章展开。

2.2 未知节点
未知节点是位置待估计的节点。它可以是传感器节点、目标节点、源节点、移动台或普通无线节点，具体称呼取决于论文语境。
数学上统一写成：
xj=[xj,yj]T,j∈S\mathbf{x}_j=[x_j,y_j]^T,\quad j\in\mathcal{S}
如果只有一个未知节点，则写成：
x=[x,y]T\mathbf{x}=[x,y]^T
未知节点的核心特点是：

坐标未知；

能与锚节点或其他未知节点进行无线通信；

能产生或接收 RSS 测量；

在非协作定位中只依赖锚节点；

在协作定位中还会与其他未知节点互相提供测量信息。

Wang 2019 中，非协作是单源节点独立估计，协作是多个源节点联合估计；Ouyang 2010 也采用类似结构：非协作单个 BN，协作多个 BN。 

2.3 source / target / sensor / unknown node 的术语统一
不同论文对未知节点的称呼不同。为了后续知识库、代码和论文写作一致，本项目建议统一如下：
原文术语统一解释本项目统一写法source node发出信号、位置未知的源节点unknown/sourcetarget node待定位目标节点unknown/targetunknown node位置未知节点unknownsensor node有时指未知传感器，有时指普通节点需看上下文BN, blind nodeOuyang 2010 中的位置未知节点unknown/sourceRN, reference nodeOuyang 2010 中的位置已知参考节点anchor
【综合推断】后续毕业论文中可以这样处理术语：第一次出现时写“未知节点，也称 source/target node”，随后统一使用“未知节点”或“源节点”。代码中建议使用 targets 或 sources，不要混用 sensor，因为 sensor 在不同文献中容易同时指锚点和未知节点。

3. 节点布局方式
3.1 方形区域随机部署
最常见的仿真方式是在二维方形区域内随机生成未知节点位置，例如：
xj∼Uniform([0,L]×[0,L])\mathbf{x}_j\sim \text{Uniform}([0,L]\times[0,L])
或：
xj∼Uniform([−L,L]×[−L,L])\mathbf{x}_j\sim \text{Uniform}([-L,L]\times[-L,L])
Wang 2019 的实验设置中出现随机网络实验，锚节点位置随机生成但已知；其最终摘要卡片还提到典型实验为 100×100 m2100\times100\text{ m}^2、5 个锚节点、20 个源节点、全连接及通信半径扫描。 
Ding 2022 也采用仿真区域，并有真实实验；Shi 2020 的仿真为二维方形区域，真实实验为室内实验室。 
【综合推断】本项目第一版可以采用方形区域随机部署作为标准仿真入口，因为它便于做 Monte Carlo 实验，也便于扫描噪声、锚节点数、目标数和通信半径。

3.2 边界/角点锚节点部署
边界或角点锚节点部署是最容易解释、最容易复现实验结果的方式。典型做法是把锚节点放在方形区域的四角、边界中点或边界均匀采样点上。
数学上可写为：
ai∈∂Ω\mathbf{a}_i\in \partial\Omega
其中 Ω=[0,L]×[0,L]\Omega=[0,L]\times[0,L]，∂Ω\partial\Omega 表示区域边界。
例如 4 锚节点角点部署：
a1=(0,0),a2=(L,0),a3=(L,L),a4=(0,L)\mathbf{a}_1=(0,0),\quad
\mathbf{a}_2=(L,0),\quad
\mathbf{a}_3=(L,L),\quad
\mathbf{a}_4=(0,L)
【综合推断】边界/角点锚点部署适合本项目第一版，因为它能减少锚点几何退化问题，也方便解释“锚点包围未知节点时定位更稳定”。

3.3 规则锚点部署
规则锚点部署指锚节点按确定性几何模板放置，例如圆形均匀分布、矩形边界均匀分布、网格点分布等。
Ouyang 2010 的基线复现中常用圆形锚点网络思路；项目架构文档中也保留了 build_circle_anchor_network 用于 Ouyang 2010 基线复现，锚节点均匀分布在大圆上。
规则部署的优点是：

方便复现实验；

减少随机布局带来的偶然性；

有利于比较不同算法；

适合画拓扑图和单场景对比图。

局限是：真实 WSN 很少总是规则部署，因此规则部署不能完全代表随机网络性能。

3.4 不规则锚点部署
不规则锚点部署指锚节点位置随机或人为不均匀分布。其特点是更接近实际部署，但定位误差更容易受几何分布影响。
【综合推断】不规则锚点部署适合放在实验验证体系中，用于测试算法对锚点几何变化的鲁棒性。Wang 2019 的实验中涉及锚点部署变化，并提到 SDP-LSRE 对锚点部署变化较鲁棒。
本项目第一版可以先实现规则/边界部署，再扩展不规则部署作为实验组。

3.5 真实实验部署
真实实验部署是指在实验室、室内场地或实际环境中放置锚节点和目标节点，然后采集真实 RSS 数据。
文献中真实实验不是主流。Wang 2019 无真实实验，只做 MATLAB 蒙特卡洛仿真；Tomic 2015 无真实硬件实验；Ouyang 2010 无真实实验；Shi 2020 和 Ding 2022 有真实实验，但设备、通信协议、采样频率等细节存在不足或待核对。    
【综合推断】本项目第一版不需要真实实验，使用 MATLAB/CVX 仿真即可支撑毕业设计主线。真实实验可作为论文展望或拓展方向保留。

4. 非协作定位场景
人话解释
非协作定位就是：每个未知节点只依靠它和锚节点之间的 RSS 测量来定位，不使用未知节点之间的互相测量。
最简单的场景是：

有 MM 个锚节点；

有 1 个未知节点；

未知节点与所有或部分锚节点之间存在 RSS 测量；

目标是估计这个未知节点的位置。

Tomic 2015 中非协作定位为单目标，即 1 source 和 NN anchors；Wang 2019 中非协作场景也是单源节点独立估计；Ouyang 2010 中非协作是单个 BN 由多个 RN 的 RSS 测量定位。  
数学表达
非协作单目标：
x∈R2\mathbf{x}\in\mathbb{R}^2
ai∈R2,i=1,…,M\mathbf{a}_i\in\mathbb{R}^2,\quad i=1,\dots,M
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
测量边集合：
ESA={i∣source 与 anchor i 有 RSS 测量}\mathcal{E}_{SA}=\{i\mid \text{source 与 anchor } i \text{ 有 RSS 测量}\}
如果非协作全连接：
ESA=A\mathcal{E}_{SA}=\mathcal{A}
如果有限通信范围：
ESA={i∈A∣∥x−ai∥≤R}\mathcal{E}_{SA}=\{i\in\mathcal{A}\mid \|\mathbf{x}-\mathbf{a}_i\|\le R\}
其中 RR 是通信半径。
文献关系
Tomic 2015 明确指出非协作中 source 可与所有 anchors 通信，即非协作阶段常使用全连接假设；协作阶段则受通信半径限制。
Ouyang 2010 的非协作场景是单 BN 与多个 RN 的 RSS 测量；Ding 2022 是单目标 target localization；Shi 2020 是单 unknown source 定位。  
对毕业设计的作用
非协作定位是本项目第一阶段算法入口。它的作用是：

建立最小闭环：锚节点 + 单未知节点 + RSS 测量；

先验证 RSS 模型、距离反演、相对误差准则是否正确；

便于与 LS、LLS、WLS、传统 SDP 等基线比较；

为后续协作定位提供符号和代码模板。

【综合推断】非协作模块应先实现，因为它变量少、图结构简单、便于调试。协作模块应在非协作模块稳定后再扩展。

5. 协作定位场景
人话解释
协作定位是在非协作基础上增加“未知节点之间也能互相测量”的场景。也就是说，未知节点不仅听锚节点，还会听其他未知节点。这样，一个离锚节点较远、锚点测量较少的未知节点，可以通过邻近未知节点间接获得定位信息。
协作定位更接近多节点 WSN 场景。例如环境监测中，很多传感器节点随机撒在区域内，少数锚节点位置已知，大量未知节点需要联合定位。未知节点之间的 RSS 测量可以提高整体定位精度，但也会带来更大的优化问题。
Wang 2019 的协作场景联立估计多个源节点位置，并假设存在中央信息处理器 CIP 收集全部 RSS 测量并执行算法；Tomic 2015 也明确是 centralized localization，且协作定位为多源节点与锚节点共同建模。 
数学表达
设未知节点集合为：
S={1,…,N}\mathcal{S}=\{1,\dots,N\}
所有未知节点位置写成矩阵：
X=[x1,…,xN]∈R2×N\mathbf{X}=[\mathbf{x}_1,\dots,\mathbf{x}_N]\in\mathbb{R}^{2\times N}
协作定位中有两类边：

source-anchor 边；

source-source 边。

source-anchor 距离：
dijSA=∥xj−ai∥d_{ij}^{SA}=\|\mathbf{x}_j-\mathbf{a}_i\|
其中 i∈Ai\in\mathcal{A}，j∈Sj\in\mathcal{S}。
source-source 距离：
dijSS=∥xi−xj∥d_{ij}^{SS}=\|\mathbf{x}_i-\mathbf{x}_j\|
其中 i,j∈S,i≠ji,j\in\mathcal{S}, i\ne j。
边集合可写成：
ESA={(i,j)∣xj 与 ai 有 RSS 测量}\mathcal{E}_{SA}=\{(i,j)\mid \mathbf{x}_j \text{ 与 } \mathbf{a}_i \text{ 有 RSS 测量}\}
ESS={(i,j)∣xi 与 xj 有 RSS 测量,i<j}\mathcal{E}_{SS}=\{(i,j)\mid \mathbf{x}_i \text{ 与 } \mathbf{x}_j \text{ 有 RSS 测量}, i<j\}
其中 i<ji<j 用于避免对称边重复计数。Wang 2019 中 Bj\mathcal{B}_j 只取其他源节点的一侧索引，Ouyang 2010 中也需要注意 BN-BN 边的方向与去重。 
文献关系
Wang 2019 是本项目协作 LSRE-SDP 的主线母本：非协作单源节点，协作多源节点，存在 source-anchor 和 source-source RSS 测量。
Tomic 2015 提供非协作 SOCP 与协作 SDP 框架，适合作为传统凸松弛路线和实验对比来源。
Ouyang 2010 提供基于 RSS 的非协作/协作 SDP 基线，并使用 BN/RN 命名系统。
Biswas 等距离测量 SDP 论文不是 RSS 主线，但提供了协作定位图建模、通信半径建边、RMSD 指标等背景。
对毕业设计的作用
协作定位是本项目第二阶段重点。它的作用是：

将单未知节点定位扩展到多未知节点联合定位；

引入 source-source 边，体现 WSN 协作性；

支撑“通信半径 vs 定位精度”实验；

能展示 LSRE-SDP 在更复杂网络中的价值；

便于解释协作为什么能改善远离锚节点的未知节点定位。

【综合推断】协作定位的收益来自“额外约束信息”，但风险来自“图不连通、变量规模变大、CVX 求解时间上升”。因此协作章节必须同时讨论精度提升和计算复杂度。

6. 通信半径与测量边
6.1 source-anchor 边
source-anchor 边表示未知节点与锚节点之间存在 RSS 测量。
对第 jj 个未知节点，其可连接锚节点集合可写为：
Aj={i∈A∣∥xj−ai∥≤RA}\mathcal{A}_j=\{i\in\mathcal{A}\mid \|\mathbf{x}_j-\mathbf{a}_i\|\le R_A\}
其中 RAR_A 是锚-源通信半径。
如果假设 source 与所有 anchor 都有测量，则：
Aj=A\mathcal{A}_j=\mathcal{A}
在非协作全连接设置中，通常默认未知节点能听到所有锚节点；Tomic 2015 明确非协作是 source 与所有 anchors 连接。
【综合推断】本项目非协作第一版可以默认 source-anchor 全连接，这样更容易验证算法主线；协作实验中再引入有限通信半径。

6.2 source-source 边
source-source 边表示两个未知节点之间存在 RSS 测量。它只出现在协作定位中。
定义：
Bj={i∈S∣i>j, ∥xi−xj∥≤RS}\mathcal{B}_j=\{i\in\mathcal{S}\mid i>j,\ \|\mathbf{x}_i-\mathbf{x}_j\|\le R_S\}
或统一写成无向边集合：
ESS={(i,j)∣i<j, ∥xi−xj∥≤RS}\mathcal{E}_{SS}=\{(i,j)\mid i<j,\ \|\mathbf{x}_i-\mathbf{x}_j\|\le R_S\}
其中 RSR_S 是未知节点之间的通信半径。
Wang 2019 中 source-source 边使用 Bj\mathcal{B}_j 表示，信道对称时只记录单向；Ouyang 2010 也提示 BN-BN 边需要注意方向和去重。 
【综合推断】代码实现中最好统一用边表，而不是完整 N×NN\times N 矩阵。推荐形式：
edge_ss=[i1j1i2j2⋯]\texttt{edge\_ss}=
\begin{bmatrix}
i_1 & j_1\\
i_2 & j_2\\
\cdots
\end{bmatrix}
并强制 i<ji<j，避免重复测量。

6.3 全连接与有限通信范围
全连接假设表示所有可能边都存在。
非协作全连接：
ESA=A\mathcal{E}_{SA}=\mathcal{A}
协作全连接：
ESA=A×S\mathcal{E}_{SA}=\mathcal{A}\times\mathcal{S}
ESS={(i,j)∣i<j, i,j∈S}\mathcal{E}_{SS}=\{(i,j)\mid i<j,\ i,j\in\mathcal{S}\}
有限通信范围表示只有距离不超过通信半径的节点之间才有 RSS 测量：
(i,j)∈E  ⟺  ∥pi−pj∥≤R(i,j)\in\mathcal{E}\iff \|\mathbf{p}_i-\mathbf{p}_j\|\le R
Tomic 2015 的协作定位中考虑通信半径 RR，边集 AA 和 BB 由 RR 限制；Wang 2019 的实验也专门扫描通信范围，初始实验采用全连接，随后释放全连接假设。 
Li 2023 的 mixed SDP-SOCP 文献也强调通信半径约束的邻居集定义，并指出实际中可通过能否收到 RSS 判断邻接关系。
【综合推断】本项目实验可按以下递进设计：

非协作全连接；

协作全连接；

协作有限通信半径；

扫描通信半径 RR，观察 RMSE/NRMSE 与连通性的关系。

6.4 图连通性与锚点可达性
协作定位可以看成一个图问题。节点包括锚节点和未知节点，边表示可用 RSS 测量。
定义总图：
G=(V,E)\mathcal{G}=(\mathcal{V},\mathcal{E})
其中：
V=A∪S\mathcal{V}=\mathcal{A}\cup\mathcal{S}
E=ESA∪ESS\mathcal{E}=\mathcal{E}_{SA}\cup\mathcal{E}_{SS}
一个未知节点能否被可靠定位，不只取决于它有多少邻居，还取决于它是否能通过测量图连接到足够多的锚节点。
【综合推断】本项目实现时至少需要检查：

是否存在孤立未知节点；

每个未知节点是否能直接或间接连接到锚节点；

非协作场景下单个未知节点可见锚点数是否足够；

协作场景下整个未知节点子图是否通过 source-anchor 边接入锚点系统。

Ouyang 2010 卡片指出原论文没有讨论 infeasible 图或断连图情况，本项目实现应加图连通性检查。
Wang 2019 卡片也提示通信半径实验中，LLS 在单个源节点连接锚节点数少于 3 时会失效。

7. 本章知识点之间的递进关系
本章的逻辑递进是：
WSN 场景→节点角色→节点部署→非协作定位→协作定位→通信边与图连通性→RSS 测量模型\text{WSN 场景}
\rightarrow
\text{节点角色}
\rightarrow
\text{节点部署}
\rightarrow
\text{非协作定位}
\rightarrow
\text{协作定位}
\rightarrow
\text{通信边与图连通性}
\rightarrow
\text{RSS 测量模型}
更具体地说：

先确定网络中有哪些节点；

再区分哪些节点位置已知、哪些节点位置未知；

然后确定节点部署在什么区域；

再确定未知节点是只连锚点，还是也连其他未知节点；

接着由通信半径或全连接假设生成测量边；

最后，每条测量边上才会产生 RSS 测量。

【综合推断】这一步非常重要，因为后续所有 RSS 模型公式都不是对“节点”整体写的，而是对“边”写的。也就是说，RSS 测量不是凭空存在的，而是发生在：
(i,j)∈ESA(i,j)\in\mathcal{E}_{SA}
或：
(i,j)∈ESS(i,j)\in\mathcal{E}_{SS}
这样的测量边上。

8. 后续连接到 RSS 测量模型的入口
本章结束后，下一章自然进入 RSS 测量模型。
对每一条 source-anchor 边：
(i,j)∈ESA(i,j)\in\mathcal{E}_{SA}
其真实距离是：
dijSA=∥xj−ai∥d_{ij}^{SA}=\|\mathbf{x}_j-\mathbf{a}_i\|
对每一条 source-source 边：
(i,j)∈ESS(i,j)\in\mathcal{E}_{SS}
其真实距离是：
dijSS=∥xi−xj∥d_{ij}^{SS}=\|\mathbf{x}_i-\mathbf{x}_j\|
下一章要研究的核心问题就是：

给定一条测量边上的真实距离 dd，RSS 测量 PP 是如何由 dd 产生的？为什么 dB 域的加性高斯噪声经过指数变换后会变成距离域/功率域的乘性误差？

这正好连接到本项目主线：
节点与边→RSS 测量→距离反演→乘性误差→相对误差准则→LSRE-SDP\text{节点与边}
\rightarrow
\text{RSS 测量}
\rightarrow
\text{距离反演}
\rightarrow
\text{乘性误差}
\rightarrow
\text{相对误差准则}
\rightarrow
\text{LSRE-SDP}

9. 待核对问题

符号统一问题
不同文献中 M,NM,N 的含义不一致。有的论文用 MM 表示锚节点数、NN 表示源节点数；有的反过来。建议本项目固定为：MM=锚节点数，NN=未知节点数，并在论文中说明。

source / target / sensor 术语问题
sensor 在不同文献中可能表示锚节点，也可能表示未知传感器节点。后续写作中应尽量使用 anchor node 和 unknown/source node，避免单独使用 sensor node 造成歧义。

非协作是否默认全连接
Tomic 2015 中非协作默认 source 与所有 anchors 连接；Wang 2019 部分实验也采用全连接。但实际 RSS 定位中可能存在通信范围限制。本项目第一版可默认非协作全连接，通信半径实验放到协作部分。

协作边是否对称
source-source RSS 在物理上常可近似看成对称通信，但实现时必须避免重复计边。建议统一使用 i<ji<j 的无向边表。

图断连处理
文献卡片提示部分论文没有讨论 infeasible 图或断连图。本项目代码应加入孤立节点和锚点可达性检查。

真实实验是否进入第一版
Shi 2020、Ding 2022 有真实实验，但设备和采样细节不足，难以完整复现。第一版建议只做 MATLAB/CVX 数值仿真，真实实验作为论文展望或拓展方向。 

3D 是否进入第一版
多篇文献说明 3D 可扩展，但主要推导和实验以 2D 为主。第一版建议只做 2D；3D 写入拓展方向。

通信半径 RR 的使用方式
在仿真中，RR 用于生成测量边；在真实系统中，边通常由“是否收到 RSS”决定。后续实现文档中应明确：算法求解时使用的是边集合，而不是直接使用 RR。

CIP / centralized processing 的论文表述差异
Wang 2019 明确提到中央信息处理器 CIP；Tomic 2015 明确为 centralized；Ouyang 2010 虽未强调分布式算法，但建模与 CVX 求解均可视为集中式。【综合推断】本项目第一版应统一写作“集中式 RSS 定位算法”。

---


待核对问题按照你的意见来，开始下一章吧，这一章写的不错，不过感觉颗粒度还是稍微差了那么一点点，毕竟是知识库，知识有用的信息越多越好，不过无需重新写，继续吧Show moreShow less

---


好的，我会按“更像知识库”的颗粒度来写第 02 章：保留公式链条、符号差异、模型变体和后续用途，但仍不提前展开 LSRE-SDP。

---


我已经把第 02 章的核心线索固定下来：统一模型用 Wang 2019 的已知 P0,βP_0,\beta RSS 形式；Ouyang/Tomic/Ding 的 path-loss 形式保留为符号等价关系；unknown P0P_0 只进拓展。

---


02_RSS测量模型与乘性误差

本章目的：讲清楚 RSS 测量如何由节点距离产生，以及为什么 dB 域加性高斯噪声经过指数变换后，会在距离域 / 功率域表现为乘性误差。本章只讲模型与误差结构，不展开 LARE/LSRE 目标函数，不进入 SDP 推导。
待核对问题按上一章建议处理：第一版主线采用“已知 P0P_0、已知 β\beta、已知 d0d_0、2D、log-normal shadowing、无 NLOS、无锚点误差”的统一模型；unknown P0P_0、unknown β\beta、NLOS、真实实验等保留为拓展材料。

1. 从节点距离到 RSS 测量
1.1 人话解释
RSS 定位的核心直觉是：

节点之间越远，接收到的信号强度通常越弱；节点之间越近，接收到的信号强度通常越强。

在 WSN 定位中，我们并不是直接观测未知节点的位置，而是观测某些边上的 RSS 值。每一条测量边都有一个真实几何距离：

source-anchor 边：

dijSA=∥xj−ai∥d_{ij}^{SA}=\|\mathbf{x}_j-\mathbf{a}_i\|

source-source 边：

dijSS=∥xi−xj∥d_{ij}^{SS}=\|\mathbf{x}_i-\mathbf{x}_j\|
RSS 模型的作用，就是把这个几何距离 dd 转换成接收信号强度 PP。Wang 2019 的主线模型直接使用 RSS PiP_i 或 PijP_{ij}，并给出从 RSS 到乘性距离观测的变换；项目当前实现也采用 “真距 → 无噪 RSS → 加高斯噪声 RSS → 距离反演” 的流程。 
1.2 基本链条
从网络几何到算法输入，可以写成：
节点坐标→真实距离 d→RSS 均值→带噪 RSS 测量→RSS 反演距离 d~→定位优化\text{节点坐标}
\rightarrow
\text{真实距离 } d
\rightarrow
\text{RSS 均值}
\rightarrow
\text{带噪 RSS 测量}
\rightarrow
\text{RSS 反演距离 } \tilde d
\rightarrow
\text{定位优化}
也就是：
x,ai→di=∥x−ai∥→Pimean→Pi→d~i\mathbf{x},\mathbf{a}_i
\rightarrow
d_i=\|\mathbf{x}-\mathbf{a}_i\|
\rightarrow
P_i^{\text{mean}}
\rightarrow
P_i
\rightarrow
\tilde d_i
其中：

did_i：真实距离，不是直接观测量；

PiP_i：RSS 测量值，是直接观测量；

d~i\tilde d_i：由 RSS 反演得到的“距离观测量”，不是无噪真距；

x\mathbf{x}：未知节点位置，是最终要估计的变量。

【综合推断】后续算法不应把 d~i\tilde d_i 当成真距，而应把它看成带乘性噪声的距离观测。这一点是本项目从传统 LS 路线转向相对误差路线的关键。

2. dB 域路径损耗模型
2.1 公式
本项目知识库主线采用 RSS 形式的 log-distance path loss model：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
其中：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
协作场景中，对任意一条测量边：
Pij=P0−10βlog⁡10dijd0+nijP_{ij}
=
P_0
-
10\beta\log_{10}\frac{d_{ij}}{d_0}
+
n_{ij}
如果文献默认 d0=1 md_0=1\text{ m}，则常简写为：
Pij=P0−10βlog⁡10dij+nijP_{ij}
=
P_0
-
10\beta\log_{10} d_{ij}
+
n_{ij}
Wang 2019 的非协作 RSS 模型正是该形式，协作模型则把 did_i 推广为 source-anchor 或 source-source 距离 dijd_{ij}。

2.2 变量解释
符号含义本项目第一版处理PiP_i第 ii 条 source-anchor 边上的 RSS 测量，单位通常为 dBm观测量PijP_{ij}协作场景中第 jj 个源节点到第 ii 个接收节点的 RSS 测量观测量P0P_0参考距离 d0d_0 处的接收功率第一版已知β\beta路径损耗指数，path loss exponent / PLE第一版已知d0d_0参考距离，常取 1 m1\text{ m}第一版已知did_i未知节点到锚节点的真实距离由位置变量决定dijd_{ij}协作边上的真实距离，可为 source-anchor 或 source-source由位置变量决定ni,nijn_i,n_{ij}dB 域阴影噪声零均值高斯σdB\sigma_{\text{dB}}dB 域噪声标准差实验扫描参数
项目实现文档中对应的前向模型为：
RSSmean=P0−10βlog⁡10(d/d0)\text{RSS}_{\text{mean}}=P_0-10\beta\log_{10}(d/d_0)
RSS=RSSmean+σdB⋅N(0,1)\text{RSS}=\text{RSS}_{\text{mean}}+\sigma_{\text{dB}}\cdot \mathcal{N}(0,1)
并在代码层设置 dmin⁡d_{\min} 避免 log⁡(0)\log(0)。

2.3 文献关系
Wang 2019：本项目主线模型
Wang 2019 直接使用 RSS 形式：
Pi=P0−10βlog⁡10did0+niP_i = P_0 - 10\beta \log_{10}\frac{d_i}{d_0}+n_i
其中 P0,β,d0P_0,\beta,d_0 均已知；非协作与协作都建立在该模型上。其文献卡片明确指出，该论文是本项目 LSRE-SDP 的核心母本，并给出“乘性模型 → 相对误差准则 → SDP”的完整链条。
Ouyang 2010：path-loss 形式，但可转成 RSS 形式
Ouyang 2010 使用 path-loss 记号：
Li=L0+10γlog⁡10∥θ−ϕi∥d0+miL_i=L_0+10\gamma\log_{10}\frac{\|\theta-\phi_i\|}{d_0}+m_i
其中 Li=PT−PiL_i=P_T-P_i。卡片特别提醒：论文使用 Li=PT−PiL_i=P_T-P_i 的 path-loss 形式，本项目若使用 RSS PiP_i 形式，需要统一符号，避免 P0/L0P_0/L_0 混淆。
Tomic 2015：path-loss 形式 + 小噪声近似
Tomic 2015 也以 path-loss 模型为核心，并通过小噪声近似把模型变成距离域近似关系：
αi∥x−si∥≈d0\alpha_i\|x-s_i\|\approx d_0
其最终摘要卡片明确保留了 log-normal shadowing path loss model 和小噪声距离域近似变换。
Ding 2022：path-loss 形式 + Taylor 后 MLE-SDP
Ding 2022 的核心模型为：
Li=L0+10γlog⁡10∣x−si∣d0+niL_i=L_0+10\gamma\log_{10}\frac{|x-s_i|}{d_0}+n_i
其核心变换为：
d010Li−L010γ=∣x−si∣10ni10γd_0 10^{\frac{L_i-L_0}{10\gamma}}
=
|x-s_i|10^{\frac{n_i}{10\gamma}}
可作为“RSS/path-loss 到乘性距离模型”的补充证据。
Shi 2020：unknown P0P_0 拓展
Shi 2020 研究未知发射功率 / 未知 P0P_0 条件下的 RSS 单源定位，采用指数变换、LSRE、复合变量和 SDR/SDP。其价值在于提供 unknown P0P_0 拓展方向，但不作为本项目第一版主线算法。
Li 2023：unknown transmit powers + mixed SDP-SOCP
Li 2023 研究未知且不同发射功率下的协作定位，属于拓展方向。卡片指出其 β\beta 已知，通信半径 RcR_c 已知，但发射功率未知，与本项目第一版“已知 P0P_0”不同。
Biswas 距离测量 SDP：不是 RSS 模型来源
Biswas 等 SDP 文献不是 RSS/RSSI 定位论文，不包含 P0,β,d0P_0,\beta,d_0、log-normal shadowing 或 RSS 反演；它只适合作为协作距离测量 SDP 背景，而不能作为本章 RSS 模型来源。

2.4 符号差异
不同文献的符号需要统一，否则后续推导会混乱。
主题本项目统一符号Wang 2019Ouyang 2010Tomic 2015Ding 2022Shi 2020 / Li 2023RSS 测量Pi,PijP_i,P_{ij}Pi,PijP_i,P_{ij}通过 Li=PT−PiL_i=P_T-P_i 间接表示主要用 LiL_i主要用 LiL_iPi,PijP_i,P_{ij}参考功率P0P_0P0P_0L0L_0L0L_0L0L_0P0/PjP_0/P_j路径损耗指数β\betaβ\betaγ\gammaγ\gammaγ\gammaβ\beta参考距离d0d_0d0d_0d0d_0d0d_0d0d_0d0d_0噪声nin_inin_imim_iviv_inin_ini,nijn_i,n_{ij}距离观测d~i\tilde d_id~i\tilde d_iβi2\beta_i^2 型平方距离αi\alpha_i 型距离约束αiη\alpha_i\etadˉi,r\bar d_i,r 等复合量
【综合推断】本项目论文正文中建议统一采用 RSS 形式 Pi=P0−10βlog⁡10(di/d0)+niP_i=P_0-10\beta\log_{10}(d_i/d_0)+n_i，然后在传统方法综述中说明：部分文献使用等价的 path-loss 形式 Li=L0+10γlog⁡10(di/d0)+viL_i=L_0+10\gamma\log_{10}(d_i/d_0)+v_i。

3. log-normal shadowing 噪声模型
3.1 人话解释
无线信号传播不是完全稳定的。即使两个节点距离不变，墙体、遮挡、反射、多径、环境变化也会让 RSS 测量上下波动。
在 RSS 定位文献中，这种波动通常在 dB 域建模为加性高斯噪声：
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\text{dB}}^2)
也就是说，RSS 测量值可以写成：
Pi=P0−10βlog⁡10(di/d0)⏟由距离决定的平均 RSS+ni⏟dB 域噪声P_i = \underbrace{P_0-10\beta\log_{10}(d_i/d_0)}_{\text{由距离决定的平均 RSS}}
+
\underbrace{n_i}_{\text{dB 域噪声}}
这里的 “log-normal shadowing” 不是说 nin_i 本身是对数正态，而是说：在 dB 域中噪声是高斯；经过指数变换回到线性域或距离域后，噪声因子变成对数正态。
Wang 2019 的模型明确使用 ni,nijn_i,n_{ij} 作为 dB 域零均值高斯阴影噪声，标准差为 σdB\sigma_{\text{dB}}。

3.2 数学表达
非协作：
ni∼N(0,σdB2),i∈An_i\sim\mathcal{N}(0,\sigma_{\text{dB}}^2),\quad i\in\mathcal{A}
协作：
nij∼N(0,σdB2),(i,j)∈ESA∪ESSn_{ij}\sim\mathcal{N}(0,\sigma_{\text{dB}}^2),\quad (i,j)\in\mathcal{E}_{SA}\cup\mathcal{E}_{SS}
常见简化是假设所有边噪声独立同分布：
nij∼i.i.d.N(0,σdB2)n_{ij}\overset{i.i.d.}{\sim}\mathcal{N}(0,\sigma_{\text{dB}}^2)
如果不同边噪声方差不同，则可以写成：
nij∼N(0,σij,dB2)n_{ij}\sim\mathcal{N}(0,\sigma_{ij,\text{dB}}^2)
但本项目第一版不采用异方差模型。

3.3 σdB\sigma_{\text{dB}} 的意义
σdB\sigma_{\text{dB}} 是 RSS 噪声强度。它越大，RSS 测量越不稳定，定位越困难。
实验中常做：
σdB∈{1,2,3,4,5,6} dB\sigma_{\text{dB}}\in\{1,2,3,4,5,6\}\text{ dB}
或取若干代表值，例如项目正式实验包中使用 σ=[1,3,5] dB\sigma=[1,3,5]\text{ dB} 做噪声扫描。
【综合推断】σdB\sigma_{\text{dB}} 是本项目最重要的实验自变量之一，因为它直接检验“相对误差准则在高噪声下是否比传统绝对误差方法更稳定”。

3.4 文献共同结论
综合 8 篇卡片，RSS 主线文献大体共享以下设定：

RSS/path-loss 模型在 dB 域使用对数距离模型；

dB 域噪声通常设为零均值高斯；

σdB\sigma_{\text{dB}} 是控制噪声强度的核心参数；

低噪声下，Taylor 近似、线性化、传统 LS 往往还能工作；

高噪声下，一阶近似和绝对误差准则更容易产生明显误差；

乘性误差结构为相对误差准则提供动机。

项目开题相关文本也明确指出，大多数 RSS 定位技术基于 LS，常通过功率域转换和一阶 Taylor 近似去掉对数项，但测量噪声较大时可能导致显著误差；RSS 测量模型在功率域中具有乘性结构，适合相对误差估计准则。

4. RSS 距离反演
4.1 公式
从主线 RSS 模型出发：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
如果暂时忽略噪声，把 PiP_i 当作无噪测量，则可反解距离：
Pi−P0=−10βlog⁡10did0P_i-P_0=-10\beta\log_{10}\frac{d_i}{d_0}
P0−Pi=10βlog⁡10did0P_0-P_i=10\beta\log_{10}\frac{d_i}{d_0}
P0−Pi10β=log⁡10did0\frac{P_0-P_i}{10\beta}=\log_{10}\frac{d_i}{d_0}
10P0−Pi10β=did010^{\frac{P_0-P_i}{10\beta}}=\frac{d_i}{d_0}
因此距离反演为：
d~i=d010P0−Pi10β\tilde d_i
=
d_0
10^{\frac{P_0-P_i}{10\beta}}
项目实现文档中也采用同一反向模型：
d=d0⋅10P0−RSS10βd=d_0\cdot 10^{\frac{P_0-\text{RSS}}{10\beta}}
并用于 distance_from_rss(cfg,rss)。

4.2 path-loss 形式下的反演
如果文献使用 path-loss 形式：
Li=L0+10γlog⁡10did0+viL_i=L_0+10\gamma\log_{10}\frac{d_i}{d_0}+v_i
忽略噪声时：
d~i=d010Li−L010γ\tilde d_i
=
d_0
10^{\frac{L_i-L_0}{10\gamma}}
因此 RSS 形式和 path-loss 形式本质等价：
d~i=d010P0−Pi10β\tilde d_i
=
d_0
10^{\frac{P_0-P_i}{10\beta}}
d~i=d010Li−L010γ\tilde d_i
=
d_0
10^{\frac{L_i-L_0}{10\gamma}}
只要满足符号对应：
Li=PT−PiL_i=P_T-P_i
γ=β\gamma=\beta
【综合推断】本项目代码中应避免同时混用 PiP_i 和 LiL_i。如果实现 Ouyang 基线需要 path-loss 量，应单独封装转换函数或明确使用 beta2_ouyang，不要把 P0P_0 和 L0L_0 混成一个变量。

4.3 人话解释
距离反演的含义是：

把 RSS 的强弱换算成一个“看起来像距离”的量。

如果 RSS 很强，PiP_i 较大，则 P0−PiP_0-P_i 较小，d~i\tilde d_i 较小。
如果 RSS 很弱，PiP_i 较小，则 P0−PiP_0-P_i 较大，d~i\tilde d_i 较大。
但 d~i\tilde d_i 不是真实距离 did_i。它包含噪声，而且噪声不是简单的加性形式，而是乘性形式。

4.4 注意事项
注意 1：反演距离一定为正
因为：
10x>010^x>0
所以：
d~i>0\tilde d_i>0
这对后续相对误差很重要，因为相对误差分母不能为 0。
注意 2：d0d_0 不能随便丢
很多文献设 d0=1 md_0=1\text{ m}，所以公式里看起来没有 d0d_0。但本项目知识库应保留 d0d_0，因为它是模型定义的一部分：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
只有当 d0=1d_0=1 时才可简化为：
d~i=10P0−Pi10β\tilde d_i=10^{\frac{P_0-P_i}{10\beta}}
注意 3：P0P_0 必须已知才能直接反演
如果 P0P_0 未知，则：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
无法直接计算。Shi 2020 正是围绕 unknown P0P_0 重新定义复合变量与 LSRE-SDP；该方向进入拓展章节，不进入第一版主线。
注意 4：β\beta 必须已知才能直接反演
如果 β\beta 未知，则指数分母不确定，距离反演会系统偏差。本项目第一版设 β\beta 已知；unknown β\beta/PLE 作为拓展方向。
注意 5：实现中要避免 log⁡(0)\log(0)
前向生成 RSS 时，如果 d=0d=0，则 log⁡10(d/d0)\log_{10}(d/d_0) 不存在。因此实现中需要设置：
dsafe=max⁡(d,dmin⁡)d_{\text{safe}}=\max(d,d_{\min})
项目架构文档中也明确 path_loss_model 会把 dd 钳制到 d_min 避免 log⁡(0)\log(0)。

5. 从加性噪声到乘性噪声
5.1 推导
从 RSS 模型开始：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
移项：
P0−Pi=10βlog⁡10did0−niP_0-P_i
=
10\beta\log_{10}\frac{d_i}{d_0}
-
n_i
两边除以 10β10\beta：
P0−Pi10β=log⁡10did0−ni10β\frac{P_0-P_i}{10\beta}
=
\log_{10}\frac{d_i}{d_0}
-
\frac{n_i}{10\beta}
两边取 10 的幂：
10P0−Pi10β=10log⁡10(di/d0)⋅10−ni10β10^{\frac{P_0-P_i}{10\beta}}
=
10^{\log_{10}(d_i/d_0)}
\cdot
10^{-\frac{n_i}{10\beta}}
即：
10P0−Pi10β=did0⋅10−ni10β10^{\frac{P_0-P_i}{10\beta}}
=
\frac{d_i}{d_0}
\cdot
10^{-\frac{n_i}{10\beta}}
两边乘以 d0d_0：
d010P0−Pi10β=di⋅10−ni10βd_0 10^{\frac{P_0-P_i}{10\beta}}
=
d_i
\cdot
10^{-\frac{n_i}{10\beta}}
定义：
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
εi=10−ni10β\varepsilon_i
=
10^{-\frac{n_i}{10\beta}}
则：
d~i=diεi\boxed{
\tilde d_i=d_i\varepsilon_i
}
Wang 2019 卡片中同样定义 d~i=10(P0−Pi)/(10β)\tilde d_i=10^{(P_0-P_i)/(10\beta)}、εi=10−ni/(10β)\varepsilon_i=10^{-n_i/(10\beta)}，得到乘法模型 d~i=diεi\tilde d_i=d_i\varepsilon_i。

5.2 乘性噪声定义
εi=10−ni10β\varepsilon_i=10^{-\frac{n_i}{10\beta}}
因为：
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\text{dB}}^2)
所以：
ln⁡εi=−ln⁡1010βni\ln\varepsilon_i
=
-\frac{\ln 10}{10\beta}n_i
于是：
ln⁡εi∼N(0,(ln⁡1010β)2σdB2)\ln\varepsilon_i
\sim
\mathcal{N}
\left(
0,
\left(\frac{\ln 10}{10\beta}\right)^2\sigma_{\text{dB}}^2
\right)
因此：
εi∼LogNormal(0,(ln⁡1010β)2σdB2)\varepsilon_i
\sim
\text{LogNormal}
\left(
0,
\left(\frac{\ln 10}{10\beta}\right)^2\sigma_{\text{dB}}^2
\right)
也就是说，dB 域中的加性高斯噪声，在距离反演后变成了距离域中的对数正态乘性噪声。

5.3 一个关键细节：E[εi]≠1\mathbb{E}[\varepsilon_i]\neq 1
虽然 nin_i 的均值为 0，但：
εi=10−ni/(10β)\varepsilon_i=10^{-n_i/(10\beta)}
是指数变换后的随机变量。对于对数正态变量，一般有：
E[εi]=exp⁡(12(ln⁡1010β)2σdB2)>1\mathbb{E}[\varepsilon_i]
=
\exp\left(
\frac{1}{2}
\left(\frac{\ln 10}{10\beta}\right)^2
\sigma_{\text{dB}}^2
\right)
>1
【综合推断】这意味着 RSS 反演距离 d~i\tilde d_i 可能存在统计偏差，不能简单理解为“真距离加一个零均值噪声”。这也是直接把 d~i−di\tilde d_i-d_i 当成普通加性误差来做 LS 时会出现问题的原因之一。

5.4 path-loss 形式下的乘性结构
如果从 path-loss 模型：
Li=L0+10γlog⁡10did0+viL_i=L_0+10\gamma\log_{10}\frac{d_i}{d_0}+v_i
出发，则：
d010Li−L010γ=di10vi10γd_0 10^{\frac{L_i-L_0}{10\gamma}}
=
d_i
10^{\frac{v_i}{10\gamma}}
定义：
d~i=d010Li−L010γ\tilde d_i=d_0 10^{\frac{L_i-L_0}{10\gamma}}
εi=10vi10γ\varepsilon_i=10^{\frac{v_i}{10\gamma}}
则仍然得到：
d~i=diεi\tilde d_i=d_i\varepsilon_i
Ding 2022 卡片中的核心变换就是该结构：
d010Li−L010γ=∣x−si∣10ni10γd_0 10^{\frac{L_i-L_0}{10\gamma}}
=
|x-s_i|10^{\frac{n_i}{10\gamma}}

5.5 平方距离形式的乘性结构
部分文献为了 SDP/SOCP 松弛，会使用平方距离。若：
d~i=diεi\tilde d_i=d_i\varepsilon_i
则：
d~i2=di2εi2\tilde d_i^2=d_i^2\varepsilon_i^2
Ouyang 2010 的 βi2\beta_i^2 变换就是平方距离型观测：
βi2=d0210Li−L05γ\beta_i^2=d_0^2 10^{\frac{L_i-L_0}{5\gamma}}
这里分母是 5γ5\gamma 而不是 10γ10\gamma，是因为它对应 di2d_i^2，而不是 did_i。卡片中也提醒 Eq. (7)、Eq. (13) 的指数应统一核对为该形式。
【综合推断】本项目 LSRE 主线使用一阶距离 d~i\tilde d_i 的形式更直观；Ouyang/Tomic 等传统 SDP/SOCP 基线常使用平方距离或辅助变量形式，后续传统方法章节再展开。

5.6 对算法设计的影响
乘性模型：
d~i=diεi\tilde d_i=d_i\varepsilon_i
说明误差尺度会随真实距离变化。
如果写成加性误差：
d~i−di=di(εi−1)\tilde d_i-d_i=d_i(\varepsilon_i-1)
则误差项为：
ei=di(εi−1)e_i=d_i(\varepsilon_i-1)
它的尺度与 did_i 成正比。
【综合推断】这意味着远距离边天然更可能产生大的绝对误差，近距离边天然绝对误差较小。如果算法只最小化绝对误差平方和，远距离边可能支配目标函数，而这不一定符合乘性噪声的统计结构。

6. 为什么乘性模型不适合简单绝对误差
6.1 绝对误差的形式
传统 LS 路线通常关心：
d~i−di\tilde d_i-d_i
或平方误差：
(d~i−di)2(\tilde d_i-d_i)^2
目标函数类似：
min⁡x∑i(d~i−di(x))2\min_{\mathbf{x}}\sum_i(\tilde d_i-d_i(\mathbf{x}))^2
这在加性噪声模型：
d~i=di+ηi\tilde d_i=d_i+\eta_i
且：
ηi∼N(0,σ2)\eta_i\sim\mathcal{N}(0,\sigma^2)
时比较自然。
但 RSS 反演后的模型不是：
d~i=di+ηi\tilde d_i=d_i+\eta_i
而是：
d~i=diεi\tilde d_i=d_i\varepsilon_i

6.2 绝对误差会随距离放大
由乘性模型：
d~i−di=di(εi−1)\tilde d_i-d_i=d_i(\varepsilon_i-1)
如果两个边的相对噪声因子一样：
ε1=ε2\varepsilon_1=\varepsilon_2
但距离不同：
d1≪d2d_1 \ll d_2
则绝对误差满足：
∣d~1−d1∣=d1∣ε1−1∣|\tilde d_1-d_1|
=
d_1|\varepsilon_1-1|
∣d~2−d2∣=d2∣ε2−1∣|\tilde d_2-d_2|
=
d_2|\varepsilon_2-1|
因此：
∣d~2−d2∣≫∣d~1−d1∣|\tilde d_2-d_2|
\gg
|\tilde d_1-d_1|
即使它们的相对误差完全相同。
【综合推断】这会导致简单 LS 更偏向拟合远距离边，而不是公平衡量所有边的比例误差。

6.3 Taylor 近似的局限
很多传统方法为了去掉对数项，会先指数变换，再做一阶 Taylor 近似，把乘性噪声近似为加性噪声。
例如 Ding 2022 卡片中，Taylor 后得到：
αiη=∣x−si∣+ξi\alpha_i\eta
=
|x-s_i|+\xi_i
并进一步构造 MLE-SDP。
Li 2023 和其他 unknown-power 文献也使用 Taylor 展开，把 log-normal RSS 模型转成近似线性模型或平方距离模型。
这类方法的核心假设是噪声足够小，使得：
10x≈1+(ln⁡10)x10^x\approx 1+(\ln 10)x
但当 σdB\sigma_{\text{dB}} 增大时，该近似误差会变大。
项目开题文本也明确指出：多数 RSS 定位技术会把 RSS 模型转换到功率域并做一阶 Taylor 近似，但测量噪声较大时，这种近似可能导致显著误差；RSS 模型在功率域中具有乘性结构，更适合相对误差估计准则。

6.4 相对误差更贴合乘性结构
如果用相对误差：
d~i−didi\frac{\tilde d_i-d_i}{d_i}
代入乘性模型：
d~i−didi=diεi−didi=εi−1\frac{\tilde d_i-d_i}{d_i}
=
\frac{d_i\varepsilon_i-d_i}{d_i}
=
\varepsilon_i-1
这时距离尺度 did_i 被消掉了。
如果用另一种相对误差：
d~i−did~i\frac{\tilde d_i-d_i}{\tilde d_i}
则：
d~i−did~i=diεi−didiεi=1−1εi\frac{\tilde d_i-d_i}{\tilde d_i}
=
\frac{d_i\varepsilon_i-d_i}{d_i\varepsilon_i}
=
1-\frac{1}{\varepsilon_i}
也只与乘性噪声因子有关。
【综合推断】这正是后续 LARE/LSRE 同时考虑 relative-to-true 和 relative-to-measured 的理论入口。但具体 LARE/LSRE 形式属于第 04 章，本章只保留动机。

7. 本项目知识库统一模型
7.1 统一场景
本项目第一版统一使用二维静态 WSN：
ai∈R2\mathbf{a}_i\in\mathbb{R}^2
xj∈R2\mathbf{x}_j\in\mathbb{R}^2
测量边包括：
ESA\mathcal{E}_{SA}
ESS\mathcal{E}_{SS}
对任意一条有效 RSS 测量边 ee，定义真实距离：
de={∥xj−ai∥,e=(i,j)∈ESA∥xi−xj∥,e=(i,j)∈ESSd_e=
\begin{cases}
\|\mathbf{x}_j-\mathbf{a}_i\|, & e=(i,j)\in\mathcal{E}_{SA}\\
\|\mathbf{x}_i-\mathbf{x}_j\|, & e=(i,j)\in\mathcal{E}_{SS}
\end{cases}

7.2 统一 RSS 生成模型
Pe=P0−10βlog⁡10ded0+neP_e=P_0-10\beta\log_{10}\frac{d_e}{d_0}+n_e
其中：
ne∼N(0,σdB2)n_e\sim\mathcal{N}(0,\sigma_{\text{dB}}^2)
本项目第一版默认：
P0,β,d0,σdBP_0,\beta,d_0,\sigma_{\text{dB}}
都是仿真中已设定的模型参数，其中 P0,β,d0P_0,\beta,d_0 是定位算法已知参数，σdB\sigma_{\text{dB}} 是实验噪声强度参数。
项目代码架构中，AT 和 TT 边使用相同的 {P0,β,d0}\{P_0,\beta,d_0\} 模型参数；未知发射功率分支有意不实现。

7.3 统一 RSS 反演模型
对任意一条 RSS 测量边：
d~e=d010P0−Pe10β\tilde d_e
=
d_0 10^{\frac{P_0-P_e}{10\beta}}
将 RSS 观测变成距离观测。

7.4 统一乘性误差模型
代入 RSS 模型：
d~e=deεe\tilde d_e=d_e\varepsilon_e
其中：
εe=10−ne10β\varepsilon_e=10^{-\frac{n_e}{10\beta}}
且：
εe∼LogNormal(0,(ln⁡1010β)2σdB2)\varepsilon_e\sim\text{LogNormal}
\left(
0,
\left(\frac{\ln 10}{10\beta}\right)^2\sigma_{\text{dB}}^2
\right)
这就是本项目后续相对误差准则的统一模型入口。

7.5 统一变量表
类型符号含义是否进入第一版节点ai\mathbf{a}_i锚节点坐标是节点xj\mathbf{x}_j未知节点坐标是边ee一条 RSS 测量边是距离ded_e边 ee 的真实距离是RSSPeP_e边 ee 的 RSS 测量是参数P0P_0参考距离 RSS已知参数β\beta路径损耗指数已知参数d0d_0参考距离已知参数σdB\sigma_{\text{dB}}dB 噪声标准差实验变量反演量d~e\tilde d_eRSS 反演距离是噪声nen_edB 域加性高斯噪声是噪声εe\varepsilon_e距离域乘性噪声是拓展unknown P0P_0参考功率未知暂不进入第一版拓展unknown β\betaPLE 未知暂不进入第一版拓展NLOS bias非视距偏置暂不进入第一版拓展anchor uncertainty锚点位置误差暂不进入第一版

7.6 统一代码映射
知识库概念代码/实现概念说明ded_edist_true_at, dist_true_tt仿真真实距离PemeanP_e^{mean}rss_mean_at, rss_mean_tt无噪 RSSPeP_erss_at, rss_tt加噪 RSSd~e\tilde d_ed_tildeRSS 反演距离P0P_0cfg.model.P0已知参数β\betacfg.model.beta已知参数d0d_0cfg.model.d0已知参数σdB\sigma_{\text{dB}}cfg.model.sigma_db噪声参数dmin⁡d_{\min}cfg.model.d_min防止 log(0)
项目架构文档已经把 path_loss_model、rss_from_distance 和 distance_from_rss 对应到前向路径损耗、加噪 RSS、RSS 反演距离三个函数。

8. 与后续相对误差准则的关系
8.1 本章给出的核心结论
本章最终得到：
d~i=diεi\tilde d_i=d_i\varepsilon_i
而不是：
d~i=di+ηi\tilde d_i=d_i+\eta_i
这意味着 RSS 反演距离的误差不是普通加性误差，而是乘性误差。

8.2 为什么这会引出 LARE / LSRE
在乘性模型下，自然出现两类相对误差：
相对真实距离
d~i−didi=εi−1\frac{\tilde d_i-d_i}{d_i}
=
\varepsilon_i-1
相对测量距离
d~i−did~i=1−1εi\frac{\tilde d_i-d_i}{\tilde d_i}
=
1-\frac{1}{\varepsilon_i}
两者都只与乘性噪声因子 εi\varepsilon_i 有关，而不直接受距离尺度 did_i 放大。
Wang 2019 卡片明确指出，相对误差定义源自乘性观测模型；若观测量与真实量呈乘性关系，则相对测量值和相对真实值的误差都自然出现。

8.3 为什么不是直接进入 LSRE
本章只负责说明模型：
Pi→d~i→d~i=diεiP_i
\rightarrow
\tilde d_i
\rightarrow
\tilde d_i=d_i\varepsilon_i
第 04 章才讨论：
absolute error→relative error→LARE→LSRE\text{absolute error}
\rightarrow
\text{relative error}
\rightarrow
\text{LARE}
\rightarrow
\text{LSRE}
第 06、07 章才会讨论：
LSRE→非协作 LSRE-SDP→协作 LSRE-SDP\text{LSRE}
\rightarrow
\text{非协作 LSRE-SDP}
\rightarrow
\text{协作 LSRE-SDP}
【综合推断】这样分层可以避免论文写作中常见的问题：还没讲清 RSS 为什么是乘性误差，就直接跳到 LSRE-SDP，导致读者不知道相对误差准则的必要性。

9. 待核对问题
9.1 P0P_0 与 L0L_0 的符号统一
Ouyang、Tomic、Ding 等文献常使用 path-loss 形式：
Li=L0+10γlog⁡10(di/d0)+viL_i=L_0+10\gamma\log_{10}(d_i/d_0)+v_i
Wang 2019 和本项目主线使用 RSS 形式：
Pi=P0−10βlog⁡10(di/d0)+niP_i=P_0-10\beta\log_{10}(d_i/d_0)+n_i
两者符号方向相反。后续论文写作中必须明确：
Li=PT−PiL_i=P_T-P_i
不要把 P0P_0 和 L0L_0 直接混用。
处理意见： 按本项目主线统一使用 P0,β,PiP_0,\beta,P_i；介绍 Ouyang/Tomic/Ding 时注明其使用 path-loss 形式。

9.2 d0d_0 是否省略
多篇文献设 d0=1 md_0=1\text{ m}，因此公式中常省略 d0d_0。但知识库和代码中应保留 d0d_0。
处理意见： 主公式保留 d0d_0，代码中默认 cfg.model.d0 = 1.0。

9.3 β\beta / γ\gamma 的统一
不同文献使用 β\beta 或 γ\gamma 表示路径损耗指数。
处理意见： 本项目统一使用 β\beta。综述其他文献时写“文献中记为 γ\gamma，本文统一记为 β\beta”。

9.4 σdB\sigma_{\text{dB}} 是否同方差
多数仿真默认：
ni∼i.i.d.N(0,σdB2)n_i\overset{i.i.d.}{\sim}\mathcal{N}(0,\sigma_{\text{dB}}^2)
但真实环境中不同边可能噪声方差不同。
处理意见： 第一版采用同方差 i.i.d.；异方差 WLS 或边权重作为传统方法/拓展材料。

9.5 RSS 反演距离是否无偏
由于：
εi\varepsilon_i
是对数正态变量，一般：
E[εi]>1\mathbb{E}[\varepsilon_i]>1
因此：
E[d~i]≠di\mathbb{E}[\tilde d_i]\neq d_i
处理意见： 论文中不要声称 RSS 反演距离是无偏距离估计；只称其为“由 RSS 反演得到的带乘性噪声的距离观测”。

9.6 unknown P0P_0 是否进入第一版
Shi 2020、Li 2023 等文献对 unknown transmit power 有重要参考价值，但本项目第一版主线是 known P0P_0。项目架构决策也明确“不实现未知发射功率分支”。
处理意见： unknown P0P_0 放入第 08 章拓展方向，不混入第 02 章统一模型。

9.7 unknown β\beta 是否进入第一版
部分文献讨论 PLE 估计或 PLE 不准确，但第一版主线暂定 β\beta 已知。
处理意见： unknown β\beta 写入拓展方向；第一版仿真中固定 β\beta，可做“β\beta 失配敏感性”作为可选实验。

9.8 NLOS / 多径是否进入模型
Wang 2019 第一版主线不考虑 NLOS，只考虑 log-normal shadowing；Ding 2022 提到 NLOS 是未来方向，真实实验细节也不足。 
处理意见： 第一版不加入 NLOS 偏置项；论文展望中写 NLOS/robust RSS localization。

9.9 Ouyang 的 βi2\beta_i^2 与本项目 β\beta 命名冲突
Ouyang 中 βi2\beta_i^2 是平方距离型观测，不是路径损耗指数；本项目中 β\beta 是路径损耗指数。
处理意见： 代码中不要把 Ouyang 的 βi2\beta_i^2 命名为 beta。建议用 beta2_ouyang 或 d2_tilde_ouyang。项目架构文档中已有 beta2_ouyang 兼容字段。

9.10 Biswas 距离测量 SDP 是否可作为 RSS 模型依据
Biswas 等文献不是 RSS 模型来源，不包含 P0,β,d0P_0,\beta,d_0 或 log-normal shadowing。
处理意见： Biswas 只作为 SDP/协作定位/通信边背景，不在 RSS 测量模型章节作为主模型引用。

---


很好，继续第三章Show moreShow less

---


我会按第 03 章的目标来写：不是简单列旧方法，而是把 ML→LS/LLS/WLS→SDP/SOCP→相对误差路线的“为什么一步步走到这里”讲清楚。

---


03_传统RSS定位方法与凸松弛路线

本章目的：建立“旧方法为什么出现，为什么还不够”。
本章不是为了否定 ML、LS、LLS、WLS、SDP、SOCP，而是把它们放回理论递进链条中：
RSS 非线性模型→ML→LS/LLS/WLS→SDP/SOCP 凸松弛→传统路线的不足→相对误差路线\text{RSS 非线性模型}
\rightarrow
\text{ML}
\rightarrow
\text{LS/LLS/WLS}
\rightarrow
\text{SDP/SOCP 凸松弛}
\rightarrow
\text{传统路线的不足}
\rightarrow
\text{相对误差路线}
这符合知识库总原则：旧方法不能删，它们要作为理论递进、论文综述材料和实验基线保留；本项目主线则继续走“RSS 模型 → 距离反演 → 乘性误差 → 相对误差准则 → LSRE-SDP”的路线。

1. 为什么先有 ML 方法
1.1 ML 的自然性
人话解释
ML，即 maximum likelihood，最大似然估计，是 RSS 定位最自然、最直接的起点。
原因很简单：上一章已经确定 RSS 模型为：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
其中：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
如果 dB 域噪声满足：
ni∼N(0,σi2)n_i\sim\mathcal{N}(0,\sigma_i^2)
那么观测到 PiP_i 的概率密度就可以写出来。最大似然的思想就是：找到一个位置 x\mathbf{x}，使得“在这个位置下观测到当前这些 RSS 值”的概率最大。
换句话说：

ML 是直接从噪声统计模型出发的定位方法。
它不是为了计算方便而来的，而是从概率建模自然推出来的。

这也是为什么很多 RSS 定位文献都会先写 ML，再说明 ML 难以直接求解，随后引出 LS、WLS、SDP、SOCP 或其他近似方法。Tomic 2015 明确把问题起点放在 RSS 测量下 ML 非凸难以全局求解，然后把 ML 近似为平滑 LS，再进行 SOCP/SDP 凸松弛。

数学表达
非协作单目标场景中，设锚节点为：
ai,i=1,…,M\mathbf{a}_i,\quad i=1,\dots,M
未知节点为：
x\mathbf{x}
RSS 模型为：
Pi=P0−10βlog⁡10∥x−ai∥d0+niP_i=P_0-10\beta\log_{10}\frac{\|\mathbf{x}-\mathbf{a}_i\|}{d_0}+n_i
若：
ni∼N(0,σi2)n_i\sim\mathcal{N}(0,\sigma_i^2)
则负对数似然等价于加权平方残差：
x^ML=arg⁡min⁡x∑i=1M[Pi−P0+10βlog⁡10∥x−ai∥d0]2σi2\hat{\mathbf{x}}_{\text{ML}}
=
\arg\min_{\mathbf{x}}
\sum_{i=1}^{M}
\frac{
\left[
P_i-P_0+10\beta\log_{10}\frac{\|\mathbf{x}-\mathbf{a}_i\|}{d_0}
\right]^2
}{\sigma_i^2}
如果所有噪声同方差：
σi2=σ2\sigma_i^2=\sigma^2
则权重相同，常数因子可以忽略：
x^ML=arg⁡min⁡x∑i=1M[Pi−P0+10βlog⁡10∥x−ai∥d0]2\hat{\mathbf{x}}_{\text{ML}}
=
\arg\min_{\mathbf{x}}
\sum_{i=1}^{M}
\left[
P_i-P_0+10\beta\log_{10}\frac{\|\mathbf{x}-\mathbf{a}_i\|}{d_0}
\right]^2
path-loss 形式中则常写成：
Li=L0+10γlog⁡10∥x−si∥d0+viL_i=L_0+10\gamma\log_{10}\frac{\|\mathbf{x}-\mathbf{s}_i\|}{d_0}+v_i
对应 ML：
x^ML=arg⁡min⁡x∑i[Li−L0−10γlog⁡10∥x−si∥d0]2σi2\hat{\mathbf{x}}_{\text{ML}}
=
\arg\min_{\mathbf{x}}
\sum_i
\frac{
\left[
L_i-L_0-10\gamma\log_{10}\frac{\|\mathbf{x}-\mathbf{s}_i\|}{d_0}
\right]^2
}{\sigma_i^2}
Ding 2022 卡片中也把已知 L0L_0 情况下的原始 ML 写成上述 path-loss 域加权平方残差形式。

文献关系
ML 在各文献中的角色大致如下：
文献路线ML 的作用Ouyang 2010从 RSS/path-loss 的 ML 非凸问题出发，指出无闭式解、依赖初始化，然后转向 SDP 松弛。Tomic 2015将 ML 问题近似为 LS 问题，再用 SOCP/SDP 凸松弛。Ding 2022从 ML 出发，经过 Taylor 近似与辅助变量，构造 MLE-SDP / MLE-SOCP 基线。Li 2023在 unknown transmit power 场景中，从 ML / 近似 ML 出发，走 mixed SDP-SOCP 路线。Wang 2019主线是 LSRE，但仍以 ML 作为统计意义上的参照，说明 LSRE 可作为乘性模型下更合适的近似。

对毕业设计的作用
ML 的作用不是一定要作为第一版可运行主算法，而是作为理论起点：

证明 RSS 定位原始问题来自概率建模；

解释为什么直接求解困难；

为后续 LS、WLS、SDP、SOCP、LSRE 提供“近似谁、替代谁”的参照；

在论文中作为“最自然但难求”的基准方法；

可作为实验中的理论对照或非凸精修方法，但不建议作为第一版主 solver。

【综合推断】毕业论文中可以这样写：ML 是统计意义最自然的估计器，但由于 RSS 模型含有 log⁡∥x−ai∥\log\|\mathbf{x}-\mathbf{a}_i\|，目标函数非凸且无闭式解，所以实际算法通常转向近似 LS、线性化 LS、加权 LS 或凸松弛方法。

1.2 ML 的非凸性
人话解释
ML 的问题不在于思想复杂，而在于目标函数太难。
RSS 模型里有：
log⁡10∥x−ai∥\log_{10}\|\mathbf{x}-\mathbf{a}_i\|
这不是关于 x\mathbf{x} 的线性函数，也不是简单凸函数。多个锚节点的残差平方加在一起后，目标函数可能出现多个局部极小点。优化器从不同初值出发，可能收敛到不同位置。
这就是为什么 ML 虽然理论自然，但工程上很难直接用作稳定主算法。

非凸来源 1：对数距离项
核心项是：
log⁡10∥x−ai∥\log_{10}\|\mathbf{x}-\mathbf{a}_i\|
距离范数本身：
∥x−ai∥\|\mathbf{x}-\mathbf{a}_i\|
已经是非线性的，再套上 log⁡10\log_{10}，并放入平方残差后，整体目标不再是凸函数。

非凸来源 2：距离平方与位置变量耦合
很多传统变换会引入：
di2=∥x−ai∥2d_i^2=\|\mathbf{x}-\mathbf{a}_i\|^2
展开为：
di2=xTx−2aiTx+aiTaid_i^2
=
\mathbf{x}^T\mathbf{x}
-2\mathbf{a}_i^T\mathbf{x}
+\mathbf{a}_i^T\mathbf{a}_i
其中 xTx\mathbf{x}^T\mathbf{x} 是二次项。单独看它是凸的，但当它被放进等式约束、分式、倒数、乘积或非线性残差中时，整体问题仍可能非凸。
Li 2023 卡片中明确把非凸性来源拆成对数距离函数、平方距离等式约束、多目标节点耦合、发射功率与位置耦合等多个方面。

非凸来源 3：协作场景的多节点耦合
协作定位中还会出现 source-source 距离：
dij=∥xi−xj∥d_{ij}=\|\mathbf{x}_i-\mathbf{x}_j\|
这使两个未知节点的位置同时出现在一个测量残差中。
例如：
∥xi−xj∥2=xiTxi+xjTxj−2xiTxj\|\mathbf{x}_i-\mathbf{x}_j\|^2
=
\mathbf{x}_i^T\mathbf{x}_i
+\mathbf{x}_j^T\mathbf{x}_j
-2\mathbf{x}_i^T\mathbf{x}_j
这里出现了不同未知节点之间的交叉项：
xiTxj\mathbf{x}_i^T\mathbf{x}_j
【综合推断】这会让协作定位比非协作定位更难，但也正是协作定位需要 SDP/SDR 的原因之一。

1.3 初始化与局部最优问题
人话解释
如果直接用非线性优化方法求 ML，通常需要初始点。初始点好，可能收敛到较好的局部最优；初始点差，可能收敛到错误位置。
这对毕业设计实现不友好，因为：

初始点选择本身又是一个定位问题；

不同初始点可能导致结果不稳定；

Monte Carlo 实验中大量重复求解时，非凸迭代方法可能出现失败、震荡或收敛到局部解；

很难证明每次得到的是全局最优。

Ouyang 2010 卡片明确指出 SDP 本身不需要初始化，但 ML refinement 需要 SDP/LLS/MDS/SDP 等初始点。

数学表达
非线性 ML 迭代通常可写成：
x(k+1)=x(k)−αk∇f(x(k))\mathbf{x}^{(k+1)}
=
\mathbf{x}^{(k)}
-
\alpha_k
\nabla f(\mathbf{x}^{(k)})
或使用 Gauss-Newton / Levenberg-Marquardt 等方法：
x(k+1)=x(k)+Δx(k)\mathbf{x}^{(k+1)}
=
\mathbf{x}^{(k)}
+
\Delta \mathbf{x}^{(k)}
其中初始值：
x(0)\mathbf{x}^{(0)}
会显著影响最终解。
【综合推断】在本项目第一版中，ML 更适合作为“理论基线”和“可选精修”，不适合作为主流程核心算法。主流程应优先使用不依赖初值的凸松弛或闭式 LS 基线。

2. LS / LLS 方法
2.1 基本思想
人话解释
LS，即 least squares，最小二乘，是把定位问题转成“让预测距离和观测距离尽量接近”的问题。
RSS 定位中，LS 通常不是直接作用在原始 dB 域 RSS 上，而是先把 RSS 反演成距离：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
然后构造：
d~i≈∥x−ai∥\tilde d_i\approx \|\mathbf{x}-\mathbf{a}_i\|
再最小化：
∑i(∥x−ai∥−d~i)2\sum_i
\left(
\|\mathbf{x}-\mathbf{a}_i\|-\tilde d_i
\right)^2
LLS，即 linear least squares，线性最小二乘，则进一步通过平方距离展开和锚点差分，把非线性距离方程变成线性方程组。
项目实现文档中，非协作 LS 就采用标准两步 LS：选第 1 个锚点为参考，差分消去二次项，解线性方程组 Ax=bA\mathbf{x}=b，并要求至少 3 个锚点。

2.2 距离反演
从 RSS 模型：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
反演得到：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
如果忽略噪声，则：
d~i=di\tilde d_i=d_i
于是有距离方程：
∥x−ai∥=d~i\|\mathbf{x}-\mathbf{a}_i\|=\tilde d_i
平方后：
∥x−ai∥2=d~i2\|\mathbf{x}-\mathbf{a}_i\|^2=\tilde d_i^2
展开：
xTx−2aiTx+aiTai=d~i2\mathbf{x}^T\mathbf{x}
-2\mathbf{a}_i^T\mathbf{x}
+\mathbf{a}_i^T\mathbf{a}_i
=
\tilde d_i^2
这里的问题是，每一条方程中都有同一个非线性项：
xTx\mathbf{x}^T\mathbf{x}
LLS 的关键就是用差分把它消掉。

2.3 锚点差分
选第 1 个锚节点作为参考锚点，对第 ii 个锚点和第 1 个锚点的平方距离方程相减。
第 ii 个锚点：
xTx−2aiTx+aiTai=d~i2\mathbf{x}^T\mathbf{x}
-2\mathbf{a}_i^T\mathbf{x}
+\mathbf{a}_i^T\mathbf{a}_i
=
\tilde d_i^2
第 1 个锚点：
xTx−2a1Tx+a1Ta1=d~12\mathbf{x}^T\mathbf{x}
-2\mathbf{a}_1^T\mathbf{x}
+\mathbf{a}_1^T\mathbf{a}_1
=
\tilde d_1^2
相减，xTx\mathbf{x}^T\mathbf{x} 消失：
−2(ai−a1)Tx+(aiTai−a1Ta1)=d~i2−d~12-2(\mathbf{a}_i-\mathbf{a}_1)^T\mathbf{x}
+
(\mathbf{a}_i^T\mathbf{a}_i-\mathbf{a}_1^T\mathbf{a}_1)
=
\tilde d_i^2-\tilde d_1^2
整理：
2(ai−a1)Tx=d~12−d~i2+aiTai−a1Ta12(\mathbf{a}_i-\mathbf{a}_1)^T\mathbf{x}
=
\tilde d_1^2-\tilde d_i^2
+
\mathbf{a}_i^T\mathbf{a}_i-\mathbf{a}_1^T\mathbf{a}_1
写成矩阵形式：
Ax=bA\mathbf{x}=b
其中第 i−1i-1 行为：
Ai−1,:=2(ai−a1)TA_{i-1,:}=2(\mathbf{a}_i-\mathbf{a}_1)^T
bi−1=d~12−d~i2+∥ai∥2−∥a1∥2b_{i-1}=
\tilde d_1^2-\tilde d_i^2
+
\|\mathbf{a}_i\|^2-\|\mathbf{a}_1\|^2
若锚点数 M≥3M\ge 3，二维场景中可以最小二乘求解：
x^LLS=(ATA)−1ATb\hat{\mathbf{x}}_{\text{LLS}}
=
(A^TA)^{-1}A^Tb
或用数值稳定写法：
x^LLS=A\b\hat{\mathbf{x}}_{\text{LLS}}=A\backslash b

2.4 优点
优点 1：实现简单
LLS 只需要矩阵构造和线性方程求解，不需要 CVX，不需要 SDP，不需要迭代。
优点 2：速度快
LLS 的计算复杂度远低于 SDP/SOCP。Li 2023 的复杂度和运行时间比较中，LLS 是最低复杂度基线，远快于各种 SDP/SOCP 方法。
优点 3：适合作为 baseline
LLS 适合做第一层对比：
LS/LLSvsOuyang SDPvsLSRE-SDP\text{LS/LLS}
\quad vs \quad
\text{Ouyang SDP}
\quad vs \quad
\text{LSRE-SDP}
优点 4：适合作为非凸优化初值
如果后续实现 ML refinement，LLS 可作为初值之一。unknown-power 文献中也常把 LLS 作为 ML 初始化对比。

2.5 局限
局限 1：距离反演本身带乘性噪声
上一章已经得到：
d~i=diεi\tilde d_i=d_i\varepsilon_i
所以：
d~i2=di2εi2\tilde d_i^2=d_i^2\varepsilon_i^2
LLS 的差分方程直接使用 d~i2\tilde d_i^2，当 RSS 噪声较大时，d~i2\tilde d_i^2 的误差会被放大。
【综合推断】平方距离差分会把 RSS 噪声中的指数误差进一步放大，这是 LLS 在高噪声下容易退化的重要原因。

局限 2：选参考锚点会引入不对称性
LLS 需要选一个锚点作为参考，例如第 1 个锚点。这样会让所有方程都依赖 d~1\tilde d_1。
如果参考锚点的 RSS 噪声较大，那么它会污染所有差分方程。
【综合推断】这也是 WLS 或多参考差分方法出现的动机之一，但卡片中没有提供多参考差分的具体公式，后续不应编造。

局限 3：需要足够锚点
二维非协作至少需要 3 个有效锚点；项目实现文档中 solve_noncoop_ls 也明确要求至少 3 个锚点。
如果有效锚点少于 3 个，线性方程组欠定，无法唯一定位。

局限 4：对锚点几何敏感
如果锚节点几乎共线，则 ATAA^TA 条件数很差，定位结果会非常不稳定。
数学上表现为：
κ(ATA)≫1\kappa(A^TA)\gg 1
【综合推断】这不是 RSS 模型独有的问题，而是几何定位问题普遍存在的 GDOP / 几何退化问题。本项目可以在实验中通过锚点部署扫描体现。

局限 5：不是严格 ML
LLS 不是直接最大化 RSS 观测的似然，而是经过：
RSS→d~→d~2→差分线性方程\text{RSS}
\rightarrow
\tilde d
\rightarrow
\tilde d^2
\rightarrow
\text{差分线性方程}
这一系列变换后得到的近似。每一步都会改变误差结构。

3. WLS 方法
3.1 为什么加权
人话解释
LS 默认每条测量边一样可信。但 RSS 定位中，不同边的误差大小可能不同。
例如：

远距离边 RSS 更弱，反演距离更不稳定；

不同锚节点受环境遮挡不同；

Taylor 变换后的噪声方差可能与距离观测量相关；

有些测量边处于 NLOS 或遮挡环境，误差更大。

WLS，即 weighted least squares，加权最小二乘，就是给不同残差分配不同权重。可信度高的边权重大，可信度低的边权重小。

3.2 数学表达
普通 LS：
min⁡x∑iri(x)2\min_{\mathbf{x}}
\sum_i
r_i(\mathbf{x})^2
WLS：
min⁡x∑iwiri(x)2\min_{\mathbf{x}}
\sum_i
w_i r_i(\mathbf{x})^2
其中：
wi>0w_i>0
如果知道第 ii 条测量的方差为 σi2\sigma_i^2，经典选择是：
wi=1σi2w_i=\frac{1}{\sigma_i^2}
对 dB 域 ML 来说，权重自然来自：
1σi2\frac{1}{\sigma_i^2}
对距离反演后的模型，权重则可能与 d~i\tilde d_i、did_i、σdB\sigma_{\text{dB}}、β\beta 有关。

3.3 Taylor 后噪声方差与加权动机
从乘性模型：
d~i=diεi\tilde d_i=d_i\varepsilon_i
若噪声较小，对 εi\varepsilon_i 一阶近似：
εi=10−ni10β≈1−ln⁡1010βni\varepsilon_i
=
10^{-\frac{n_i}{10\beta}}
\approx
1-\frac{\ln 10}{10\beta}n_i
于是：
d~i≈di−diln⁡1010βni\tilde d_i
\approx
d_i
-
d_i\frac{\ln 10}{10\beta}n_i
可写成：
d~i=di+ηi\tilde d_i=d_i+\eta_i
其中：
ηi≈−diln⁡1010βni\eta_i\approx
-
d_i\frac{\ln 10}{10\beta}n_i
若：
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\text{dB}}^2)
则：
Var⁡(ηi)≈di2(ln⁡1010β)2σdB2\operatorname{Var}(\eta_i)
\approx
d_i^2
\left(\frac{\ln 10}{10\beta}\right)^2
\sigma_{\text{dB}}^2
这说明距离域加性近似噪声的方差与距离平方成正比。
Ding 2022 卡片也指出 Taylor 后的新噪声标准差与 αiη\alpha_i\eta 成比例，因此不同锚节点的噪声方差不一样。
【综合推断】这正是 WLS 出现的合理性：RSS 反演后，不同测量边的误差方差不同，用统一权重的 LS 会忽略这种差异。

3.4 解决的问题
WLS 试图解决：

普通 LS 中所有边等权的问题；

远距离边绝对误差更大的问题；

距离域噪声异方差问题；

某些测量边质量更差的问题；

线性化后误差方差不均的问题。

在论文综述中，WLS 可作为比 LS/LLS 更合理的传统基线。

3.5 仍然存在的问题
问题 1：权重需要准确估计
理想权重：
wi=1Var⁡(ri)w_i=\frac{1}{\operatorname{Var}(r_i)}
但真实的：
Var⁡(ri)\operatorname{Var}(r_i)
往往依赖未知距离 did_i 或未知位置 x\mathbf{x}。如果用 d~i\tilde d_i 替代 did_i，又会引入噪声。
问题 2：WLS 仍可能基于线性化或 Taylor 近似
如果 WLS 是在距离域 Taylor 近似之后得到的，那么它仍受小噪声假设限制。
问题 3：WLS 不是自动解决非凸性
若残差仍含：
∥x−ai∥\|\mathbf{x}-\mathbf{a}_i\|
或：
log⁡∥x−ai∥\log\|\mathbf{x}-\mathbf{a}_i\|
加权并不会让问题自动变凸。
问题 4：它仍属于绝对误差路线
即使 WLS 加了权，本质仍常常是：
∑iwi(d~i−di)2\sum_i w_i(\tilde d_i-d_i)^2
它没有像 LARE/LSRE 那样直接从乘性误差出发构造相对误差。
【综合推断】WLS 是传统路线的重要改进，但不是本项目主线的最终答案。它应保留为综述材料和可选 baseline。

4. 传统 SDP / SOCP 凸松弛
4.1 为什么需要凸松弛
人话解释
LS、WLS、ML 都会遇到非凸项，例如：
∥x−ai∥\|\mathbf{x}-\mathbf{a}_i\|
∥x−ai∥2\|\mathbf{x}-\mathbf{a}_i\|^2
log⁡∥x−ai∥\log\|\mathbf{x}-\mathbf{a}_i\|
xTx\mathbf{x}^T\mathbf{x}
如果直接求解非凸问题，可能有局部最优和初始化问题。
凸松弛的想法是：

把原来难解的非凸约束或目标，放松成一个更容易求解的凸优化问题。
这个凸问题不一定完全等价于原问题，但可以高效求得全局最优解，并且通常能给出较好的位置估计。

SDP 和 SOCP 是 RSS 定位中最常见的两类凸松弛工具。Tomic 2015 明确使用非协作 SOCP 和协作 SDP；Ding 2022 使用 SDP 并给出 SOCP 形式；Ouyang 2010 使用 SDP；Li 2023 使用 mixed SDP-SOCP。   

4.2 SDP 思想
4.2.1 从二次项到矩阵提升
对于未知位置：
x∈R2\mathbf{x}\in\mathbb{R}^2
定义：
X=xxTX=\mathbf{x}\mathbf{x}^T
那么：
∥x−ai∥2=xTx−2aiTx+aiTai\|\mathbf{x}-\mathbf{a}_i\|^2
=
\mathbf{x}^T\mathbf{x}
-2\mathbf{a}_i^T\mathbf{x}
+\mathbf{a}_i^T\mathbf{a}_i
可以写成：
tr⁡(X)−2aiTx+∥ai∥2\operatorname{tr}(X)-2\mathbf{a}_i^T\mathbf{x}+\|\mathbf{a}_i\|^2
如果 X=xxTX=\mathbf{x}\mathbf{x}^T，这与原距离平方完全等价。
但约束：
X=xxTX=\mathbf{x}\mathbf{x}^T
是非凸的，因为它等价于一个 rank-one 约束。

4.2.2 半正定松弛
构造增广矩阵：
Z=[XxxT1]Z=
\begin{bmatrix}
X & \mathbf{x}\\
\mathbf{x}^T & 1
\end{bmatrix}
精确关系要求：
X=xxTX=\mathbf{x}\mathbf{x}^T
等价于：
Z⪰0,rank⁡(Z)=1Z\succeq0,\quad \operatorname{rank}(Z)=1
SDP 松弛就是保留：
Z⪰0Z\succeq0
去掉：
rank⁡(Z)=1\operatorname{rank}(Z)=1
于是原来的非凸 rank 约束被放松成凸的半正定约束。

4.2.3 SDP 的价值
SDP 的优点：

是凸优化；

不需要初始化；

可以由 CVX/SeDuMi/SDPT3 求解；

可用于非协作和协作；

在协作定位中，矩阵提升能自然表达多节点之间的距离平方。

Biswas 等距离测量 SDP 文献虽不是 RSS 主线，但提供了协作定位 SDP 建模、通信边集合构造和图实现背景，可作为 SDP/SDR 章节的基础材料。

4.3 SOCP 思想
人话解释
SOCP，即 second-order cone programming，二阶锥规划，比 SDP 结构更轻。很多范数约束可以写成二阶锥形式，例如：
∥x−ai∥≤gi\|\mathbf{x}-\mathbf{a}_i\|\le g_i
这就是一个二阶锥约束。
如果定位问题能被转化为一组范数上界、线性约束、二阶锥约束，就可以用 SOCP 求解。相比 SDP，SOCP 通常变量和矩阵规模更小，求解速度更快。

典型形式
如果引入辅助变量：
gi≥∥x−ai∥g_i\ge \|\mathbf{x}-\mathbf{a}_i\|
则可写成 SOCP 约束：
∥x−ai∥2≤gi\|\mathbf{x}-\mathbf{a}_i\|_2\le g_i
如果目标中有：
αigi−d0\alpha_i g_i-d_0
则可通过 epigraph 变量写成：
∥z∥2≤t\|\mathbf{z}\|_2\le t
或类似标准锥形式。
Tomic 2015 的非协作已知发射功率场景正是将 ML 近似为 LS 后，再构造 SOCP；协作场景则更适合 SDP，因为多源节点之间耦合更强。

SOCP 的价值
SOCP 的优点：

相比 SDP 通常更快；

CVX 支持；

适合非协作或结构较简单的问题；

可作为传统 convex relaxation 基线；

在未知参数拓展中，也常被用作两阶段或迭代算法的一部分。

局限是：

不能像 SDP 那样自然表示所有 Gram 矩阵关系；

协作多节点问题中 source-source 耦合较复杂；

有些 SOCP 形式依赖额外近似或两阶段处理；

与 LSRE-SDP 的目标函数不完全一致。

4.4 Ouyang / Tomic 路线
4.4.1 Ouyang 类 RSS-SDP 方法
人话解释
Ouyang 2010 是 RSS 定位中非常重要的 SDP 基线。它关注 RSS 对数路径损耗模型下 ML 非凸、初始化敏感、直接距离转换误差大的问题，并提出非协作与协作 SDP 方案。
它的核心价值在于：

把 RSS/path-loss 变换成平方距离型观测；

构造比值型残差；

用 SDP 松弛处理距离平方中的非凸项；

同时覆盖非协作和协作场景；

可作为本项目的传统 SDP baseline。

Ouyang 的距离平方观测
Ouyang 使用 path-loss：
Li=L0+10γlog⁡10∥θ−ϕi∥d0+miL_i=L_0+10\gamma\log_{10}\frac{\|\theta-\phi_i\|}{d_0}+m_i
定义平方距离型观测：
βi2=d0210Li−L05γ\beta_i^2=d_0^2 10^{\frac{L_i-L_0}{5\gamma}}
注意分母是 5γ5\gamma，因为这是平方距离：
di2d_i^2
而不是距离：
did_i
项目架构文档中已经把 Ouyang 基线实现为 solve_noncoop_sdp，使用 beta2_ouyang 变换，并通过 CVX + SDPT3 求解。

Ouyang 非协作 SDP 基本结构
非协作中：
θ=[x,y]T\theta=[x,y]^T
引入：
X=θθTX=\theta\theta^T
距离平方写成：
∥θ−ϕi∥2=tr⁡(X)−2ϕiTθ+∥ϕi∥2\|\theta-\phi_i\|^2
=
\operatorname{tr}(X)-2\phi_i^T\theta+\|\phi_i\|^2
项目实现文档中对应约束包括：
tr⁡(X)−2aiTθ+∥ai∥2≤βi2t\operatorname{tr}(X)-2a_i^T\theta+\|a_i\|^2 \le \beta_i^2 t
以及 Schur 补型 LMI：
[tr⁡(X)−2aiTθ+∥ai∥2βiβiti]⪰0\begin{bmatrix}
\operatorname{tr}(X)-2a_i^T\theta+\|a_i\|^2 & \beta_i\\
\beta_i & t_i
\end{bmatrix}
\succeq 0
和：
[XθθT1]⪰0\begin{bmatrix}
X & \theta\\
\theta^T & 1
\end{bmatrix}
\succeq 0
实际代码中使用的是 CVX 形式。

Ouyang 与本项目主线的关系
Ouyang 是传统 SDP 基线，而不是 LSRE 主线。
它有两个作用：

作为传统 RSS-SDP 方法，进入第 03 章；

作为本项目实验中的 SDP baseline，与 LS 和 LSRE-SDP 对比。

【综合推断】Ouyang 的比值型思想与“相对误差”有一定接近性，但它不是 Wang 2019 那种 LARE → LSRE → SDP 的主线推导。因此在知识库中应把它放在“传统 SDP / 早期 RSS-SDP 路线”，而不是直接等同于 LSRE-SDP。

4.4.2 Tomic 类 convex relaxation 方法
人话解释
Tomic 2015 的代表性在于：它非常清楚地展示了从 ML 到 LS，再到 SOCP/SDP 的传统 convex relaxation 路线。
它的核心链条是：
RSS/path-loss ML→小噪声指数近似→LS 目标→SOCP/SDP 凸松弛\text{RSS/path-loss ML}
\rightarrow
\text{小噪声指数近似}
\rightarrow
\text{LS 目标}
\rightarrow
\text{SOCP/SDP 凸松弛}
Tomic 2015 卡片明确说明：该论文主要解决 RSS 测量下 WSN 节点定位中 ML 非凸难以全局求解的问题，采用将 ML 近似为平滑 LS 后进行 SOCP/SDP 凸松弛的方法。

Tomic 的近似 LS
Tomic 的 path-loss 模型：
Li=L0+10γlog⁡10∥x−si∥d0+viL_i=L_0+10\gamma\log_{10}\frac{\|\mathbf{x}-\mathbf{s}_i\|}{d_0}+v_i
定义：
αi=10L0−Li10γ\alpha_i=10^{\frac{L_0-L_i}{10\gamma}}
小噪声下：
αi∥x−si∥≈d0\alpha_i\|\mathbf{x}-\mathbf{s}_i\|\approx d_0
于是构造 LS：
min⁡x∑i(αi∥x−si∥−d0)2\min_{\mathbf{x}}
\sum_i
\left(
\alpha_i\|\mathbf{x}-\mathbf{s}_i\|-d_0
\right)^2
这仍然是非凸的，因为 ∥x−si∥\|\mathbf{x}-\mathbf{s}_i\| 出现在平方目标中，但它比原始 log-ML 更容易进行锥松弛。

非协作 SOCP
引入：
gi≥∥x−si∥g_i\ge \|\mathbf{x}-\mathbf{s}_i\|
则可构造：
zi=αigi−d0z_i=\alpha_i g_i-d_0
并最小化：
∑izi2\sum_i z_i^2
或其 epigraph 形式。
【综合推断】这条路线的重点是“用小噪声近似把 log 去掉，再用锥约束处理距离范数”。

协作 SDP
协作场景中，多源节点位置写成：
X=[x1,…,xM]\mathbf{X}=[\mathbf{x}_1,\dots,\mathbf{x}_M]
或向量化为：
y=vec⁡(X)\mathbf{y}=\operatorname{vec}(\mathbf{X})
source-anchor 边：
∥xi−sj∥\|\mathbf{x}_i-\mathbf{s}_j\|
source-source 边：
∥xi−xk∥\|\mathbf{x}_i-\mathbf{x}_k\|
由于存在多个未知节点之间的耦合，常引入：
Y=yyTY=\mathbf{y}\mathbf{y}^T
再松弛为：
Y⪰yyTY\succeq \mathbf{y}\mathbf{y}^T
或：
[YyyT1]⪰0\begin{bmatrix}
Y & \mathbf{y}\\
\mathbf{y}^T & 1
\end{bmatrix}\succeq 0
从而得到 SDP。

Tomic 与本项目主线的关系
Tomic 的作用不是直接提供 LSRE 公式，而是提供传统 convex relaxation 框架：

非协作 SOCP；

协作 SDP；

通信半径建边；

集中式求解；

CVX/SeDuMi 实验路线；

已知/未知发射功率、已知/未知 PLE 的拓展结构。

本项目可借鉴其建模方式和实验组织，但主线目标函数要从绝对误差 LS 改为相对误差 LSRE。

4.4.3 Ding 类 MLE-SDP 方法
Ding 2022 更偏非协作单目标 MLE-SDP 基线。
其价值：

从 path-loss ML 出发；

指数变换到距离域；

Taylor 近似噪声；

引入距离辅助变量；

构造 SDP/SOCP；

有真实实验，但细节不足。

卡片明确指出 Ding 2022 可作为非协作 RSS 定位的 ML-SDP 基线，可支撑 RSS 对数模型到乘性距离模型的推导，但不是 LSRE/LARE 主线。
【综合推断】Ding 适合放在“传统 ML-SDP / Taylor-SDP”路线中，而不是放到相对误差路线中。

4.4.4 Li 类 mixed SDP-SOCP 方法
Li 2023 主要研究 unknown transmit power 的协作定位，使用 mixed SDP-SOCP。
它的价值是：

提供协作定位凸松弛框架；

提供 FCUP、SDP-Tomic、SOCP-U 等 baseline；

提供 CRLB 推导模板；

提供通信半径和复杂度实验参考；

但不基于相对误差准则，不作为本项目核心公式来源。

【综合推断】Li 2023 适合放入拓展方向和实验对比背景，尤其是 unknown P0P_0、mixed SDP-SOCP、复杂度分析，而不是第一版主算法。

4.5 与 LSRE-SDP 的区别
传统 SDP/SOCP 与 LSRE-SDP 的区别不在于“是否用了 SDP”，而在于“优化目标来自哪里”。
传统路线
传统路线通常是：
RSS dB 模型→指数变换→Taylor / 小噪声近似→距离域 LS / WLS→SDP/SOCP 松弛\text{RSS dB 模型}
\rightarrow
\text{指数变换}
\rightarrow
\text{Taylor / 小噪声近似}
\rightarrow
\text{距离域 LS / WLS}
\rightarrow
\text{SDP/SOCP 松弛}
核心是绝对误差或近似 ML 残差。
例如：
∑i(αi∥x−si∥−d0)2\sum_i
\left(
\alpha_i\|\mathbf{x}-\mathbf{s}_i\|-d_0
\right)^2
或：
∑iwi(d~i−∥x−ai∥)2\sum_i
w_i
\left(
\tilde d_i-\|\mathbf{x}-\mathbf{a}_i\|
\right)^2
LSRE-SDP 路线
LSRE-SDP 路线是：
RSS dB 模型→距离反演→d~i=diεi→相对误差准则→LSRE→SDP/SDR\text{RSS dB 模型}
\rightarrow
\text{距离反演}
\rightarrow
\tilde d_i=d_i\varepsilon_i
\rightarrow
\text{相对误差准则}
\rightarrow
\text{LSRE}
\rightarrow
\text{SDP/SDR}
核心不是把乘性噪声硬近似成加性噪声，而是直接承认：
d~i=diεi\tilde d_i=d_i\varepsilon_i
然后构造相对误差。
Wang 2019 卡片明确指出其贡献链条为：将 RSS 对数模型转化为乘性模型，开发 LSRE 准则近似 ML，并通过 SDR 得到凸 SDP。

5. 传统路线留下的问题
5.1 问题 1：RSS 对数模型本身非凸
原始 ML 里有：
log⁡10∥x−ai∥\log_{10}\|\mathbf{x}-\mathbf{a}_i\|
这导致无闭式解、非凸、局部最优和初始化问题。

5.2 问题 2：距离反演改变了误差结构
RSS 反演后：
d~i=diεi\tilde d_i=d_i\varepsilon_i
不是：
d~i=di+ηi\tilde d_i=d_i+\eta_i
因此，把 d~i\tilde d_i 当成加性噪声距离测量，本身已经是近似。

5.3 问题 3：Taylor 近似依赖小噪声
Taylor 近似：
10x≈1+(ln⁡10)x10^x\approx1+(\ln10)x
要求 xx 足够小。对应 RSS 定位中就是：
ni10β\frac{n_i}{10\beta}
要足够小。
当 σdB\sigma_{\text{dB}} 较大时，近似误差会明显变大。项目开题文本已经明确指出：阴影噪声较大时，传统绝对误差准则和线性化近似可能引入明显误差。

5.4 问题 4：LS / LLS 对远距离误差敏感
乘性模型下：
d~i−di=di(εi−1)\tilde d_i-d_i=d_i(\varepsilon_i-1)
绝对误差随 did_i 增大而增大。
因此 LS 目标：
∑i(d~i−di)2\sum_i(\tilde d_i-d_i)^2
可能被远距离边支配。

5.5 问题 5：LLS 的平方距离差分放大噪声
LLS 使用：
d~i2\tilde d_i^2
如果：
d~i=diεi\tilde d_i=d_i\varepsilon_i
则：
d~i2=di2εi2\tilde d_i^2=d_i^2\varepsilon_i^2
噪声经过平方进一步放大。

5.6 问题 6：WLS 需要正确权重
WLS 的效果依赖：
wiw_i
如果权重估计不准，WLS 可能不稳定，甚至不如 LS。

5.7 问题 7：SDP/SOCP 解决的是优化难题，不一定解决准则匹配问题
凸松弛可以缓解非凸优化问题：
局部最优→凸问题全局最优\text{局部最优}
\rightarrow
\text{凸问题全局最优}
但如果目标函数本身仍然是基于不合适的绝对误差或小噪声近似，那么即使求得凸问题的全局最优，也不代表它最符合 RSS 乘性噪声结构。
【综合推断】这就是本项目需要“相对误差准则 + SDP”的原因：不是只要 SDP 就够，而是要先有适合乘性误差的目标函数，再用 SDP 解决目标函数带来的非凸性。

6. 为什么需要相对误差路线
6.1 从乘性误差重新看残差
上一章得到：
d~i=diεi\tilde d_i=d_i\varepsilon_i
如果构造绝对误差：
d~i−di=di(εi−1)\tilde d_i-d_i=d_i(\varepsilon_i-1)
距离尺度 did_i 没有消掉。
如果构造相对真实距离误差：
d~i−didi=εi−1\frac{\tilde d_i-d_i}{d_i}
=
\varepsilon_i-1
如果构造相对测量距离误差：
d~i−did~i=1−1εi\frac{\tilde d_i-d_i}{\tilde d_i}
=
1-\frac{1}{\varepsilon_i}
这两个残差都主要由乘性噪声因子决定，而不是被距离尺度直接放大。

6.2 相对误差路线的逻辑优势
相对误差路线的优势不是“公式更复杂”，而是“误差准则更贴合噪声结构”。
传统 LS 假设更接近：
d~i=di+ηi\tilde d_i=d_i+\eta_i
相对误差路线更贴近：
d~i=diεi\tilde d_i=d_i\varepsilon_i
因此：
乘性模型⇒相对误差\text{乘性模型}
\Rightarrow
\text{相对误差}
是自然递进。

6.3 为什么不是停留在 LARE
LARE 通常涉及绝对值相对误差：
∣d~i−didi∣+∣d~i−did~i∣\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
绝对值形式统计意义清楚，但不一定最方便 SDP 推导。
LSRE 则通过平方化，使目标更容易展开，并能通过辅助变量、Schur 补、SDR 进入 SDP。
【综合推断】第 04 章要重点解释的就是：为什么从 LARE 走向 LSRE，以及 LSRE 展开式为什么适合 SDP。

6.4 本项目主线位置
本项目的理论主线应写成：
ML 是自然起点，但非凸\text{ML 是自然起点，但非凸}
LS/LLS/WLS 是低复杂度近似，但误差结构不完全匹配\text{LS/LLS/WLS 是低复杂度近似，但误差结构不完全匹配}
传统 SDP/SOCP 解决优化难题，但多基于绝对误差或 Taylor 近似\text{传统 SDP/SOCP 解决优化难题，但多基于绝对误差或 Taylor 近似}
RSS 反演后是乘性误差\text{RSS 反演后是乘性误差}
乘性误差更适合相对误差准则\text{乘性误差更适合相对误差准则}
LSRE 把相对误差变成适合 SDP 的平方形式\text{LSRE 把相对误差变成适合 SDP 的平方形式}

7. 本章在毕业论文中的作用
7.1 可进入论文“相关工作 / 方法综述”的内容
本章可以支撑毕业论文中以下内容：

RSS 定位原始 ML 估计器；

ML 的非凸性和初始化问题；

LS / LLS 的距离反演与锚点差分；

WLS 的加权动机；

传统 SDP / SOCP 凸松弛；

Ouyang 2010 RSS-SDP 基线；

Tomic 2015 convex relaxation 路线；

Ding 2022 MLE-SDP 基线；

Li 2023 mixed SDP-SOCP 拓展；

传统路线在高噪声下的不足；

引出相对误差准则。

7.2 可进入项目实现文档的内容
可转化为实现模块的内容包括：
方法是否建议实现作用LLS / LS已实现或应保留低复杂度 baselineWLS可选，目前占位加权 baselineOuyang 2010 SDP已实现或应保留传统 SDP baselineTomic SOCP/SDP可选传统 convex relaxation 对比Ding MLE-SDP可选非协作 ML-SDP baselineML refinement可选，不做第一版主线展示初始化敏感性LSRE-SDP主线后续章节展开
项目架构文档显示当前已完成非协作 LS、Ouyang2010 SDP、Wang2019 LSRE-SDP 和协作 LSRE-SDP；WLS 目前仅为占位，未实现。

7.3 暂不进入实现但保留为论文材料的内容
以下内容建议保留为论文综述或未来工作，不进入第一版实现：

unknown P0P_0 的 ML/SDP/SOCP；

unknown β\beta / PLE；

NLOS 偏置模型；

anchor uncertainty；

真实实验系统；

大规模分布式 SDP；

mixed SDP-SOCP 完整复现；

CRLB 完整推导与代码化；

ML 多初值全局搜索。

7.4 本章对后续章节的桥接
本章之后应进入第 04 章：
传统绝对误差→相对误差→LARE→LSRE\text{传统绝对误差}
\rightarrow
\text{相对误差}
\rightarrow
\text{LARE}
\rightarrow
\text{LSRE}
也就是说：

第 02 章说明 RSS 反演后为什么是乘性误差；

第 03 章说明传统方法如何处理，以及为什么还不够；

第 04 章正式构造相对误差准则；

第 05 章讲 SDP/SDR/Schur 补工具；

第 06、07 章再分别写非协作与协作 LSRE-SDP。

8. 待核对问题
8.1 LS 与 LLS 命名
有些文献把线性化最小二乘称为 LS，有些称为 LLS。
处理意见： 本项目知识库中统一区分：
LS=泛指最小二乘准则\text{LS}
=
\text{泛指最小二乘准则}
LLS=锚点差分后线性最小二乘\text{LLS}
=
\text{锚点差分后线性最小二乘}
代码中 solve_noncoop_ls 实际是线性化 LS / LLS。

8.2 WLS 公式是否进入第一版
当前项目架构中 WLS 是占位，未实现。
处理意见： 第 03 章保留 WLS 理论动机；第一版实现不强制加入。毕业论文中可写作“传统 WLS 方法可进一步考虑测量方差差异，但本文重点放在相对误差准则”。

8.3 Ouyang 是否算“相对误差”主线
Ouyang 使用比值型残差，与相对误差思想接近，但它不是 Wang 2019 的 LARE/LSRE 推导。
处理意见： Ouyang 放在“传统 RSS-SDP / 比值型 SDP 基线”，不直接等同于 LSRE-SDP。

8.4 Tomic 是否进入主线公式
Tomic 提供完整非协作 SOCP 与协作 SDP 框架，但目标函数主要来自 ML 的 LS 近似，不是 LSRE。
处理意见： Tomic 作为传统 convex relaxation 路线和协作建模参考，不作为第 06、07 章核心 LSRE 公式来源。

8.5 Ding 2022 的 SDP 约束可否直接实现
Ding 卡片中提示部分 SDP 约束存在矩阵非对称、辅助变量定义不充分、LSRE 图例命名混乱、CRLB 未给公式等问题。
处理意见： Ding 可作为 MLE-SDP 思路参考，但若要实现，必须人工核对原文公式，不直接照抄卡片中的疑似问题公式。

8.6 Li 2023 的 mixed SDP-SOCP 是否进入第一版
Li 2023 主要处理 unknown transmit power，与本项目第一版 known P0P_0 不一致。
处理意见： 放入第 08 章拓展方向；第 03 章只作为“传统/扩展凸松弛路线”简要保留。

8.7 CRLB 是否本章展开
多篇文献涉及 CRLB，但本章主题是传统定位方法与凸松弛路线，不展开 CRLB 公式。
处理意见： CRLB 放入实验验证体系或单独理论背景段落；第 03 章只说明它可作为性能下界。

8.8 ML 是否需要实现
ML 是理论上自然的基线，但非凸且依赖初始化。
处理意见： 第一版不强制实现 ML；可在论文中作为理论基准。若时间允许，可实现“以 SDP/LLS 为初值的 ML refinement”。

8.9 SDP 复杂度问题
SDP 比 LS/LLS 更稳定，但计算复杂度高，尤其协作全局 SDP 随未知节点数量增加而变慢。项目架构中也注明全局 SDP 在大规模网络下性能受限。
处理意见： 后续实验应记录 runtime，尤其在目标数扫描和通信半径扫描中说明精度与复杂度权衡。

8.10 本章最终定位
本章不是“方法实现说明”，而是“为什么需要主线方法”的铺垫。
最终结论应写成：

ML 是自然但非凸；LS/LLS 简单但近似粗；WLS 试图修正异方差但依赖权重；SDP/SOCP 缓解非凸优化但未必解决误差准则匹配。由于 RSS 距离反演后具有乘性误差结构，因此后续需要引入相对误差准则，并进一步构造适合 SDP 松弛的 LSRE。

---


继续第四章，我都看完了，感觉相当不错Show moreShow less

---


我会继续保持前几章的写法，但这一章会更偏“主线理论章”：先解释为什么相对误差合理，再把 LARE、LSRE、展开式、常数项和 SDP 入口逐步接起来。

---


04_相对误差准则_LARE_LSRE

本章目的：讲清楚“为什么 RSS 乘性误差更适合相对误差准则”，以及“为什么要从 LARE 转向 LSRE”。
本章处于主线理论核心位置：
RSS 模型→距离反演→乘性误差→相对误差准则→LARE→LSRE→SDP/SDR\text{RSS 模型}
\rightarrow
\text{距离反演}
\rightarrow
\text{乘性误差}
\rightarrow
\text{相对误差准则}
\rightarrow
\text{LARE}
\rightarrow
\text{LSRE}
\rightarrow
\text{SDP/SDR}
这一章仍然不展开完整 SDP 约束；SDP、Schur 补、矩阵提升放到第 05 章。第 06、07 章再写非协作与协作 LSRE-SDP 的完整算法条目。

1. 从绝对误差到相对误差
1.1 人话解释
传统 LS / WLS 方法常常关心“测量值和模型值差了多少”，也就是绝对误差。例如 RSS 反演距离为 d~i\tilde d_i，真实模型距离为 di(x)d_i(\mathbf{x})，普通绝对误差就是：
d~i−di\tilde d_i-d_i
或者平方形式：
(d~i−di)2(\tilde d_i-d_i)^2
这种准则在加性误差模型下很自然。例如：
d~i=di+ηi\tilde d_i=d_i+\eta_i
如果 ηi\eta_i 是零均值、同方差、加性噪声，那么最小化绝对误差平方和是合理的。
但 RSS 距离反演后的模型不是简单加性误差，而是：
d~i=diεi\tilde d_i=d_i\varepsilon_i
也就是乘性误差。上一章已经推导出：
εi=10−ni10β\varepsilon_i=10^{-\frac{n_i}{10\beta}}
其中 nin_i 是 dB 域高斯噪声，因此 εi\varepsilon_i 是对数正态乘性噪声。Wang 2019 的主线正是将 RSS 对数模型转化为乘性模型，再进一步发展相对误差准则与 LSRE-SDP。
因此，绝对误差：
d~i−di=di(εi−1)\tilde d_i-d_i=d_i(\varepsilon_i-1)
会被真实距离 did_i 放大。距离越大，即使乘性噪声比例一样，绝对误差也越大。
相对误差则会把尺度除掉。例如：
d~i−didi=εi−1\frac{\tilde d_i-d_i}{d_i}
=
\varepsilon_i-1
此时误差只与乘性噪声因子有关，而不直接随距离尺度放大。
【综合推断】这就是相对误差准则在 RSS 定位中合理的根本原因：RSS 反演距离不是“真距离 + 加性噪声”，而是“真距离 × 乘性噪声”。

1.2 数学上的对比
绝对误差
eiabs=d~i−die_i^{abs}=\tilde d_i-d_i
代入乘性模型：
eiabs=di(εi−1)e_i^{abs}=d_i(\varepsilon_i-1)
如果 did_i 较大，则即使 εi−1\varepsilon_i-1 不大，绝对误差仍然可能很大。

相对误差
相对误差的一种形式是：
eirel,true=d~i−didie_i^{rel,true}
=
\frac{\tilde d_i-d_i}{d_i}
代入乘性模型：
eirel,true=εi−1e_i^{rel,true}
=
\varepsilon_i-1
另一种形式是：
eirel,meas=d~i−did~ie_i^{rel,meas}
=
\frac{\tilde d_i-d_i}{\tilde d_i}
代入乘性模型：
eirel,meas=1−1εie_i^{rel,meas}
=
1-\frac{1}{\varepsilon_i}
两者都与乘性噪声比例有关，而不是直接由距离大小决定。

1.3 一个直观例子
假设两条边的乘性误差都为 10%10\%，即：
ε1=ε2=1.1\varepsilon_1=\varepsilon_2=1.1
第一条边真实距离：
d1=2 md_1=2\text{ m}
第二条边真实距离：
d2=20 md_2=20\text{ m}
则反演距离：
d~1=2.2 m\tilde d_1=2.2\text{ m}
d~2=22 m\tilde d_2=22\text{ m}
绝对误差分别是：
∣d~1−d1∣=0.2 m|\tilde d_1-d_1|=0.2\text{ m}
∣d~2−d2∣=2 m|\tilde d_2-d_2|=2\text{ m}
如果用绝对误差平方，第二条边的贡献会是第一条边的 100100 倍：
22/0.22=1002^2/0.2^2=100
但两条边的相对误差都是：
10%10\%
【综合推断】在乘性误差模型下，绝对误差会天然偏向惩罚长距离边，而相对误差更符合“误差比例相同则误差水平相近”的直觉。

1.4 与传统方法的关系
第 03 章已经说明，传统 LS、LLS、WLS、SDP/SOCP 方法往往基于绝对误差、线性化或 Taylor 近似。开题文本也明确指出，RSS 模型在功率域 / 距离域下具有乘性误差结构，相对误差准则更适合刻画这种误差；而传统绝对误差准则和线性化近似在阴影噪声较大时可能引入明显误差。
因此本章不是抛弃旧方法，而是完成一个理论转向：
加性误差思维→乘性误差思维\text{加性误差思维}
\rightarrow
\text{乘性误差思维}
绝对误差→相对误差\text{绝对误差}
\rightarrow
\text{相对误差}

2. 两类相对误差
RSS 乘性模型下有两个自然的参照物：

测量值 d~i\tilde d_i；

真实 / 模型值 did_i。

因此相对误差有两类。

2.1 relative-to-measured
人话解释
relative-to-measured 是“相对测量值的误差”。也就是说，误差分母用 RSS 反演得到的距离观测 d~i\tilde d_i。
公式为：
eiM=d~i−did~ie_i^{M}
=
\frac{\tilde d_i-d_i}{\tilde d_i}
取绝对值：
∣eiM∣=∣d~i−did~i∣|e_i^{M}|
=
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
这里的 MM 可以理解为 measured。
它表达的是：

模型距离 did_i 相对于测量距离 d~i\tilde d_i 偏了多少比例。

代入乘性模型
由：
d~i=diεi\tilde d_i=d_i\varepsilon_i
得到：
eiM=diεi−didiεie_i^{M}
=
\frac{d_i\varepsilon_i-d_i}{d_i\varepsilon_i}
=εi−1εi=
\frac{\varepsilon_i-1}{\varepsilon_i}
=1−1εi=
1-\frac{1}{\varepsilon_i}
因此：
∣eiM∣=∣1−1εi∣|e_i^M|
=
\left|
1-\frac{1}{\varepsilon_i}
\right|

特点
relative-to-measured 的特点是：

分母是观测量 d~i\tilde d_i，可由 RSS 直接计算；

当测量距离很大时，误差被大测量值归一化；

它对 εi\varepsilon_i 的倒数敏感；

它体现“以测量为参照”的误差比例。

【综合推断】在实现中，d~i\tilde d_i 是已知量，因此 relative-to-measured 项的分母不含优化变量，形式上更容易处理。

2.2 relative-to-true
人话解释
relative-to-true 是“相对真实距离 / 模型距离的误差”。也就是说，误差分母用 did_i。
公式为：
eiT=d~i−didie_i^{T}
=
\frac{\tilde d_i-d_i}{d_i}
取绝对值：
∣eiT∣=∣d~i−didi∣|e_i^{T}|
=
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
这里的 TT 可以理解为 true。
它表达的是：

测量距离 d~i\tilde d_i 相对于模型距离 did_i 偏了多少比例。

代入乘性模型
由：
d~i=diεi\tilde d_i=d_i\varepsilon_i
得到：
eiT=diεi−didie_i^{T}
=
\frac{d_i\varepsilon_i-d_i}{d_i}
=εi−1=
\varepsilon_i-1
因此：
∣eiT∣=∣εi−1∣|e_i^T|
=
|\varepsilon_i-1|

特点
relative-to-true 的特点是：

分母是 did_i，而 did_i 依赖未知位置；

它非常直接地反映乘性噪声偏离 1 的程度；

由于分母含优化变量，后续优化会更难；

它体现“以真实 / 模型距离为参照”的误差比例。

【综合推断】relative-to-true 的统计解释更直接，但优化上更麻烦，因为 did_i 是未知位置的函数，会带来分式非凸项。

2.3 为什么要同时考虑两类相对误差
只用 relative-to-true：
∣d~i−didi∣\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
会偏向以模型值为标准。
只用 relative-to-measured：
∣d~i−did~i∣\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
会偏向以观测值为标准。
LARE / LSRE 的思想是同时考虑这两种比例误差，使准则在“测量值”和“真实值”之间更对称。Wang 2019 卡片中明确给出非协作 LARE 形式，同时包含相对测量距离和相对真实距离两项。

3. LARE 准则
3.1 形式
LARE 是 least absolute relative error，最小绝对相对误差。
对 RSS 反演距离模型：
d~i=diεi\tilde d_i=d_i\varepsilon_i
非协作场景下，LARE 可写为：
x^LARE=arg⁡min⁡x∑i∈A(∣d~i−did~i∣+∣d~i−didi∣)\hat{\mathbf{x}}_{\text{LARE}}
=
\arg\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
\right)
其中：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
Wang 2019 卡片中也给出该形式：将 RSS 模型变成乘性模型后，非协作 LARE 为两类绝对相对误差之和。

3.2 统计意义
3.2.1 与乘性误差匹配
代入：
d~i=diεi\tilde d_i=d_i\varepsilon_i
得到：
∣d~i−did~i∣=∣1−1εi∣\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
=
\left|
1-\frac{1}{\varepsilon_i}
\right|
∣d~i−didi∣=∣εi−1∣\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
=
|\varepsilon_i-1|
所以每条边的 LARE 误差是：
∣1−1εi∣+∣εi−1∣\left|
1-\frac{1}{\varepsilon_i}
\right|
+
|\varepsilon_i-1|
它直接围绕乘性噪声因子 εi\varepsilon_i 展开，而不是围绕绝对误差 d~i−di\tilde d_i-d_i 展开。
【综合推断】这说明 LARE 对乘性误差的适配性比普通 LS 更强，因为它惩罚的是比例偏差，而不是距离尺度放大后的绝对偏差。

3.2.2 对尺度变化不敏感
如果所有距离统一放大，例如单位从米变成厘米：
di′=100did_i' = 100d_i
d~i′=100d~i\tilde d_i'=100\tilde d_i
则：
d~i′−di′d~i′=100d~i−100di100d~i=d~i−did~i\frac{\tilde d_i'-d_i'}{\tilde d_i'}
=
\frac{100\tilde d_i-100d_i}{100\tilde d_i}
=
\frac{\tilde d_i-d_i}{\tilde d_i}
d~i′−di′di′=100d~i−100di100di=d~i−didi\frac{\tilde d_i'-d_i'}{d_i'}
=
\frac{100\tilde d_i-100d_i}{100d_i}
=
\frac{\tilde d_i-d_i}{d_i}
因此 LARE 不受单位尺度影响。
【综合推断】这种尺度不变性很适合 RSS 定位，因为不同边的距离尺度可能差别很大。

3.2.3 对过估计和欠估计更对称
设：
ti=d~idit_i=\frac{\tilde d_i}{d_i}
如果 ti>1t_i>1，表示测量距离大于模型距离。
如果 ti<1t_i<1，表示测量距离小于模型距离。
LARE 同时使用：
∣ti−1∣|t_i-1|
和：
∣1−1ti∣\left|1-\frac{1}{t_i}\right|
使得过估计和欠估计都被惩罚。

3.3 用于 RSS 定位时的困难
LARE 的统计动机清楚，但直接用于 RSS 定位会遇到优化困难。
困难 1：含绝对值
LARE 目标中有：
∣d~i−did~i∣\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
和：
∣d~i−didi∣\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
绝对值本身可以通过 epigraph 转化，但结合距离分式后仍然复杂。

困难 2：含分式
第二项中有：
1di\frac{1}{d_i}
其中：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
这导致目标包含：
1∥x−ai∥\frac{1}{\|\mathbf{x}-\mathbf{a}_i\|}
是高度非线性的。

困难 3：did_i 依赖未知位置
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
使得 LARE 不是简单的“对已知测量值做误差拟合”，而是对未知位置的非线性函数做分式优化。

困难 4：不容易直接构造 SDP 松弛
LARE 是绝对值和分式混合形式。若直接处理：
∣d~i−didi∣\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
需要处理 did_i、1/di1/d_i、绝对值以及范数。相比之下，LSRE 展开后会自然出现：
d~i2di2+di2d~i2\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
再令：
ui=di2u_i=d_i^2
就能更方便地通过辅助变量与 Schur 补处理。Wang 2019 卡片也指出，LARE 仍非凸且难以松弛，所以进一步转为 LSRE。

4. LSRE 准则
4.1 为什么平方化
LSRE 是 least squared relative error，最小二乘相对误差。
从 LARE 到 LSRE 的动机有三点：

便于展开
LARE 是绝对值之和，LSRE 将相对误差组合平方化后，可以化成更规整的代数表达式。

便于 SDP 松弛
平方后可得到 di2d_i^2、1/di21/d_i^2 这类结构，适合引入 ui=di2u_i=d_i^2 和倒数辅助变量。

与最小二乘框架一致
本项目是“基于相对误差准则的 RSS 定位算法设计”，LSRE 保留了 LS 的平方误差形式，但误差本身是相对误差。

【综合推断】LSRE 可以理解为：把传统 LS 中的“绝对误差平方”换成“相对误差的平方化表达”，既保留最小二乘的可处理性，又贴合乘性误差结构。

4.2 公式
非协作 RSS 已知 P0P_0 场景中：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
LARE 每一项为：
∣d~i−did~i∣+∣d~i−didi∣\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
LSRE 可以写成：
x^LSRE=arg⁡min⁡x∑i∈A(∣d~i−did~i∣+∣d~i−didi∣)2\hat{\mathbf{x}}_{\text{LSRE}}
=
\arg\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
\right)^2
进一步可化简为：
x^LSRE=arg⁡min⁡x∑i∈A(d~i2di2+di2d~i2)\hat{\mathbf{x}}_{\text{LSRE}}
=
\arg\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
忽略常数项后，这就是 Wang 2019 非协作 LSRE 的关键形式；卡片中也明确给出 Eq. (13) 为：
∑i(d~i2di2+di2d~i2)\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
并说明展开时丢掉常数项 −2-2。

4.3 展开
令：
ti=d~idit_i=\frac{\tilde d_i}{d_i}
因为 d~i>0\tilde d_i>0、di>0d_i>0，所以 ti>0t_i>0。
两类相对误差为：
d~i−didi=ti−1\frac{\tilde d_i-d_i}{d_i}
=
t_i-1
d~i−did~i=1−1ti\frac{\tilde d_i-d_i}{\tilde d_i}
=
1-\frac{1}{t_i}
LSRE 原始平方形式为：
(∣ti−1∣+∣1−1ti∣)2\left(
\left|t_i-1\right|
+
\left|1-\frac{1}{t_i}\right|
\right)^2
由于 ti>0t_i>0，分两种情况：

情况 1：ti≥1t_i\ge 1
此时：
∣ti−1∣=ti−1|t_i-1|=t_i-1
∣1−1ti∣=1−1ti\left|1-\frac{1}{t_i}\right|
=
1-\frac{1}{t_i}
所以：
∣ti−1∣+∣1−1ti∣=ti−1+1−1ti=ti−1ti|t_i-1|
+
\left|1-\frac{1}{t_i}\right|
=
t_i-1+1-\frac{1}{t_i}
=
t_i-\frac{1}{t_i}
平方：
(ti−1ti)2=ti2+1ti2−2\left(
t_i-\frac{1}{t_i}
\right)^2
=
t_i^2+\frac{1}{t_i^2}-2

情况 2：0<ti<10<t_i<1
此时：
∣ti−1∣=1−ti|t_i-1|=1-t_i
∣1−1ti∣=1ti−1\left|1-\frac{1}{t_i}\right|
=
\frac{1}{t_i}-1
所以：
∣ti−1∣+∣1−1ti∣=1−ti+1ti−1=1ti−ti|t_i-1|
+
\left|1-\frac{1}{t_i}\right|
=
1-t_i+\frac{1}{t_i}-1
=
\frac{1}{t_i}-t_i
平方：
(1ti−ti)2=ti2+1ti2−2\left(
\frac{1}{t_i}-t_i
\right)^2
=
t_i^2+\frac{1}{t_i^2}-2

因此无论 ti≥1t_i\ge1 还是 0<ti<10<t_i<1，都有：
(∣ti−1∣+∣1−1ti∣)2=ti2+1ti2−2\left(
\left|t_i-1\right|
+
\left|1-\frac{1}{t_i}\right|
\right)^2
=
t_i^2+\frac{1}{t_i^2}-2
代回：
ti=d~idit_i=\frac{\tilde d_i}{d_i}
得到：
ti2=d~i2di2t_i^2=\frac{\tilde d_i^2}{d_i^2}
1ti2=di2d~i2\frac{1}{t_i^2}=\frac{d_i^2}{\tilde d_i^2}
所以：
(∣d~i−didi∣+∣d~i−did~i∣)2=d~i2di2+di2d~i2−2\left(
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
\right)^2
=
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-2
Shi 2020 的 unknown P0P_0 版本也给出了同样的展开逻辑：令 t=rdˉidit=\frac{r}{\bar d_i d_i}，则两个相对误差平方后得到 t2+1t2−2t^2+\frac{1}{t^2}-2，常数项 −2-2 被丢弃。

4.4 常数项处理
LSRE 每条边展开后都有：
−2-2
如果共有 KK 条 RSS 测量边，则总常数项为：
−2K-2K
目标函数：
∑i=1K(d~i2di2+di2d~i2−2)\sum_{i=1}^{K}
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-2
\right)
等价于：
∑i=1K(d~i2di2+di2d~i2)−2K\sum_{i=1}^{K}
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
-2K
由于 −2K-2K 与优化变量无关，不影响最优解：
arg⁡min⁡x[F(x)−2K]=arg⁡min⁡xF(x)\arg\min_{\mathbf{x}}
\left[
F(\mathbf{x})-2K
\right]
=
\arg\min_{\mathbf{x}}
F(\mathbf{x})
因此可以丢掉常数项，得到最终 LSRE 目标：
min⁡x∑i(d~i2di2+di2d~i2)\boxed{
\min_{\mathbf{x}}
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
}
Wang 2019 和 Shi 2020 的卡片都明确说明，展开中的常数项 −2-2 不影响 argmin，因此被省略。 

4.5 LSRE 的直观形状
令：
t=d~dt=\frac{\tilde d}{d}
LSRE 单边目标忽略常数后是：
ϕ(t)=t2+1t2\phi(t)=t^2+\frac{1}{t^2}
它在：
t=1t=1
时取得最小值：
ϕ(1)=2\phi(1)=2
如果考虑原始带常数形式：
ϕ0(t)=t2+1t2−2\phi_0(t)=t^2+\frac{1}{t^2}-2
则：
ϕ0(1)=0\phi_0(1)=0
当 t>1t>1 或 t<1t<1 时，目标都会增大。
【综合推断】这说明 LSRE 的目标是在推动 d~i/di\tilde d_i/d_i 接近 1，也就是让反演距离与模型距离在比例上接近，而不是只让绝对差值接近。

4.6 LSRE 与普通 LS 的并列对比
准则单边误差目标倾向适合误差模型LS(d~i−di)2(\tilde d_i-d_i)^2最小化绝对距离差加性误差WLSwi(d~i−di)2w_i(\tilde d_i-d_i)^2加权绝对距离差异方差加性近似LARE(\left\frac{\tilde d_i-d_i}{\tilde d_i}\right+\leftLSREd~i2di2+di2d~i2\frac{\tilde d_i^2}{d_i^2}+\frac{d_i^2}{\tilde d_i^2}最小化平方化比例偏差乘性误差 + SDP 友好

5. LSRE 与乘性 RSS 模型的关系
5.1 从 RSS 到 LSRE 的完整链条
本项目第一版已知 P0,β,d0P_0,\beta,d_0。非协作 RSS 模型：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
距离反演：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
乘性模型：
d~i=diεi\tilde d_i=d_i\varepsilon_i
相对误差：
d~i−didi=εi−1\frac{\tilde d_i-d_i}{d_i}
=
\varepsilon_i-1
d~i−did~i=1−1εi\frac{\tilde d_i-d_i}{\tilde d_i}
=
1-\frac{1}{\varepsilon_i}
LSRE：
min⁡x∑i(d~i2di2+di2d~i2)\min_{\mathbf{x}}
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
这就是本项目主线中最关键的一段。

5.2 为什么 LSRE 没有直接用 RSS 残差
RSS 残差是：
Pi−P0+10βlog⁡10did0P_i-P_0+10\beta\log_{10}\frac{d_i}{d_0}
这是 dB 域加性误差形式，对应 ML。
LSRE 则先把 RSS 转成：
d~i\tilde d_i
再使用：
d~i=diεi\tilde d_i=d_i\varepsilon_i
构造相对误差。
【综合推断】LSRE 不是简单地改写 ML，而是换了误差建模视角：从 dB 域加性高斯残差转向距离域乘性比例残差。

5.3 为什么不简单用 ∑(εi−1)2\sum(\varepsilon_i-1)^2
理论上：
εi=d~idi\varepsilon_i=\frac{\tilde d_i}{d_i}
因此：
(εi−1)2=(d~i−didi)2(\varepsilon_i-1)^2
=
\left(
\frac{\tilde d_i-d_i}{d_i}
\right)^2
这只对应 relative-to-true 一项。
LSRE 同时使用：
d~i2di2\frac{\tilde d_i^2}{d_i^2}
和：
di2d~i2\frac{d_i^2}{\tilde d_i^2}
也就是同时考虑：
εi2\varepsilon_i^2
和：
1εi2\frac{1}{\varepsilon_i^2}
【综合推断】这样做的好处是对 d~i>di\tilde d_i>d_i 和 d~i<di\tilde d_i<d_i 的情况都更对称，不只偏向一种归一化方式。

5.4 协作场景中的同一模型
协作场景并不改变 LSRE 的本质，只是把边从 source-anchor 扩展到：
ESA∪ESS\mathcal{E}_{SA}\cup\mathcal{E}_{SS}
对任意测量边 ee：
d~e=deεe\tilde d_e=d_e\varepsilon_e
LSRE 统一写成：
min⁡X∑e∈E(d~e2de2+de2d~e2)\min_{\mathbf{X}}
\sum_{e\in\mathcal{E}}
\left(
\frac{\tilde d_e^2}{d_e^2}
+
\frac{d_e^2}{\tilde d_e^2}
\right)
其中：
de={∥xj−ai∥,e=(i,j)∈ESA∥xi−xj∥,e=(i,j)∈ESSd_e=
\begin{cases}
\|\mathbf{x}_j-\mathbf{a}_i\|, & e=(i,j)\in\mathcal{E}_{SA}\\
\|\mathbf{x}_i-\mathbf{x}_j\|, & e=(i,j)\in\mathcal{E}_{SS}
\end{cases}
Wang 2019 本身就是非协作与协作同时展开的主线文献，并且其卡片明确说明“乘性模型 → 相对误差准则 → SDP”是完整技术链条。

6. LSRE 与 ML 的关系
6.1 ML 的出发点
ML 从 dB 域高斯噪声出发：
ni=Pi−P0+10βlog⁡10did0n_i=P_i-P_0+10\beta\log_{10}\frac{d_i}{d_0}
若：
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\text{dB}}^2)
则 ML 目标为：
min⁡x∑i(Pi−P0+10βlog⁡10did0)2\min_{\mathbf{x}}
\sum_i
\left(
P_i-P_0+10\beta\log_{10}\frac{d_i}{d_0}
\right)^2
这是 dB 域的加性高斯残差平方。

6.2 LSRE 的出发点
LSRE 从距离域乘性误差出发：
d~i=diεi\tilde d_i=d_i\varepsilon_i
其中：
εi=10−ni10β\varepsilon_i=10^{-\frac{n_i}{10\beta}}
然后构造：
min⁡x∑i(d~i2di2+di2d~i2)\min_{\mathbf{x}}
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
因此：

ML 直接拟合 dB 域 RSS 残差；

LSRE 拟合距离域比例残差。

6.3 小噪声下的近似关系
令：
ti=d~idit_i=\frac{\tilde d_i}{d_i}
由乘性模型：
ti=εi=10−ni10βt_i=\varepsilon_i=10^{-\frac{n_i}{10\beta}}
取自然对数：
ln⁡ti=−ln⁡1010βni\ln t_i
=
-\frac{\ln 10}{10\beta}n_i
当噪声较小时，设：
ti=1+δit_i=1+\delta_i
其中 ∣δi∣|\delta_i| 很小。
LSRE 带常数的单项为：
ti2+1ti2−2t_i^2+\frac{1}{t_i^2}-2
对 ti=1+δit_i=1+\delta_i 做小量展开：
ti2≈1+2δi+δi2t_i^2\approx 1+2\delta_i+\delta_i^2
1ti2=(1+δi)−2≈1−2δi+3δi2\frac{1}{t_i^2}
=
(1+\delta_i)^{-2}
\approx
1-2\delta_i+3\delta_i^2
所以：
ti2+1ti2−2≈4δi2t_i^2+\frac{1}{t_i^2}-2
\approx
4\delta_i^2
而：
δi=ti−1≈ln⁡ti\delta_i=t_i-1\approx \ln t_i
因此：
ti2+1ti2−2≈4(ln⁡ti)2t_i^2+\frac{1}{t_i^2}-2
\approx
4(\ln t_i)^2
又：
ln⁡ti=−ln⁡1010βni\ln t_i
=
-\frac{\ln 10}{10\beta}n_i
所以：
ti2+1ti2−2≈4(ln⁡1010β)2ni2t_i^2+\frac{1}{t_i^2}-2
\approx
4
\left(
\frac{\ln 10}{10\beta}
\right)^2
n_i^2
这说明在小噪声条件下，LSRE 与 dB 域 ML 残差平方具有近似一致性，只差一个常数比例因子。
【综合推断】这就是 LSRE 与 ML 的关键关系：LSRE 不是随意构造的准则，它在乘性模型下自然出现，并且在小噪声条件下与 ML 残差平方有近似对应；在较大噪声下，它避免了简单 Taylor 线性化对高阶信息的丢失。

6.4 与传统 Taylor 近似路线的区别
传统路线常做：
10x≈1+(ln⁡10)x10^x\approx1+(\ln10)x
然后得到距离域加性近似：
d~i≈di+ηi\tilde d_i\approx d_i+\eta_i
再做 LS 或 WLS。
LSRE 路线则保留比例结构：
d~i=diεi\tilde d_i=d_i\varepsilon_i
然后直接构造：
ti2+1ti2t_i^2+\frac{1}{t_i^2}
【综合推断】两者最大的区别不是是否用了指数变换，而是指数变换后如何看待误差：传统路线把它近似成加性误差；LSRE 路线把它保留为乘性误差。

6.5 文献关系
Wang 2019 是本项目主线来源，卡片明确说其目标是解决 log-normal shadowing 下传统线性近似 / 绝对误差类方法在噪声较大时精度恶化的问题，并采用“乘性模型 → LSRE → SDR/SDP”的完整路线。
Shi 2020 虽然研究 unknown P0P_0，但也给出了 LSRE 相对误差准则和展开式，可作为本项目理解 LSRE 代数结构的补充；不过它的 rr、dˉi\bar d_i、复合变量是 unknown P0P_0 场景特有，不能原封不动进入第一版主线。
Ding 2022、Tomic 2015 等文献更多是传统 ML/LS/Taylor/SDP 或 SOCP 路线，不提供完整 LARE 到 LSRE 的主线推导；Ding 卡片还明确指出该文没有系统讨论 relative-to-measured、relative-to-true、LARE、LSRE 理论来源或两种相对误差同时考虑。

7. 为什么 LSRE 适合 SDP 松弛
7.1 LSRE 展开后的结构
LSRE 目标：
∑i(d~i2di2+di2d~i2)\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
其中：
d~i\tilde d_i
是已知测量量，而：
di2=∥x−ai∥2d_i^2=\|\mathbf{x}-\mathbf{a}_i\|^2
是关于位置的二次函数。
令：
ui=di2u_i=d_i^2
则目标变成：
∑i(d~i2ui+uid~i2)\sum_i
\left(
\frac{\tilde d_i^2}{u_i}
+
\frac{u_i}{\tilde d_i^2}
\right)
其中：
uid~i2\frac{u_i}{\tilde d_i^2}
是关于 uiu_i 的线性项，因为 d~i2\tilde d_i^2 是常数。
难点在：
d~i2ui\frac{\tilde d_i^2}{u_i}
这是倒数项。

7.2 倒数项可以用 Schur 补处理
如果引入辅助变量：
vi≥1uiv_i\ge \frac{1}{u_i}
那么：
d~i2ui≤d~i2vi\frac{\tilde d_i^2}{u_i}
\le
\tilde d_i^2 v_i
约束：
vi≥1uiv_i\ge \frac{1}{u_i}
等价于：
uivi≥1,ui>0u_i v_i\ge1,\quad u_i>0
可以用 Schur 补写成 LMI：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
于是目标可近似 / 松弛为：
∑i(d~i2vi+uid~i2)\sum_i
\left(
\tilde d_i^2 v_i
+
\frac{u_i}{\tilde d_i^2}
\right)
这已经是线性目标加 LMI 约束的形式，适合 SDP。
【综合推断】这就是 LSRE 比 LARE 更适合 SDP 的重要原因：LSRE 展开后自然出现 uiu_i 和 1/ui1/u_i，可以用 Schur 补表达倒数关系；LARE 的绝对值分式形式则更难直接松弛。

7.3 距离平方可以用矩阵提升处理
非协作中：
ui=di2=∥x−ai∥2u_i=d_i^2=\|\mathbf{x}-\mathbf{a}_i\|^2
展开：
ui=xTx−2aiTx+∥ai∥2u_i
=
\mathbf{x}^T\mathbf{x}
-
2\mathbf{a}_i^T\mathbf{x}
+
\|\mathbf{a}_i\|^2
引入：
X=xxTX=\mathbf{x}\mathbf{x}^T
则：
ui=tr⁡(X)−2aiTx+∥ai∥2u_i
=
\operatorname{tr}(X)
-
2\mathbf{a}_i^T\mathbf{x}
+
\|\mathbf{a}_i\|^2
精确关系：
X=xxTX=\mathbf{x}\mathbf{x}^T
是非凸的。SDR 会放松为：
[XxxT1]⪰0\begin{bmatrix}
X & \mathbf{x}\\
\mathbf{x}^T & 1
\end{bmatrix}
\succeq 0
具体矩阵提升、rank 约束和 SDR 放到第 05 章。

7.4 协作中同样适用
协作中每条边的距离平方也是二次型：
source-anchor：
uijSA=∥xj−ai∥2u_{ij}^{SA}
=
\|\mathbf{x}_j-\mathbf{a}_i\|^2
source-source：
uijSS=∥xi−xj∥2u_{ij}^{SS}
=
\|\mathbf{x}_i-\mathbf{x}_j\|^2
通过构造全局位置矩阵：
X=[x1,…,xN]\mathbf{X}=[\mathbf{x}_1,\dots,\mathbf{x}_N]
以及增广矩阵：
Z\mathbf{Z}
可以把所有距离平方写成 Z\mathbf{Z} 的线性函数。Wang 2019 卡片中列出协作时的增广矩阵变量 Z∈SN+2\mathbf{Z}\in\mathbb{S}^{N+2}，并说明其用于协作 LSRE-SDP。
【综合推断】非协作与协作 LSRE-SDP 的目标形式一致，差别主要在距离平方 ueu_e 的表达方式：非协作是单个位置变量的二次型，协作是多个未知节点组成的全局二次型。

7.5 LSRE 到 SDP 的抽象流程
本章只给抽象流程：
d~e=deεe\tilde d_e=d_e\varepsilon_e
min⁡∑e(d~e2de2+de2d~e2)\min
\sum_e
\left(
\frac{\tilde d_e^2}{d_e^2}
+
\frac{d_e^2}{\tilde d_e^2}
\right)
令：
ue=de2u_e=d_e^2
得到：
min⁡∑e(d~e2ue+ued~e2)\min
\sum_e
\left(
\frac{\tilde d_e^2}{u_e}
+
\frac{u_e}{\tilde d_e^2}
\right)
引入：
ve≥1uev_e\ge \frac{1}{u_e}
得到松弛目标：
min⁡∑e(d~e2ve+ued~e2)\min
\sum_e
\left(
\tilde d_e^2 v_e
+
\frac{u_e}{\tilde d_e^2}
\right)
配合：
[ve11ue]⪰0\begin{bmatrix}
v_e & 1\\
1 & u_e
\end{bmatrix}
\succeq0
以及距离平方的矩阵提升约束，最终进入 SDP。
第 05 章将详细讲：

为什么 ue=de2u_e=d_e^2 会导致非凸；

如何用 Z=zzTZ=zz^T 或增广 Gram 矩阵表示；

rank-one 约束为什么要松弛；

Schur 补如何表达倒数项；

CVX 中如何写 LMI。

8. 本章在毕业设计中的作用
8.1 理论作用
本章是毕业论文“为什么选择相对误差准则”的核心依据。
它可以支撑以下论述：

RSS 反演距离满足乘性误差模型；

乘性误差下绝对误差会受距离尺度影响；

相对误差能消除尺度影响；

LARE 同时考虑 relative-to-measured 和 relative-to-true；

LSRE 是 LARE 的平方化与可优化化版本；

LSRE 展开后适合 SDP 松弛。

8.2 与前后章节的递进关系
与第 02 章的关系
第 02 章得到：
d~i=diεi\tilde d_i=d_i\varepsilon_i
本章回答：

既然是乘性误差，应该用什么误差准则？

答案是：
相对误差准则\text{相对误差准则}

与第 03 章的关系
第 03 章说明：
传统 LS/LLS/WLS/SDP/SOCP 多基于绝对误差或 Taylor 近似\text{传统 LS/LLS/WLS/SDP/SOCP 多基于绝对误差或 Taylor 近似}
本章回答：

为什么这些传统路线还不够？

答案是：
它们未充分利用乘性误差结构\text{它们未充分利用乘性误差结构}

与第 05 章的关系
本章得到 LSRE 目标：
∑i(d~i2di2+di2d~i2)\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
第 05 章将回答：

这个目标如何变成 SDP？

与第 06、07 章的关系
第 06 章会把本章 LSRE 目标具体化为非协作 RSS-LSRE-SDP。
第 07 章会把同一目标扩展到协作 RSS-LSRE-SDP。

8.3 可进入项目实现文档的内容
本章中可直接进入实现文档的内容包括：

计算 RSS 反演距离：

d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}

构造 LSRE 单边目标：

d~i2ui+uid~i2\frac{\tilde d_i^2}{u_i}
+
\frac{u_i}{\tilde d_i^2}

引入：

ui=di2u_i=d_i^2

引入倒数辅助变量：

vi≥1uiv_i\ge \frac{1}{u_i}

用 LMI 表示：

[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0

最终目标写成：

min⁡∑i(d~i2vi+uid~i2)\min
\sum_i
\left(
\tilde d_i^2v_i+\frac{u_i}{\tilde d_i^2}
\right)
具体 CVX 变量和矩阵提升放到第 05、06、07 章。

8.4 暂不进入实现但保留为论文材料的内容
以下内容保留为理论说明或拓展材料：

LARE 的完整统计来源；

relative-to-measured 与 relative-to-true 的对称性讨论；

LSRE 与 ML 的小噪声近似关系；

unknown P0P_0 下 Shi 2020 的 r,dˉi,g,y,Zr,\bar d_i,g,y,Z 复合变量推导；

secure localization / attack sparsity 与 LSRE 结合；

NLOS 下鲁棒相对误差准则。

9. 待核对问题
9.1 LARE 和 LSRE 名称是否严格统一
LARE 通常指 least absolute relative error，LSRE 指 least squared relative error。Wang 2019 卡片明确使用相对误差估计与 LSRE-SDP；Shi 2020 虽然不一定完整使用 LARE 术语，但其 Eq. (5) 形式本质是两个绝对相对误差之和再平方。 
处理意见： 本项目统一写：
LARE：绝对相对误差和\text{LARE：绝对相对误差和}
LSRE：平方化后的相对误差准则\text{LSRE：平方化后的相对误差准则}

9.2 relative-to-measured 与 relative-to-true 的顺序
不同材料可能先写相对真值，再写相对测量值。
处理意见： 本知识库统一为：
relative-to-measured=∣d~i−did~i∣\text{relative-to-measured}
=
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
relative-to-true=∣d~i−didi∣\text{relative-to-true}
=
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
写作时说明二者顺序不影响目标函数。

9.3 常数项到底是 −2-2 还是 −2K-2K
单条边展开常数项为：
−2-2
总共有 KK 条边时总常数项为：
−2K-2K
处理意见： 算法推导中写单条边为 −2-2，总目标中写“常数项 −2K-2K 被省略”。

9.4 d~i\tilde d_i 是否包含 d0d_0
Wang 2019 中若设 d0=1 md_0=1\text{ m}，可能写成：
d~i=10P0−Pi10β\tilde d_i=10^{\frac{P_0-P_i}{10\beta}}
本项目知识库保留一般形式：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
处理意见： 论文公式保留 d0d_0，仿真中设 d0=1d_0=1。

9.5 di=0d_i=0 的分母问题
LSRE 中有：
1di2\frac{1}{d_i^2}
如果未知节点与锚节点重合，则 di=0d_i=0，理论上会出现奇异。
处理意见： 仿真中通常节点连续随机生成，精确重合概率为 0；代码中仍应设置最小距离保护 dmin⁡d_{\min}，并避免锚点与目标重合。

9.6 LSRE 是否一定优于 ML
不能绝对说 LSRE 一定优于 ML。ML 在模型假设完全正确、全局最优可求时有统计优势；但 ML 非凸、依赖初始化，且实际求解困难。
处理意见： 应写成：“LSRE 在乘性误差建模和凸松弛实现上具有优势，尤其适合本项目的 MATLAB/CVX 主线；不声称它在所有条件下严格优于全局 ML。”

9.7 LSRE 是否等同于 WLS
不等同。WLS 是对绝对误差平方加权：
∑iwi(d~i−di)2\sum_i w_i(\tilde d_i-d_i)^2
LSRE 是比例误差平方化：
∑i(d~i2di2+di2d~i2)\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
处理意见： WLS 放在传统方法章节，LSRE 放在主线相对误差章节。

9.8 Shi 2020 是否进入第一版主线
Shi 2020 是 unknown P0P_0 场景，使用 r=10P0/(10β)r=10^{P_0/(10\beta)}、dˉi=10Pi/(10β)\bar d_i=10^{P_i/(10\beta)} 等复合变量，其 LSRE 结构可借鉴，但第一版不能照搬。
处理意见： 第 04 章可引用其 LSRE 展开思想；第 08 章再单独写 unknown P0P_0 拓展。

9.9 Ding 2022 是否能作为 LSRE 来源
Ding 2022 主要是 ML/Taylor/SDP 路线，卡片明确指出其没有系统讨论 relative-to-measured、relative-to-true、LARE、LSRE 理论来源或同时考虑两种相对误差。
处理意见： Ding 只作为传统 ML-SDP / Taylor-SDP 参考，不作为本章主理论来源。

9.10 第 05 章应承接什么
第 05 章不再重复“为什么相对误差合理”，而应从本章最后得到的形式出发：
min⁡∑i(d~i2ui+uid~i2)\min
\sum_i
\left(
\frac{\tilde d_i^2}{u_i}
+
\frac{u_i}{\tilde d_i^2}
\right)
重点讲：

ui=di2u_i=d_i^2 如何表示；

1/ui1/u_i 如何用 Schur 补；

X=xxTX=\mathbf{x}\mathbf{x}^T 或 Z=zzTZ=zz^T 如何提升；

rank 约束为什么放松；

CVX 中如何表达 SDP。

---




---


Pasted text.txtDocument我已经写完了前四章，现在开始写第五章，启动最大思考强度和最长输出长度Show moreShow less

---


我会把“第五章”按你前面设定的知识库章节来写，也就是 05_SDP_SDR_Schur补与CVX求解.md。这一章会只讲优化工具链，不提前展开非协作/协作 LSRE 主算法。

---


我已经确认第五章的要求：它是“优化工具章”，核心要把非凸定位问题如何通过矩阵提升、去 rank、Schur 补和 CVX 变成可求的 SDP 讲清楚，而不是开始写具体 LSRE-SDP 算法细节。

---


下面开始生成第五章知识库章节。

05_SDP_SDR_Schur补与CVX求解
0. 本章定位
本章是整个知识库中的“优化工具层”。前面章节已经说明了 RSS 定位为什么会从 dB 域路径损耗模型走向距离反演、乘性误差和相对误差准则；后续第 06、07 章会分别展开非协作 LSRE-SDP 与协作 LSRE-SDP。本章只回答一个问题：

当定位目标函数已经变成非凸形式以后，为什么可以通过矩阵提升、半定松弛、Schur 补和 CVX，把它转化为一个可以数值求解的凸优化问题？

也就是说，本章不再推导 RSS 模型，不展开完整 LSRE 目标，不写具体非协作/协作算法流程，而是抽象出后面所有 SDP 类算法共同使用的工具链。你前面给定的第五章目标也明确要求“独立讲优化工具，不和具体算法混在一起”，主题包括非凸定位问题、矩阵提升、Z=zzTZ=zz^T、rank 约束、semidefinite relaxation、Schur 补、LMI、SDP、SOCP、CVX、SeDuMi/SDPT3、复杂度和数值稳定性。

1. 定位问题为什么会变成非凸优化
1.1 人话解释
RSS 定位的原始目标是：根据一组 RSS 测量，反推出未知节点的位置。问题看起来很直接，但困难在于 RSS 和距离之间不是线性关系，而是对数关系；距离和坐标之间又是欧氏范数关系。因此，未知位置 x\mathbf{x} 不是简单地以一次项出现在目标函数里，而是藏在：
log⁡10∥x−ai∥,∥x−ai∥,∥x−ai∥2,1∥x−ai∥2\log_{10}\|\mathbf{x}-\mathbf{a}_i\|,
\quad
\|\mathbf{x}-\mathbf{a}_i\|,
\quad
\|\mathbf{x}-\mathbf{a}_i\|^2,
\quad
\frac{1}{\|\mathbf{x}-\mathbf{a}_i\|^2}
这些非线性表达式中。
如果是协作定位，未知节点之间也会产生 RSS 测量。此时距离项会变成：
∥xj−xk∥或∥xj−xk∥2\|\mathbf{x}_j-\mathbf{x}_k\|
\quad \text{或} \quad
\|\mathbf{x}_j-\mathbf{x}_k\|^2
这会把多个未知节点的位置耦合在一起。非协作场景中，一个目标节点可以单独估计；协作场景中，多个目标节点必须联合估计，非凸性和维度都会明显增加。
Wang 2019 的 LSRE-SDP 主线中，RSS 模型先被转换成乘性测量模型，然后引入相对误差目标；文献卡片明确指出，该论文给出了“乘性模型 → 相对误差准则 → 非凸目标 → 辅助变量/Schur补 → SDP凸松弛 → 非协作到协作扩展”的完整链条。
1.2 数学表达
以非协作 RSS 定位为例，未知源节点位置为：
x∈R2\mathbf{x}\in\mathbb{R}^2
锚节点位置为：
ai∈R2\mathbf{a}_i\in\mathbb{R}^2
真实距离为：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
原始 ML 类目标中常出现：
min⁡x∑i(Pi−P0+10βlog⁡10di)2\min_{\mathbf{x}}
\sum_i
\left(
P_i-P_0+10\beta\log_{10}d_i
\right)^2
这里的非凸来源是：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
和：
log⁡10di\log_{10}d_i
相对误差/LSRE 路线中，通常会进一步把距离平方记为：
ui=di2=∥x−ai∥2u_i=d_i^2=\|\mathbf{x}-\mathbf{a}_i\|^2
由于 LSRE 展开后会出现正反两个比例项，目标中会出现类似：
uid~i2+d~i21ui\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2\frac{1}{u_i}
其中 d~i\tilde d_i 是由 RSS 反演得到的距离观测量。第一个项只要 uiu_i 能表示成线性矩阵形式就比较好处理；第二个项含有 1ui\frac{1}{u_i}，需要进一步用 Schur 补和 LMI 处理。
1.3 文献共同结论
几类文献虽然目标函数不同，但共同面对的是同一个核心障碍：定位变量通过距离、平方距离、对数距离或倒数距离进入目标函数，从而导致非凸。

Ouyang 2010 的 RSS-SDP 路线通过相对比值型残差和 SDP 处理 RSS 定位中的非凸问题，卡片总结其主线价值是支撑“RSS 乘性误差 → 相对比值残差 → SDR/SDP → MATLAB/CVX 实现”。

Wang 2019 在相对误差准则下将非凸 LSRE 目标转为 SDP，是本项目最直接的主线依据。

Biswas 等距离测量定位论文虽然不是 RSS 文献，但提供了“协作定位 + SDP/SDR 建模 + 通信半径实验”的背景框架，即给定部分 sensor-sensor 与 sensor-anchor 距离并通过 SDP 松弛估计未知节点位置。

Li 2023 的 mixed SDP-SOCP 文献说明，在未知发射功率协作 RSS 定位中也会通过 SDR 和 SOCP 把复杂 ML 近似问题转成凸问题；但它不是本项目 LSRE 主线，只适合作为拓展和对比。

1.4 对毕业设计的作用
【综合推断】本项目论文中可以把非凸性分成三层来写：

模型层非凸：RSS 路径损耗模型含有 log⁡10∥⋅∥\log_{10}\|\cdot\|。

几何层非凸：未知坐标通过欧氏距离和平方距离进入目标函数。

相对误差层非凸：LSRE 展开后出现 uu 和 1/u1/u 两类项。

这样写的好处是：读者能理解为什么不是直接用普通最小二乘就能解决问题，也能自然过渡到后面的 SDP/SDR。

2. 矩阵提升的基本思想
2.1 人话解释
矩阵提升的核心思想是：

把原来关于坐标的二次表达式，改写成关于一个矩阵变量的线性表达式。

原来的困难是距离平方：
∥x−ai∥2=xTx−2aiTx+aiTai\|\mathbf{x}-\mathbf{a}_i\|^2
=
\mathbf{x}^T\mathbf{x}
-2\mathbf{a}_i^T\mathbf{x}
+\mathbf{a}_i^T\mathbf{a}_i
这里既有一次项 x\mathbf{x}，又有二次项 xTx\mathbf{x}^T\mathbf{x}。如果直接对 x\mathbf{x} 优化，二次项会带来非凸约束或非线性目标。
矩阵提升做的事情是：新建一个更大的矩阵，把 x\mathbf{x} 和 xTx\mathbf{x}^T\mathbf{x} 都放进去。这样距离平方可以写成：
qiTZqi\mathbf{q}_i^T Z \mathbf{q}_i
其中 qi\mathbf{q}_i 是由锚点坐标和选择向量构造出来的常量向量，ZZ 是优化变量。只要 qi\mathbf{q}_i 是常量，qiTZqi\mathbf{q}_i^T Z \mathbf{q}_i 对 ZZ 就是线性的。
这就是 SDP 能接住定位问题的关键。
2.2 非协作场景中的提升矩阵
对单个未知节点 x∈R2\mathbf{x}\in\mathbb{R}^2，可以引入：
y=xTxy=\mathbf{x}^T\mathbf{x}
构造提升矩阵：
Z=[I2xxTy]Z=
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & y
\end{bmatrix}
如果精确满足：
y=xTxy=\mathbf{x}^T\mathbf{x}
那么：
Z=[I2xT][I2x]Z=
\begin{bmatrix}
I_2\\
\mathbf{x}^T
\end{bmatrix}
\begin{bmatrix}
I_2 & \mathbf{x}
\end{bmatrix}
对于锚点 ai\mathbf{a}_i，定义：
qi=[ai−1]\mathbf{q}_i=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}
则：
qiTZqi=[ai−1]T[I2xxTy][ai−1]\mathbf{q}_i^T Z \mathbf{q}_i
=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}^T
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & y
\end{bmatrix}
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}
展开得：
aiTai−2aiTx+y\mathbf{a}_i^T\mathbf{a}_i
-2\mathbf{a}_i^T\mathbf{x}
+y
若 y=xTxy=\mathbf{x}^T\mathbf{x}，则：
qiTZqi=∥ai−x∥2\mathbf{q}_i^T Z \mathbf{q}_i
=
\|\mathbf{a}_i-\mathbf{x}\|^2
因此，可以把平方距离变量写成：
ui=qiTZqiu_i=\mathbf{q}_i^T Z \mathbf{q}_i
Ouyang 2010 卡片中也出现了类似 LMI：
[I2xxTz]⪰0\begin{bmatrix}
I_2 & x\\
x^T & z
\end{bmatrix}\succeq 0
并给出了 CVX 表达形式。
2.3 协作场景中的提升矩阵
协作定位中有多个未知节点：
x1,x2,…,xN\mathbf{x}_1,\mathbf{x}_2,\dots,\mathbf{x}_N
把所有未知节点组成矩阵：
X=[x1,x2,…,xN]∈R2×NX=
[\mathbf{x}_1,\mathbf{x}_2,\dots,\mathbf{x}_N]
\in\mathbb{R}^{2\times N}
再引入 Gram 矩阵：
Y=XTX∈RN×NY=X^T X\in\mathbb{R}^{N\times N}
构造协作提升矩阵：
Z=[I2XXTY]Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
如果精确满足：
Y=XTXY=X^T X
那么这个矩阵包含了所有未知节点坐标和所有节点之间的内积信息。
对于 source-anchor 边，设第 jj 个未知节点与第 ii 个锚节点有测量边，定义：
qijA=[ai−ej]\mathbf{q}_{ij}^{A}
=
\begin{bmatrix}
\mathbf{a}_i\\
-\mathbf{e}_j
\end{bmatrix}
其中 ej\mathbf{e}_j 是第 jj 个标准基向量。则：
(qijA)TZqijA=∥ai−xj∥2(\mathbf{q}_{ij}^{A})^T
Z
\mathbf{q}_{ij}^{A}
=
\|\mathbf{a}_i-\mathbf{x}_j\|^2
对于 source-source 边，设第 ii 个未知节点与第 jj 个未知节点之间有测量边，定义：
qijB=[02ei−ej]\mathbf{q}_{ij}^{B}
=
\begin{bmatrix}
\mathbf{0}_2\\
\mathbf{e}_i-\mathbf{e}_j
\end{bmatrix}
则：
(qijB)TZqijB=∥xi−xj∥2(\mathbf{q}_{ij}^{B})^T
Z
\mathbf{q}_{ij}^{B}
=
\|\mathbf{x}_i-\mathbf{x}_j\|^2
你已有文献卡片中已经整理出这类协作提升表达：source-anchor 边和 source-source 边都可以通过同一个提升矩阵 QQ 或 ZZ 写成二次型。
2.4 文献共同结论
不同文献使用的符号不完全一致，有的写 ZZ，有的写 QQ，有的把位置矩阵记作 XX，有的把 Gram 矩阵记作 YY。但本质相同：
坐标二次项⟹提升矩阵中的线性二次型\text{坐标二次项}
\quad \Longrightarrow \quad
\text{提升矩阵中的线性二次型}
Biswas 的距离测量 SDP 框架中也采用：
Z=[YXTXId]⪰0Z=
\begin{bmatrix}
Y & X^T\\
X & I_d
\end{bmatrix}
\succeq 0
这种形式，本质上同样是用提升矩阵表达节点间距离。
2.5 对毕业设计的作用
【综合推断】本项目建议统一采用下面的符号习惯：

非协作：使用 Z∈S3Z\in\mathbb{S}^3；

协作：使用 Z∈SN+2Z\in\mathbb{S}^{N+2}；

左上角固定为 I2I_2；

坐标估计从 Z(1:2,3:end)Z(1:2,3:end) 中恢复；

所有距离平方统一写成：

uk=qkTZqku_k=\mathbf{q}_k^T Z\mathbf{q}_k
这样第 06 章和第 07 章可以复用同一套表达。

3. rank 约束与半定松弛
3.1 原始等价关系
矩阵提升如果要完全等价于原始定位问题，就必须保证提升矩阵确实来自某个真实坐标矩阵。
非协作时：
Z=[I2xxTy]Z=
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & y
\end{bmatrix}
精确条件是：
y=xTxy=\mathbf{x}^T\mathbf{x}
这也可以通过 Schur 补写成：
Z⪰0且y−xTx=0Z\succeq 0
\quad \text{且} \quad
y-\mathbf{x}^T\mathbf{x}=0
协作时：
Z=[I2XXTY]Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
精确条件是：
Y=XTXY=X^TX
等价地说，提升矩阵应当是由二维坐标生成的，因此它的秩应当不超过 2：
rank⁡(Z)=2\operatorname{rank}(Z)=2
或者至少满足对应的低秩结构。
3.2 rank 约束为什么非凸
rank 约束是 SDP 松弛中最关键、也最麻烦的部分。它的问题在于：
rank⁡(Z)=2\operatorname{rank}(Z)=2
不是凸约束。
举一个直观解释：两个 rank 为 2 的矩阵，它们的平均值不一定仍然 rank 为 2。因此，满足固定 rank 的矩阵集合不是凸集。凸优化要求可行域是凸集，否则 CVX 这类工具无法直接按凸问题求全局最优。
所以原始精确问题可以理解为：
min⁡Z目标函数s.t.Z⪰0Z1:2,1:2=I2rank⁡(Z)=2其他线性约束\begin{aligned}
\min_Z \quad & \text{目标函数}\\
\text{s.t.}\quad
& Z\succeq 0\\
& Z_{1:2,1:2}=I_2\\
& \operatorname{rank}(Z)=2\\
& \text{其他线性约束}
\end{aligned}
其中唯一破坏凸性的核心就是：
rank⁡(Z)=2\operatorname{rank}(Z)=2
3.3 丢掉 rank 约束的意义
半定松弛 SDR 的核心动作是：
rank⁡(Z)=2⟹删除该约束\operatorname{rank}(Z)=2
\quad \Longrightarrow \quad
\text{删除该约束}
得到：
min⁡Z凸目标函数s.t.Z⪰0Z1:2,1:2=I2线性等式/不等式约束LMI 约束\begin{aligned}
\min_Z \quad & \text{凸目标函数}\\
\text{s.t.}\quad
& Z\succeq 0\\
& Z_{1:2,1:2}=I_2\\
& \text{线性等式/不等式约束}\\
& \text{LMI 约束}
\end{aligned}
这就是半定松弛：
Semidefinite Relaxation, SDR\text{Semidefinite Relaxation, SDR}
松弛之后的可行域更大。原问题的可行解仍然是松弛问题的可行解，但松弛问题还允许一些不完全对应真实二维坐标的矩阵解。因此，松弛问题的最优值通常是原问题最优值的下界或近似结果。
3.4 松弛是否一定精确
不一定。
如果 SDP 解恰好满足：
rank⁡(Z)=2\operatorname{rank}(Z)=2
或者近似满足低秩结构，那么可以认为松弛比较紧，坐标恢复可靠。
如果 SDP 解 rank 较高，则表示求解器找到的是一个“更高维空间中的松弛解”。此时直接从矩阵块中提取坐标仍然可以作为估计，但可能引入松弛误差。Biswas 距离测量 SDP 文献卡片也指出，普通 SDP 解可能出现高于物理空间维度的秩，直接投影可能产生误差，因此有正则化降秩和梯度下降 refinement 等后处理思路。
3.5 对毕业设计的作用
【综合推断】本项目第一版不建议引入复杂的 rank recovery、随机化或 refinement。原因是：

Wang 2019 主线算法本身没有把随机化恢复作为核心步骤；

本项目重点是相对误差准则与 LSRE-SDP，而不是研究 SDP 后处理；

直接从 ZZ 的坐标块提取位置，已经足够支撑第一版仿真实验；

但论文中需要诚实说明：SDR 放松 rank 约束后，理论上可能存在松弛不紧的问题。

建议在论文中写成：

本文采用半定松弛方法去除非凸秩约束，将原始非凸定位问题转化为可由 CVX 求解的 SDP。若松弛解近似满足低秩结构，则可直接从提升矩阵中恢复未知节点坐标；若松弛不紧，则可能产生一定的恢复误差，这是 SDP 类定位方法的共同局限之一。

4. Schur 补与倒数约束
4.1 倒数项从哪里来
LSRE 的关键特点是同时考虑相对测量值误差和相对真实值误差。经过平方化和展开后，常见形式会包含：
uid~i2+d~i2ui\frac{u_i}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{u_i}
其中：
ui=di2u_i=d_i^2
d~i\tilde d_i
是由 RSS 反演得到的距离测量值。
第一项：
uid~i2\frac{u_i}{\tilde d_i^2}
因为 d~i\tilde d_i 是已知常量，所以它对 uiu_i 是线性的。
第二项：
d~i2ui\frac{\tilde d_i^2}{u_i}
含有变量倒数：
1ui\frac{1}{u_i}
这不能直接写进 CVX，至少不能以普通除法形式写成：

```
dtilde(i)^2 / u(i)
```

因为这会违反 DCP 规则，也容易造成数值不稳定。
因此需要引入辅助变量：
vi≥1uiv_i \geq \frac{1}{u_i}
然后把目标替换成：
uid~i2+d~i2vi\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
由于 d~i2>0\tilde d_i^2>0，优化时会倾向于让 viv_i 尽可能小，所以在最优解处通常有：
vi=1uiv_i=\frac{1}{u_i}
【综合推断】这就是 LSRE-SDP 中 viv_i 的真正作用：不是新的物理量，而是为了把倒数项转成 LMI 的优化辅助变量。
4.2 Schur 补基本形式
Schur 补提供了一个重要等价关系。
对于：
u>0u>0
约束：
v≥1uv\geq \frac{1}{u}
等价于：
uv≥1uv\geq 1
这仍然是双线性约束，不能直接写进凸优化。但它可以写成一个 2×22\times 2 半正定矩阵：
[v11u]⪰0\begin{bmatrix}
v & 1\\
1 & u
\end{bmatrix}
\succeq 0
根据 Schur 补，如果 u>0u>0，则：
[v11u]⪰0⟺v−1u≥0\begin{bmatrix}
v & 1\\
1 & u
\end{bmatrix}
\succeq 0
\quad \Longleftrightarrow \quad
v-\frac{1}{u}\geq 0
即：
v≥1uv\geq \frac{1}{u}
这就是 LSRE-SDP 中处理倒数项的核心 LMI。
你已有项目架构文档中，非协作 LSRE-SDP 的数学公式已经写成：
[vi,1;1,ui]⪰0[v_i,1;1,u_i]\succeq0
协作 LSRE-SDP 中 AT 边和 TT 边也都使用同样形式的 2×22\times 2 LMI。
4.3 LMI 表示
对每条测量边 kk，统一写：
uk=qkTZqku_k=\mathbf{q}_k^T Z\mathbf{q}_k
[vk11uk]⪰0\begin{bmatrix}
v_k & 1\\
1 & u_k
\end{bmatrix}
\succeq 0
目标函数写成：
min⁡∑k=1K(ukd~k2+d~k2vk)\min
\sum_{k=1}^K
\left(
\frac{u_k}{\tilde d_k^2}
+
\tilde d_k^2v_k
\right)
其中：

KK：有效 RSS 测量边数量；

d~k\tilde d_k：第 kk 条边的 RSS 反演距离；

uku_k：第 kk 条边的估计平方距离；

vkv_k：第 kk 条边对应的倒数松弛变量；

ZZ：提升矩阵。

4.4 在 CVX 中如何表达
CVX 中不能直接写：

```
v(k) >= inv_pos(u(k))
```

虽然 inv_pos 在某些情况下可用，但为了和 SDP-LSRE 推导一致，也为了明确体现 Schur 补，建议写成 LMI：

```
[v(k), 1; 1, u(k)] == semidefinite(2);
```

完整片段可写成：

```
cvx_begin sdp    variable Z(n+2,n+2) symmetric    variables u(K) v(K)    minimize( sum( u ./ (dtilde.^2) + (dtilde.^2) .* v ) )    subject to        Z == semidefinite(n+2);        Z(1:2,1:2) == eye(2);        for k = 1:K            u(k) == q(:,k)' * Z * q(:,k);            [v(k), 1; 1, u(k)] == semidefinite(2);        endcvx_end
```

注意：这里的 q(:,k)' * Z * q(:,k) 是合法的，因为 q(:,k) 是常量，ZZ 是变量，所以整体对 ZZ 是 affine 表达式。Ouyang 卡片也明确提醒：CVX 中 LMI 约束需要确保表达式是 affine；当 gg 为常量、ZZ 为变量时，gTZgg^T Z g 是 affine，可写。
4.5 对毕业设计的作用
【综合推断】Schur 补是本项目算法推导中最容易被老师追问的地方。建议论文里不要只写“由 Schur 补可得”，而要至少解释三件事：

LSRE 展开后为什么会出现 1/ui1/u_i；

为什么不能直接在 CVX 里写 1/ui1/u_i；

为什么：

[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
等价于：
vi≥1uiv_i\geq \frac{1}{u_i}
这样写可以显著增强算法章节的可读性。

5. SDP 与 SOCP 的区别
5.1 人话解释
SDP 和 SOCP 都是凸优化问题，但它们能表达的约束范围不同。
SOCP 主要处理“二阶锥约束”，典型形式是：
∥a∥2≤b\|\mathbf{a}\|_2 \leq b
也就是范数不超过某个标量。
SDP 主要处理“矩阵半正定约束”，典型形式是：
Z⪰0Z\succeq 0
也就是一个对称矩阵的所有特征值非负。
直观理解：

SOCP 更轻量，通常计算更快；

SDP 表达能力更强，能处理更一般的矩阵提升和 LMI；

很多 SOCP 约束可以写成 SDP，但不是所有 SDP 都能简单写成 SOCP。

5.2 SOCP 常见形式
SOCP 的基本约束是：
∥Ax+b∥2≤cTx+d\|\mathbf{A}\mathbf{x}+\mathbf{b}\|_2
\leq
\mathbf{c}^T\mathbf{x}+d
在定位问题中，常见形式包括：
∥x−ai∥≤ri\|\mathbf{x}-\mathbf{a}_i\|
\leq r_i
或：
∥[2xy−1]∥2≤y+1\left\|
\begin{bmatrix}
2\mathbf{x}\\
y-1
\end{bmatrix}
\right\|_2
\leq
y+1
用于表达：
y≥∥x∥2y\geq \|\mathbf{x}\|^2
5.3 SDP 常见形式
SDP 的基本约束是：
F0+∑ixiFi⪰0F_0+\sum_i x_iF_i\succeq 0
在定位问题中，常见形式包括：
[I2xxTy]⪰0\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & y
\end{bmatrix}
\succeq 0
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
Z⪰0Z\succeq 0
5.4 文献差异
Tomic 2015 文献路线中，非协作部分有 SOCP，协作部分有 SDP；其卡片总结认为，该文提供了完整的非协作 SOCP 和协作 SDP 凸松弛框架，可被本项目的相对误差准则复用。
Li 2023 采用 mixed SDP-SOCP，适合处理未知发射功率协作定位，但它的目标函数和本项目 LSRE 主线不同，因此作为拓展或 baseline，而不直接混入主线。
Ouyang 2010 与 Wang 2019 更适合作为本项目 SDP 主线来源，因为它们都与 RSS、相对比值/相对误差、SDP 松弛关系更紧密。 
5.5 对毕业设计的作用
【综合推断】本项目第一版建议这样处理 SDP/SOCP 的关系：

主方法：LSRE-SDP；

基线方法：LS / LLS / Ouyang-SDP；

可选基线或综述材料：Tomic-SOCP、mixed SDP-SOCP；

论文中说明 SOCP 是凸松弛路线的重要分支，但本项目核心实现优先放在 SDP，因为 Wang 2019 LSRE 主线就是 SDP 形式。

6. CVX 求解流程
6.1 人话解释
CVX 的作用不是“自动发明算法”，而是让我们用接近数学公式的方式描述凸优化问题，然后由底层求解器求解。
本项目中，CVX 主要负责：

定义 SDP 变量；

定义目标函数；

添加线性等式约束；

添加半正定约束；

调用 SDPT3 或 SeDuMi 求解；

返回 ZZ、uu、vv、状态码和目标值。

你的项目架构文档中已经规划了 MATLAB R2023a + CVX，并使用 SDPT3 作为 SDP 求解器；求解器模块包括非协作 LSRE-SDP 和协作 LSRE-SDP。
6.2 输入准备
在进入 CVX 前，需要先准备：

锚节点坐标：

A=[a1,…,aM]∈R2×MA=[\mathbf{a}_1,\dots,\mathbf{a}_M]\in\mathbb{R}^{2\times M}

目标节点数量：

NN

RSS 测量：

PkP_k

反演距离：

d~k=d010P0−Pk10β\tilde d_k
=
d_0 10^{\frac{P_0-P_k}{10\beta}}
若 d0=1d_0=1，可以简写为：
d~k=10P0−Pk10β\tilde d_k
=
10^{\frac{P_0-P_k}{10\beta}}

每条边对应的常量向量：

qk\mathbf{q}_k

有效边数量：

KK
6.3 变量定义
非协作单目标时：
Z∈S3Z\in\mathbb{S}^3
u∈RKu\in\mathbb{R}^K
v∈RKv\in\mathbb{R}^K
协作多目标时：
Z∈SN+2Z\in\mathbb{S}^{N+2}
u∈RKu\in\mathbb{R}^K
v∈RKv\in\mathbb{R}^K
其中 KK 是所有有效 source-anchor 与 source-source 测量边的总数。
6.4 目标函数
统一形式：
min⁡∑k=1K(ukd~k2+d~k2vk)\min
\sum_{k=1}^K
\left(
\frac{u_k}{\tilde d_k^2}
+
\tilde d_k^2v_k
\right)
CVX 中：

```
minimize( sum( u ./ (dtilde.^2) + (dtilde.^2) .* v ) )
```

这里需要保证 dtilde 是常量数组，不是 CVX 变量。
6.5 约束
共同约束：
Z⪰0Z\succeq 0
Z1:2,1:2=I2Z_{1:2,1:2}=I_2
每条边：
uk=qkTZqku_k=\mathbf{q}_k^T Z\mathbf{q}_k
[vk11uk]⪰0\begin{bmatrix}
v_k & 1\\
1 & u_k
\end{bmatrix}
\succeq 0
CVX 中：

```
Z == semidefinite(n+2);Z(1:2,1:2) == eye(2);for k = 1:K    u(k) == q(:,k)' * Z * q(:,k);    [v(k), 1; 1, u(k)] == semidefinite(2);end
```

Ouyang 卡片中也建议 CVX 中优先使用 == semidefinite(...)，而不是含义可能不够清晰的 >= 0。
6.6 求解器选择
CVX 常见求解器包括：

SDPT3；

SeDuMi。

文献卡片中，Ouyang 路线提到论文仿真用 SeDuMi，也提到 SDPT3。
项目架构文档中当前技术栈写的是 MATLAB R2023a + CVX，并以 SDPT3 作为 SDP 求解器。
【综合推断】本项目第一版建议默认使用 SDPT3，因为它已经出现在当前项目架构中；如果 SDPT3 数值失败，再尝试 SeDuMi 作为备用求解器。
6.7 解的恢复
非协作时，如果：
Z=[I2xxTy]Z=
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & y
\end{bmatrix}
则位置估计可以取：
x^=Z(1:2,3)\hat{\mathbf{x}}=Z(1:2,3)
协作时，如果：
Z=[I2XXTY]Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
则所有未知节点位置估计为：
X^=Z(1:2,3:N+2)\hat X=Z(1:2,3:N+2)
也就是：

```
X_est = Z(1:2, 3:end);
```

你已有卡片中也整理出协作仿真中可直接取 ZZ 中对应位置作为源节点估计坐标；若矩阵不是秩 2，可能存在松弛误差，但实验结果显示这种提取方式有效。
6.8 CVX 状态检查
CVX 求解后应检查：

```
cvx_statuscvx_optval
```

常见状态包括：

Solved

Inaccurate/Solved

Infeasible

Failed

Unbounded

【综合推断】本项目实现中建议：

Solved：正常使用结果；

Inaccurate/Solved：保留结果，但标记为近似可靠；

Infeasible：检查边数、图连通性、RSS 是否异常；

Failed：重试求解器或跳过该 Monte Carlo 样本；

Unbounded：通常说明约束缺失或模型写错。

7. 数值稳定性问题
7.1 RSS 反演距离的极端值
RSS 反演距离为：
d~=d010P0−P10β\tilde d =
d_0 10^{\frac{P_0-P}{10\beta}}
如果 RSS 噪声很大，d~\tilde d 可能极小或极大。由于目标中有：
ud~2和d~2v\frac{u}{\tilde d^2}
\quad \text{和} \quad
\tilde d^2 v
极端 d~\tilde d 会导致目标函数系数尺度差异很大，进而造成数值不稳定。
【综合推断】实现时应加入：
d~←max⁡(d~,dmin⁡)\tilde d \leftarrow \max(\tilde d,d_{\min})
其中：
dmin⁡>0d_{\min}>0
防止距离为 0 或接近 0。
7.2 uku_k 的非负性
理论上：
uk=dk2≥0u_k=d_k^2\geq 0
LMI：
[vk11uk]⪰0\begin{bmatrix}
v_k & 1\\
1 & u_k
\end{bmatrix}
\succeq 0
已经隐含 uk≥0u_k\geq 0 和 vk≥0v_k\geq 0。但为了数值稳定，可以显式添加：
uk≥ϵu_k\geq \epsilon
其中 ϵ\epsilon 是很小的正数。
Ouyang 卡片中也提到，LMI 通常隐含非负，但代码中可显式加 t >= 0 提升稳定性。
7.3 节点重合或距离过近
如果随机部署时未知节点和锚节点非常接近，或者两个未知节点几乎重合，则：
dij≈0d_{ij}\approx 0
原始 RSS 模型中的：
log⁡10dij\log_{10}d_{ij}
会出现奇异或极大负值。Tomic/Li 等卡片中也把 dijd_{ij} 接近 0 的问题列入待核对或实现风险。
【综合推断】仿真网络生成时应设置最小节点间距，或者在 RSS 生成时使用：
dij←max⁡(dij,dmin⁡)d_{ij}\leftarrow \max(d_{ij},d_{\min})
7.4 图连通性不足
非协作定位至少需要足够数量的锚点测量。二维场景中，一般至少需要 3 个不共线锚节点才能稳定定位。
协作定位中，即使某个未知节点没有足够锚点边，也可能通过 source-source 边间接被定位。但如果整个测量图断开，某些未知节点所在连通分量没有锚点约束，则绝对位置不可辨识。
【综合推断】实现中应在进入 CVX 前检查：

每个目标节点是否有有效测量边；

协作图是否至少锚点可达；

source-source 边是否形成孤立分量；

有效边数量 KK 是否为 0；

RSS 矩阵是否存在 NaN。

7.5 CVX 语法稳定性
建议使用：

```
cvx_begin sdp
```

而不是普通：

```
cvx_begin
```

并用：

```
Z == semidefinite(n+2);
```

表达半正定约束。
原因是 CVX 中 >= 0 在不同上下文下可能被理解为逐元素不等式或 LMI；虽然在 SDP 模式下 CVX 能识别某些矩阵不等式，但为了减少歧义，建议显式使用 semidefinite。Tomic 卡片的待核对项也提醒，严格上应使用 == semidefinite(...) 而非简单 >= 0。
7.6 变量尺度问题
如果定位区域是 100m×100m100m\times100m，平方距离可达到：
10410^4
如果 RSS 反演距离再因噪声放大，目标函数中的系数可能跨越多个数量级。CVX/SDPT3 对尺度比较敏感。
【综合推断】本项目可采用以下稳定策略：

仿真区域不要过大；

距离单位统一使用 m；

若网络尺寸很大，可将坐标归一化到 [0,1][0,1] 或 [0,10][0,10]；

目标函数中避免同时出现极大和极小权重；

对异常 RSS 样本设置边界或跳过。

7.7 求解失败处理
建议每次 CVX 调用返回结构体：

```
result.status = cvx_status;result.optval = cvx_optval;result.runtime = runtime;result.valid = strcmp(cvx_status, 'Solved') || strcmp(cvx_status, 'Inaccurate/Solved');
```

如果求解失败：

```
result.valid = false;result.target_pos_est = NaN(2,N);
```

项目架构文档中也已经规划了 CVX 不可用时返回 cvx_unavailable 状态，以及对输入、边、RSS、模型参数进行过滤和验证。

8. 与非协作/协作 LSRE-SDP 的连接
8.1 本章与第 06 章的连接
第 06 章将处理非协作 RSS-LSRE-SDP。它会把本章工具具体化为：

只有 source-anchor 边；

每个未知节点独立求解；

每个目标节点对应一个 3×33\times3 SDP；

对每个锚点构造：

qi=[ai−1]\mathbf{q}_i=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}

距离平方：

ui=qiTZqiu_i=\mathbf{q}_i^T Z\mathbf{q}_i

Schur 补：

[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0

位置恢复：

x^=Z(1:2,3)\hat{\mathbf{x}}=Z(1:2,3)
项目架构文档中，非协作 LSRE-SDP 已经规划为逐目标独立 CVX 求解，计算 d~=d010(P0−RSS)/(10β)\tilde d=d_0 10^{(P_0-RSS)/(10\beta)}，并从 3×33\times3 SDP 的 Z(1:2,3)Z(1:2,3) 中提取位置估计。
8.2 本章与第 07 章的连接
第 07 章将处理协作 RSS-LSRE-SDP。它会把本章工具扩展为：

同时包含 source-anchor 边和 source-source 边；

所有未知节点联合求解；

使用一个 (N+2)×(N+2)(N+2)\times(N+2) 的全局 SDP；

对 AT 边：

qijA=[ai−ej]\mathbf{q}_{ij}^{A}
=
\begin{bmatrix}
\mathbf{a}_i\\
-\mathbf{e}_j
\end{bmatrix}

对 TT 边：

qijB=[02ei−ej]\mathbf{q}_{ij}^{B}
=
\begin{bmatrix}
\mathbf{0}_2\\
\mathbf{e}_i-\mathbf{e}_j
\end{bmatrix}

距离平方统一写成：

uk=qkTZqku_k=\mathbf{q}_k^T Z\mathbf{q}_k

位置恢复：

X^=Z(1:2,3:end)\hat X=Z(1:2,3:end)
项目架构文档中，协作 LSRE-SDP 已经采用 AT 约束、TT 约束、2×22\times2 Schur LMI 和 Z(1:2,1:2)=I2Z(1:2,1:2)=I_2 的形式，且 ZZ 大小为 (2+Nt)×(2+Nt)(2+N_t)\times(2+N_t)。
8.3 非协作与协作的工具差异
项目非协作 LSRE-SDP协作 LSRE-SDP未知节点数量每次一个多个联合测量边source-anchorsource-anchor + source-source提升矩阵3×33\times3(N+2)×(N+2)(N+2)\times(N+2)距离表达[ai;−1]TZ[ai;−1][\mathbf{a}_i;-1]^TZ[\mathbf{a}_i;-1]AT 与 TT 两类 qTZq\mathbf{q}^TZ\mathbf{q}Schur LMI每条锚边一个 2×22\times2 LMI每条 AT/TT 边一个 2×22\times2 LMI求解方式可逐目标循环全局联合求解计算量较小随未知节点和边数增加明显变大位置恢复Z(1:2,3)Z(1:2,3)Z(1:2,3:end)Z(1:2,3:end)
8.4 本章不做的事情
本章不进入以下内容：

不重新推 RSS 路径损耗模型；

不重新讲乘性误差来源；

不完整推 LARE/LSRE；

不写非协作最终问题；

不写协作最终问题；

不写实验结果；

不比较 RMSE 曲线；

不讨论 unknown P0P_0 的完整求解。

这些内容分别放在第 02、04、06、07、08、09 章中。

9. 后续可进入项目实现文档的内容
9.1 可直接转成代码规范的内容

所有 SDP solver 文件统一输入：

```
netmeascfg
```

所有 RSS 反演统一调用：

```
dtilde = d0 * 10.^((P0 - rss) ./ (10 * beta));
```

所有 LSRE-SDP 目标统一写成：

```
sum( u ./ (dtilde.^2) + (dtilde.^2) .* v )
```

所有 Schur 补统一写成：

```
[v(k), 1; 1, u(k)] == semidefinite(2);
```

所有大矩阵半正定约束统一写成：

```
Z == semidefinite(n + 2);Z(1:2,1:2) == eye(2);
```

所有位置恢复统一写成：

```
X_est = Z(1:2, 3:end);
```

非协作时：

```
x_est = Z(1:2, 3);
```

9.2 可进入代码注释的解释
可以在 solver 文件头部写：

```
% LSRE-SDP uses semidefinite relaxation.% The squared distance u_k is represented as q_k' * Z * q_k.% The reciprocal term 1/u_k is relaxed with Schur complement:% [v_k, 1; 1, u_k] >= 0.% Rank constraint is dropped to obtain a convex SDP.
```

9.3 可进入测试模块的检查项
建议测试：

ZZ 是否对称；

Z(1:2,1:2)Z(1:2,1:2) 是否接近 I2I_2；

uku_k 是否非负；

vkv_k 是否非负；

LMI 最小特征值是否不明显小于 0；

CVX 状态是否为 Solved；

位置估计是否为有限值；

无效 RSS 是否已过滤；

有效边数量是否大于最小要求；

协作图是否存在孤立节点。

10. 暂不进入实现但保留为论文材料的内容
10.1 rank recovery 与随机化
SDP 松弛可能产生高秩解。理论上可以使用：

特征值分解；

随机化恢复；

低秩投影；

梯度下降 refinement；

正则化 SDP。

Biswas 文献中提到正则化和基于 SDP 初值的梯度下降后处理，可作为论文“相关工作”或“未来工作”，但不建议进入第一版实现。
10.2 分布式 SDP
大规模 WSN 中，集中式 SDP 计算量较高。可以考虑分布式 SDP、ADMM 或局部子图定位。
卡片中 Biswas 文献也提到主算法是集中式 SDP，分布式 SDP 可作为未来方向。
第一版不做，原因是：

本项目重点是 LSRE 准则；

MATLAB/CVX 更适合集中式仿真；

分布式优化会显著增加实现复杂度。

10.3 mixed SDP-SOCP
Li 2023 的 mixed SDP-SOCP 适合未知发射功率、多目标协作定位，可作为拓展方向，但其目标函数不是 LSRE/LARE 主线。
10.4 SOCP 基线
Tomic 2015 中的 SOCP 路线可以作为传统凸松弛基线或论文综述材料，但本项目第一版主方法仍以 LSRE-SDP 为核心。
10.5 精确复杂度公式
Wang 2019 卡片中已有关于 SDP-LSRE 复杂度、半定锥数量和运行时间的整理，例如 SDP-LSRE 的约束数量、半定锥维度以及 MATLAB + CVX 平均运行时间等。
【综合推断】论文中可以写定性复杂度：

SDP-LSRE 的计算复杂度随未知节点数和测量边数增加而快速上升，协作定位由于使用全局 (N+2)×(N+2)(N+2)\times(N+2) 提升矩阵，比逐节点非协作定位计算量更高。

如果要写精确复杂度公式，需要回到 Wang 2019 原文或清晰卡片核对。

11. 本章知识点之间的递进关系
本章逻辑链条如下：
RSS 定位非凸\text{RSS 定位非凸}
⇓\Downarrow
距离平方 d2=∥x−a∥2 难直接处理\text{距离平方 } d^2=\|\mathbf{x}-\mathbf{a}\|^2
\text{ 难直接处理}
⇓\Downarrow
引入提升矩阵 Z\text{引入提升矩阵 } Z
⇓\Downarrow
d2=qTZqd^2=\mathbf{q}^TZ\mathbf{q}
⇓\Downarrow
精确等价需要 rank⁡(Z)=2\text{精确等价需要 } \operatorname{rank}(Z)=2
⇓\Downarrow
rank 约束非凸，删除得到 SDR\text{rank 约束非凸，删除得到 SDR}
⇓\Downarrow
LSRE 中 1/u 用 Schur 补转为 LMI\text{LSRE 中 } 1/u \text{ 用 Schur 补转为 LMI}
⇓\Downarrow
得到 SDP\text{得到 SDP}
⇓\Downarrow
用 CVX + SDPT3/SeDuMi 求解\text{用 CVX + SDPT3/SeDuMi 求解}
⇓\Downarrow
从 Z 中恢复未知节点坐标\text{从 } Z \text{ 中恢复未知节点坐标}
这条链条正好连接第 04 章的 LSRE 准则和第 06/07 章的非协作、协作 LSRE-SDP 算法。

12. 待核对问题

Wang 2019 中非协作与协作 SDP 的最终编号和公式细节需要核对。
当前知识库可以使用已有卡片的结构，但最终论文写作时应回到原文确认 Eq. 编号、变量命名和约束编号。

ZZ、QQ、YY 的符号需要统一。
不同文献中提升矩阵符号不同。本项目建议统一使用 ZZ，但如果论文引用原文公式，需要保留原符号并说明映射关系。

协作场景中 ej\mathbf{e}_j 的维度需要核对。
你的卡片已经指出部分文献中标准基向量维度存在疑似符号问题，应在第 07 章进一步确认。

CVX 中 >= 0 和 semidefinite(...) 的写法需要统一。
为避免语义歧义，项目代码建议使用 == semidefinite(...)。

是否显式添加 uk≥ϵu_k\geq \epsilon 需要实验验证。
理论上 LMI 隐含 uk≥0u_k\geq0，但为了避免数值问题，可能需要加下界。

当 SDP 松弛不紧时如何处理。
第一版可以直接提取坐标，但论文中应说明这是潜在局限。是否加入低秩投影或 refinement，暂不进入第一版实现。

SDPT3 与 SeDuMi 的差异需要实际测试。
当前项目架构默认 SDPT3，但部分文献使用 SeDuMi；最终实验报告中应说明实际使用的 solver。

复杂度公式是否写入论文需要取舍。
如果写定性分析，不需要完整复杂度公式；如果写定量复杂度，需要核对 Wang 2019 表格中的变量数、约束数和半定锥维度。

SOCP 是否作为正式 baseline 实现待决定。
Tomic SOCP 可作为论文综述或对比方法，但若实现，会增加代码量和调试成本。

3D 扩展是否只写展望。
多篇文献称 3D 扩展 straightforward，但本项目第一版建议只实现 2D；3D 放入展望即可。

第五章完成。下一章建议进入：

```
06_非协作RSS_LSRE_SDP知识条目.md
```

---


进入06_非协作RSS_LSRE_SDP知识条目.mdShow moreShow less

---


我会继续按“知识库章节”写第 06 章。这一章会把第 05 章的 SDP 工具落到非协作单目标/逐目标 LSRE-SDP，但暂时不展开协作联合矩阵。

---


我现在把非协作 LSRE-SDP 拆成“问题定义 → RSS 反演 → LSRE 目标 → SDP 化 → CVX 伪代码 → 实验验证”的完整链条。重点会比前五章更偏算法施工级。

---


06_非协作RSS_LSRE_SDP知识条目
0. 本章定位
本章是项目主线算法的第一个落地章节：非协作 RSS-LSRE-SDP。
它要解决的问题是：

在不使用未知节点之间协作测量的情况下，单个未知节点仅依靠若干锚节点的 RSS 测量，如何通过相对误差准则和 SDP 松弛估计自己的二维位置？

本章对应整个知识链条中的这一段：
RSS模型→距离反演→乘性误差→LSRE目标→非凸问题→SDP松弛→CVX求解→位置恢复\text{RSS模型}
\rightarrow
\text{距离反演}
\rightarrow
\text{乘性误差}
\rightarrow
\text{LSRE目标}
\rightarrow
\text{非凸问题}
\rightarrow
\text{SDP松弛}
\rightarrow
\text{CVX求解}
\rightarrow
\text{位置恢复}
Wang 2019 是本章最核心来源：该文献被卡片标为 S 级，直接作为公式推导、算法设计、代码实现和实验对比母本，并且其问题设定明确包含非协作单源节点和协作多源节点两部分；其中非协作部分是本章重点。

1. 非协作定位问题定义
1.1 人话解释
非协作定位就是：每个未知节点只靠自己与锚节点之间的 RSS 测量来定位，不使用未知节点之间的互测信息。
在这个场景里：

锚节点位置已知；

未知节点位置待估；

RSS 测量只发生在“未知节点—锚节点”之间；

未知节点之间即使物理上可以通信，也不把 source-source RSS 用进本算法；

多个未知节点可以存在，但非协作算法通常对它们逐个独立求解。

因此，非协作 LSRE-SDP 的基本单元是：

一个未知节点 + 多个锚节点 + 多条 source-anchor RSS 测量边。

如果场景中有 NtN_t 个未知节点，那么非协作算法不是构造一个大联合 SDP，而是对每个未知节点分别求一个小 SDP。
项目架构中 solve_noncoop_lsre_sdp(net, meas, cfg) 也正是这样设计的：它适用于多目标，但采用“逐目标独立 CVX 求解”的方式，每个目标单独过滤有效锚点、计算 RSS 反演距离、求解 3×33\times3 SDP 并提取位置。
1.2 数学表达
设二维空间中有 MM 个锚节点：
ai=[ai,xai,y]∈R2,i=1,…,M\mathbf{a}_i=
\begin{bmatrix}
a_{i,x}\\
a_{i,y}
\end{bmatrix}
\in\mathbb{R}^2,
\quad i=1,\dots,M
未知节点位置为：
x=[xy]∈R2\mathbf{x}=
\begin{bmatrix}
x\\
y
\end{bmatrix}
\in\mathbb{R}^2
第 ii 个锚节点与未知节点之间的真实距离为：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
非协作测量边集合为：
A⊆{1,2,…,M}\mathcal{A}
\subseteq
\{1,2,\dots,M\}
其中 i∈Ai\in\mathcal{A} 表示未知节点和锚节点 ii 之间有有效 RSS 测量。
非协作定位目标就是：
x^=estimate({Pi,ai}i∈A,P0,β,d0)\hat{\mathbf{x}}
=
\text{estimate}(\{P_i,\mathbf{a}_i\}_{i\in\mathcal{A}}, P_0,\beta,d_0)
其中 PiP_i 是第 ii 条 source-anchor RSS 测量。
1.3 文献关系
Wang 2019 的问题设定中，非协作是单源节点定位，协作是多源节点联合定位；该文献同时假设 P0P_0、β\beta、d0d_0 已知，锚节点位置已知，噪声为 log-normal shadowing，对本项目第一版非常匹配。
Shi 2020 也有 LSRE-SDP，但它的核心是 unknown transmit power，即 P0P_0 未知，因此不直接作为本章主线；它可以作为第 08 章 unknown P0P_0 拓展方向。
Ouyang 2010 使用 RSS-SDP 和相对比值型残差，可作为传统 SDP 基线；但本章主线采用的是 Wang 2019 的 LSRE 思路，而不是 Ouyang 的 Chebyshev/max-ratio 形式。
1.4 对毕业设计的作用
本章是论文算法设计章节的核心之一。毕业论文中可以把它写成：

首先研究非协作场景，即未知节点仅利用与锚节点之间的 RSS 测量进行定位。基于 RSS 反演得到的乘性距离模型，构造最小二乘相对误差目标函数，并通过引入平方距离变量、倒数松弛变量和半正定提升矩阵，将原始非凸问题转化为 SDP，由 CVX 求解。

2. 测量边与距离定义
2.1 source-anchor 边
非协作定位中只有一种边：
source-anchor edge\text{source-anchor edge}
也就是未知节点与锚节点之间的边。
如果第 ii 个锚节点能接收到未知节点发来的 RSS，或者未知节点能获得与第 ii 个锚节点之间的 RSS 测量，则有：
i∈Ai\in\mathcal{A}
对应 RSS 测量为：
PiP_i
对应真实距离为：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
2.2 全连接与有限锚点可见
非协作场景可以分两种：
情况 1：全连接
未知节点和所有锚节点都有 RSS 测量：
A={1,2,…,M}\mathcal{A}=\{1,2,\dots,M\}
这种情况最简单，也常用于基础仿真实验。
情况 2：有限通信范围
未知节点只和一部分锚节点有测量：
A={i:∥x−ai∥≤R}\mathcal{A}
=
\{i:\|\mathbf{x}-\mathbf{a}_i\|\le R\}
其中 RR 是通信半径或可测量半径。
【综合推断】本项目第一版非协作实验可以先采用全连接，保证算法链条稳定；后续如果要和协作通信半径实验统一，也可以在非协作中加入 source-anchor 有限可见范围。
2.3 最少锚点数量
二维定位中，理论上至少需要 3 个非共线锚节点才能稳定确定一个未知点位置。
因此非协作 LSRE-SDP 在实现中应检查：
∣A∣≥3|\mathcal{A}|\ge 3
但仅有 3 个锚点还不够，还需要它们不能几乎共线。
【综合推断】实现中可以先检查有效锚点数量；锚点共线性可以作为数值稳定性检查或待扩展项。
项目架构中已经规定非协作 LSRE-SDP 对每个目标先过滤有效锚点，并要求有效锚点不少于 3 个。
2.4 多目标非协作时的边定义
如果有多个未知节点：
x1,…,xNt\mathbf{x}_1,\dots,\mathbf{x}_{N_t}
非协作算法对每个目标 jj 单独定义：
Aj\mathcal{A}_j
第 jj 个目标与锚点 ii 的距离为：
dij=∥xj−ai∥d_{ij}
=
\|\mathbf{x}_j-\mathbf{a}_i\|
第 jj 个目标对应的 RSS 测量为：
PijP_{ij}
非协作求解时对每个 jj 分别求：
x^j\hat{\mathbf{x}}_j
不会把不同目标之间的距离或 RSS 放入同一个优化问题。

3. RSS 反演距离
3.1 原始 RSS 模型
本项目非协作主线使用标准 log-normal shadowing RSS 模型：
Pi=P0−10βlog⁡10did0+ni,i∈AP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i,
\quad i\in\mathcal{A}
其中：
符号含义PiP_i第 ii 个锚节点对应的 RSS 测量，单位 dBmP0P_0参考距离 d0d_0 处的接收功率β\beta路径损耗指数 PLEd0d_0参考距离，通常取 1 mdid_i未知节点到第 ii 个锚节点的真实距离nin_idB 域阴影噪声
噪声模型：
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
Wang 2019 卡片中也明确记录：非协作模型为 Pi=P0−10βlog⁡10(di/d0)+niP_i=P_0-10\beta\log_{10}(d_i/d_0)+n_i，其中 nin_i 是 i.i.d. 零均值高斯阴影噪声。
3.2 从 RSS 到距离观测量
由：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
移项：
P0−Pi=10βlog⁡10did0−niP_0-P_i
=
10\beta\log_{10}\frac{d_i}{d_0}
-
n_i
两边除以 10β10\beta：
P0−Pi10β=log⁡10did0−ni10β\frac{P_0-P_i}{10\beta}
=
\log_{10}\frac{d_i}{d_0}
-
\frac{n_i}{10\beta}
以 10 为底取指数：
10P0−Pi10β=did0⋅10−ni10β10^{\frac{P_0-P_i}{10\beta}}
=
\frac{d_i}{d_0}
\cdot
10^{-\frac{n_i}{10\beta}}
因此定义 RSS 反演距离：
d~i=d010P0−Pi10β\tilde d_i
=
d_0
10^{\frac{P_0-P_i}{10\beta}}
则：
d~i=di⋅10−ni10β\tilde d_i
=
d_i
\cdot
10^{-\frac{n_i}{10\beta}}
定义乘性噪声：
εi=10−ni10β\varepsilon_i
=
10^{-\frac{n_i}{10\beta}}
得到：
d~i=diεi\tilde d_i=d_i\varepsilon_i
这就是非协作 LSRE-SDP 的测量基础。
3.3 人话解释
RSS 越弱，说明节点越远。用 P0P_0、β\beta、d0d_0 可以把 RSS 反推成一个“看起来像距离”的量 d~i\tilde d_i。
但这个 d~i\tilde d_i 不是普通的：
d~i=di+加性噪声\tilde d_i=d_i+\text{加性噪声}
而是：
d~i=di×乘性噪声\tilde d_i=d_i\times\text{乘性噪声}
这意味着误差大小会随距离尺度变化。
例如真实距离是 2 m 和 20 m 时，同样的 dB 噪声经过指数变换后，对距离的绝对误差影响并不一样。因此，用普通绝对误差：
(d~i−di)2(\tilde d_i-d_i)^2
并不完全适合这种模型；更合理的是比较比例误差，也就是相对误差。
3.4 实现表达
MATLAB 中建议统一写成：

```
d_tilde = cfg.model.d0 .* 10.^((cfg.model.P0 - rss_vec) ./ (10 * cfg.model.beta));
```

如果 d0=1d_0=1，公式简化为：

```
d_tilde = 10.^((P0 - rss_vec) ./ (10 * beta));
```

但代码中仍建议保留 d0，避免将来扩展时遗漏。
3.5 注意事项

P0P_0、β\beta、d0d_0 在本章中都视为已知。

β\beta 必须为正数。

d0d_0 必须为正数。

RSS 可能包含 NaN，需要先过滤。

d~i\tilde d_i 可能极小或极大，需要做数值保护。

如果 PiP_i 的单位和 P0P_0 不一致，距离反演会完全错误。

如果使用 path loss LiL_i 而不是 RSS PiP_i，公式符号需要转换，不能直接套用。

4. 非协作 LSRE 目标函数
4.1 从乘性模型到相对误差
由：
d~i=diεi\tilde d_i=d_i\varepsilon_i
可知误差天然是比例型的。因此定义两类相对误差：
相对真实距离的误差
ei(1)=d~i−didie_i^{(1)}
=
\frac{\tilde d_i-d_i}{d_i}
相对测量距离的误差
ei(2)=d~i−did~ie_i^{(2)}
=
\frac{\tilde d_i-d_i}{\tilde d_i}
两个分母分别代表：

did_i：模型真实距离，依赖待估位置；

d~i\tilde d_i：RSS 反演得到的距离观测量，已知。

【综合推断】同时保留这两种相对误差的好处是：避免只站在“真实值尺度”或“测量值尺度”一边评价误差，从而对乘性误差更对称。
Shi 2020 的卡片也记录了两类相对误差形式：一类以真实距离 did_i 为分母，另一类以 RSS 变换测量量为分母，并指出其与乘性模型天然匹配。
4.2 LARE 到 LSRE
绝对相对误差可以写成：
∣d~i−didi∣+∣d~i−did~i∣\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
如果直接最小化绝对值和，就是 LARE 类型问题。
但绝对值目标不方便后续 SDP 推导，因此 Wang 2019 路线采用 LSRE，也就是把相对误差和平方化：
min⁡x∑i∈A(∣d~i−didi∣+∣d~i−did~i∣)2\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
\right)^2
这就是非协作 LSRE 原始目标。
4.3 LSRE 展开
令：
ti=d~idit_i=\frac{\tilde d_i}{d_i}
由于距离为正，若 ti>0t_i>0，则：
(∣ti−1∣+∣1−1ti∣)2=ti2+1ti2−2\left(
|t_i-1|
+
\left|1-\frac{1}{t_i}\right|
\right)^2
=
t_i^2+\frac{1}{t_i^2}-2
代回：
ti2=d~i2di2t_i^2=
\frac{\tilde d_i^2}{d_i^2}
1ti2=di2d~i2\frac{1}{t_i^2}
=
\frac{d_i^2}{\tilde d_i^2}
所以：
(∣d~i−didi∣+∣d~i−did~i∣)2=d~i2di2+di2d~i2−2\left(
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
\right)^2
=
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-2
常数项 −2-2 不影响最小化，因此可以丢掉。
得到等价优化目标：
min⁡x∑i∈A(di2d~i2+d~i2di2)\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\frac{d_i^2}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{d_i^2}
\right)
4.4 引入平方距离后的目标
定义：
ui=di2u_i=d_i^2
则目标变成：
min⁡x∑i∈A(uid~i2+d~i2ui)\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\frac{u_i}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{u_i}
\right)
这就是后续 SDP 化的核心形式。
4.5 人话解释
这个目标函数在做两件事：
第一项：
uid~i2=di2d~i2\frac{u_i}{\tilde d_i^2}
=
\frac{d_i^2}{\tilde d_i^2}
要求“估计距离不要比 RSS 反演距离大太多”。
第二项：
d~i2ui=d~i2di2\frac{\tilde d_i^2}{u_i}
=
\frac{\tilde d_i^2}{d_i^2}
要求“估计距离不要比 RSS 反演距离小太多”。
它不是单边误差，而是同时惩罚估计距离相对测量距离的过大和过小。
【综合推断】这正是 LSRE 相比普通 LS 的优势：普通 LS 只看差值，LSRE 看比例偏差，更贴近 RSS 距离反演后的乘性误差。

5. 非凸性分析
5.1 原始非凸来源
目标函数为：
min⁡x∑i∈A(di2d~i2+d~i2di2)\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\frac{d_i^2}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{d_i^2}
\right)
其中：
di2=∥x−ai∥2d_i^2=\|\mathbf{x}-\mathbf{a}_i\|^2
非凸性主要来自两个地方。
5.2 第一类非凸：距离平方与位置变量
di2=∥x−ai∥2=xTx−2aiTx+aiTaid_i^2
=
\|\mathbf{x}-\mathbf{a}_i\|^2
=
\mathbf{x}^T\mathbf{x}
-
2\mathbf{a}_i^T\mathbf{x}
+
\mathbf{a}_i^T\mathbf{a}_i
这个表达本身是凸二次函数。
如果目标里只有：
∑idi2d~i2\sum_i \frac{d_i^2}{\tilde d_i^2}
那么这部分是凸的，因为 d~i2\tilde d_i^2 是正的常数。
5.3 第二类非凸：倒数距离项
真正麻烦的是：
d~i2di2\frac{\tilde d_i^2}{d_i^2}
也就是：
d~i2∥x−ai∥2\frac{\tilde d_i^2}{\|\mathbf{x}-\mathbf{a}_i\|^2}
这是变量二次函数的倒数，不是凸函数。
因此，不能直接把原始目标交给 CVX。
5.4 第三类非凸：精确矩阵提升中的 rank 约束
即使把：
di2d_i^2
写成提升矩阵形式，仍然需要保证提升矩阵对应真实二维坐标。这会引入隐含 rank 约束或等式：
z=xTxz=\mathbf{x}^T\mathbf{x}
这也是非凸的。
5.5 处理路线
非协作 LSRE-SDP 的处理路线是：
di2→uid_i^2
\rightarrow
u_i
1ui→vi\frac{1}{u_i}
\rightarrow
v_i
ui=∥x−ai∥2→ui=qiTZqiu_i=\|\mathbf{x}-\mathbf{a}_i\|^2
\rightarrow
u_i=\mathbf{q}_i^TZ\mathbf{q}_i
vi≥1ui→[vi11ui]⪰0v_i\ge \frac{1}{u_i}
\rightarrow
\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0
删除 rank 约束→SDP\text{删除 rank 约束}
\rightarrow
\text{SDP}

6. 辅助变量设计
6.1 uiu_i：平方距离变量
6.1.1 定义
定义：
ui=di2u_i=d_i^2
也就是：
ui=∥x−ai∥2u_i=\|\mathbf{x}-\mathbf{a}_i\|^2
6.1.2 作用
uiu_i 的作用是把 LSRE 目标中的距离平方单独拿出来，使目标写成：
uid~i2+d~i2ui\frac{u_i}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{u_i}
如果不引入 uiu_i，后面很难用 Schur 补处理：
1∥x−ai∥2\frac{1}{\|\mathbf{x}-\mathbf{a}_i\|^2}
6.1.3 约束
理论上：
ui=∥x−ai∥2u_i=\|\mathbf{x}-\mathbf{a}_i\|^2
后续通过提升矩阵写成：
ui=qiTZqiu_i=\mathbf{q}_i^TZ\mathbf{q}_i
6.1.4 实现注意
uiu_i 必须非负。由于：
ui=di2u_i=d_i^2
理论上一定有：
ui≥0u_i\ge0
Schur LMI 也会隐含这个条件，但实现中可加：
ui≥ϵu_i\ge \epsilon
避免除零或数值病态。

6.2 viv_i：倒数松弛变量
6.2.1 定义
由于目标中有：
d~i2ui\frac{\tilde d_i^2}{u_i}
引入辅助变量：
vi≥1uiv_i\ge \frac{1}{u_i}
于是：
d~i2ui\frac{\tilde d_i^2}{u_i}
可以替换为：
d~i2vi\tilde d_i^2 v_i
6.2.2 为什么是松弛
原本希望：
vi=1uiv_i=\frac{1}{u_i}
但等式形式很难直接凸化，因此改成不等式：
vi≥1uiv_i\ge \frac{1}{u_i}
由于目标函数中有：
d~i2vi\tilde d_i^2 v_i
并且：
d~i2>0\tilde d_i^2>0
优化器会倾向于让 viv_i 尽可能小。因此在最优解处，一般会逼近：
vi=1uiv_i=\frac{1}{u_i}
6.2.3 Schur 补 LMI
约束：
vi≥1uiv_i\ge \frac{1}{u_i}
等价写成：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0
前提是：
ui>0u_i>0
这就是非协作 LSRE-SDP 的核心 2×22\times2 LMI。
项目架构文档中 solve_noncoop_lsre_sdp 的数学公式也明确使用该约束：
[vi,1;1,ui]⪰0[v_i,1;1,u_i]\succeq0
并把它作为每个锚点测量边的 Schur 松弛。

6.3 ZZ 矩阵：半正定提升变量
6.3.1 为什么需要 ZZ
为了把：
ui=∥x−ai∥2u_i=\|\mathbf{x}-\mathbf{a}_i\|^2
写成关于优化变量的线性形式，引入提升矩阵 ZZ。
6.3.2 定义
非协作二维定位中：
Z=[I2xxTz]∈S3Z=
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & z
\end{bmatrix}
\in\mathbb{S}^3
其中：
z≈xTxz\approx \mathbf{x}^T\mathbf{x}
精确情况下：
z=xTxz=\mathbf{x}^T\mathbf{x}
6.3.3 锚点向量
对第 ii 个锚点定义：
qi=[ai−1]∈R3\mathbf{q}_i=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}
\in\mathbb{R}^3
即：
qi=[ai,xai,y−1]\mathbf{q}_i=
\begin{bmatrix}
a_{i,x}\\
a_{i,y}\\
-1
\end{bmatrix}
6.3.4 距离平方的矩阵表示
计算：
qiTZqi\mathbf{q}_i^TZ\mathbf{q}_i
代入 ZZ：
qiTZqi=[ai−1]T[I2xxTz][ai−1]\mathbf{q}_i^TZ\mathbf{q}_i
=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}^T
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & z
\end{bmatrix}
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}
展开：
=aiTai−2aiTx+z=
\mathbf{a}_i^T\mathbf{a}_i
-
2\mathbf{a}_i^T\mathbf{x}
+
z
如果：
z=xTxz=\mathbf{x}^T\mathbf{x}
则：
qiTZqi=aiTai−2aiTx+xTx=∥x−ai∥2\mathbf{q}_i^TZ\mathbf{q}_i
=
\mathbf{a}_i^T\mathbf{a}_i
-
2\mathbf{a}_i^T\mathbf{x}
+
\mathbf{x}^T\mathbf{x}
=
\|\mathbf{x}-\mathbf{a}_i\|^2
因此设置：
ui=qiTZqiu_i=\mathbf{q}_i^TZ\mathbf{q}_i
6.3.5 半正定约束
为了松弛：
z=xTxz=\mathbf{x}^T\mathbf{x}
采用：
Z⪰0Z\succeq0
并固定：
Z1:2,1:2=I2Z_{1:2,1:2}=I_2
由 Schur 补：
Z=[I2xxTz]⪰0Z=
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & z
\end{bmatrix}
\succeq0
意味着：
z−xTx≥0z-\mathbf{x}^T\mathbf{x}\ge0
即：
z≥xTxz\ge \mathbf{x}^T\mathbf{x}
这就是半定松弛。

7. SDP 松弛完整推导
7.1 原始 LSRE 问题
非协作 LSRE 原始问题：
min⁡x∑i∈A(di2d~i2+d~i2di2)\min_{\mathbf{x}}
\sum_{i\in\mathcal{A}}
\left(
\frac{d_i^2}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{d_i^2}
\right)
其中：
di2=∥x−ai∥2d_i^2=\|\mathbf{x}-\mathbf{a}_i\|^2
7.2 引入 uiu_i
令：
ui=di2u_i=d_i^2
得到：
min⁡x,ui∑i∈A(uid~i2+d~i2ui)\min_{\mathbf{x},u_i}
\sum_{i\in\mathcal{A}}
\left(
\frac{u_i}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{u_i}
\right)
约束：
ui=∥x−ai∥2u_i=\|\mathbf{x}-\mathbf{a}_i\|^2
7.3 引入 viv_i
令：
vi≥1uiv_i\ge \frac{1}{u_i}
目标变为：
min⁡x,ui,vi∑i∈A(uid~i2+d~i2vi)\min_{\mathbf{x},u_i,v_i}
\sum_{i\in\mathcal{A}}
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
\right)
约束：
vi≥1uiv_i\ge \frac{1}{u_i}
7.4 Schur 补处理 viv_i
将：
vi≥1uiv_i\ge \frac{1}{u_i}
写为：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0
这是凸 LMI。
7.5 引入 ZZ 处理 uiu_i
定义：
Z=[I2xxTz]⪰0Z=
\begin{bmatrix}
I_2 & \mathbf{x}\\
\mathbf{x}^T & z
\end{bmatrix}
\succeq0
qi=[ai−1]\mathbf{q}_i=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}
将：
ui=∥x−ai∥2u_i=\|\mathbf{x}-\mathbf{a}_i\|^2
松弛为：
ui=qiTZqiu_i=\mathbf{q}_i^TZ\mathbf{q}_i
并固定：
Z1:2,1:2=I2Z_{1:2,1:2}=I_2
7.6 得到凸 SDP
最终变量：
Z,{ui},{vi}Z,\{u_i\},\{v_i\}
最终目标：
min⁡∑i∈A(uid~i2+d~i2vi)\min
\sum_{i\in\mathcal{A}}
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
\right)
最终约束：
ui=qiTZqi,i∈Au_i=\mathbf{q}_i^TZ\mathbf{q}_i,
\quad i\in\mathcal{A}
[vi11ui]⪰0,i∈A\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0,
\quad i\in\mathcal{A}
Z1:2,1:2=I2Z_{1:2,1:2}=I_2
Z⪰0Z\succeq0
这就是非协作 RSS-LSRE-SDP。

8. 最终优化问题
8.1 统一数学形式
min⁡Z,{ui},{vi}∑i∈A(uid~i2+d~i2vi)s.t.ui=qiTZqi,i∈A[vi11ui]⪰0,i∈AZ1:2,1:2=I2Z⪰0\boxed{
\begin{aligned}
\min_{Z,\{u_i\},\{v_i\}}
\quad
&
\sum_{i\in\mathcal{A}}
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
\right)
\\
\text{s.t.}
\quad
&
u_i=
\mathbf{q}_i^TZ\mathbf{q}_i,
\quad i\in\mathcal{A}
\\
&
\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0,
\quad i\in\mathcal{A}
\\
&
Z_{1:2,1:2}=I_2
\\
&
Z\succeq0
\end{aligned}
}
其中：
qi=[ai−1]\mathbf{q}_i=
\begin{bmatrix}
\mathbf{a}_i\\
-1
\end{bmatrix}
d~i=d010P0−Pi10β\tilde d_i=
d_0
10^{\frac{P_0-P_i}{10\beta}}
8.2 变量说明
变量类型含义ZZ3×33\times3 半正定矩阵非协作提升矩阵uiu_i标量第 ii 条边的估计平方距离viv_i标量1/ui1/u_i 的松弛上界d~i\tilde d_i常量RSS 反演距离qi\mathbf{q}_i常量向量由锚点坐标构造的距离二次型向量
8.3 凸性说明
目标函数：
∑i(uid~i2+d~i2vi)\sum_i
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
\right)
对变量 ui,viu_i,v_i 是线性的，因为 d~i\tilde d_i 是常量。
约束：
ui=qiTZqiu_i=\mathbf{q}_i^TZ\mathbf{q}_i
对 ZZ 是仿射的，因为 qi\mathbf{q}_i 是常量。
约束：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0
是 LMI。
约束：
Z⪰0Z\succeq0
是半正定约束。
因此这是一个标准 SDP。
8.4 和第 05 章的关系
第 05 章讲的是通用工具：
矩阵提升+rank松弛+Schur补+CVX\text{矩阵提升}
+
\text{rank松弛}
+
\text{Schur补}
+
\text{CVX}
本章把这些工具具体化为非协作 RSS 定位问题：
di2→ui→qiTZqid_i^2
\rightarrow
u_i
\rightarrow
\mathbf{q}_i^TZ\mathbf{q}_i
1/ui→vi→[vi11ui]⪰01/u_i
\rightarrow
v_i
\rightarrow
\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}\succeq0

9. 从 SDP 解恢复位置
9.1 理想精确情况
如果 SDP 解为：
Z⋆=[I2x^x^Tz^]Z^\star=
\begin{bmatrix}
I_2 & \hat{\mathbf{x}}\\
\hat{\mathbf{x}}^T & \hat z
\end{bmatrix}
则位置估计直接取：
x^=Z1:2,3⋆\hat{\mathbf{x}}=
Z^\star_{1:2,3}
也就是 ZZ 的前两行第三列。
9.2 MATLAB 表达

```
x_est = Z(1:2, 3);
```

项目架构文档中也明确：非协作 LSRE-SDP 求解 3×33\times3 SDP 后，提取 Z(1:2,3)Z(1:2,3) 作为位置估计。
9.3 多目标非协作恢复
如果有多个目标节点，逐目标求解：

```
for j = 1:nTargets    Zj = solve_one_target(...);    target_pos_est(:,j) = Zj(1:2,3);end
```

输出：
X^=[x^1,…,x^Nt]∈R2×Nt\hat X=
[\hat{\mathbf{x}}_1,\dots,\hat{\mathbf{x}}_{N_t}]
\in\mathbb{R}^{2\times N_t}
9.4 松弛不紧时的问题
由于 SDR 删除了 rank 约束，Z⋆Z^\star 不一定严格满足：
z^=x^Tx^\hat z=\hat{\mathbf{x}}^T\hat{\mathbf{x}}
也就是说：
Z⋆Z^\star
可能不是由真实二维坐标精确生成的。
第一版实现仍然直接取：
Z1:2,3⋆Z^\star_{1:2,3}
作为估计。原因是：

这是 Wang 2019 类 SDP-LSRE 方法的自然恢复方式；

第一版重点在算法主线和仿真实验；

rank recovery 会增加复杂度；

如果实验结果合理，则直接提取足够使用。

【综合推断】论文中应说明：SDR 可能带来松弛误差，但实验上可通过 RMSE 验证其定位效果。

10. 算法流程伪代码
10.1 单目标非协作 LSRE-SDP

```
Algorithm: Noncooperative RSS-LSRE-SDP for one unknown sourceInput:    anchor positions A = [a_1, ..., a_M] ∈ R^{2×M}    RSS measurements P_i for i ∈ A_set    model parameters P0, beta, d0Output:    estimated source position x_hat ∈ R^2    solver status    objective value1. Filter valid anchor RSS measurements.   Keep anchors with finite RSS values.2. Check number of valid anchors.   If valid anchor count < 3:       return invalid status.3. For each valid anchor i:       compute d_tilde_i = d0 * 10^((P0 - P_i)/(10 * beta)).4. Build q_i = [a_i; -1] for every valid anchor.5. Solve SDP:       minimize sum_i( u_i / d_tilde_i^2 + d_tilde_i^2 * v_i )       subject to           u_i = q_i' * Z * q_i           [v_i, 1; 1, u_i] >= 0           Z(1:2,1:2) = I_2           Z >= 06. If CVX status is solved:       x_hat = Z(1:2,3)   Else:       x_hat = NaN7. Return x_hat, status, objective value.
```

10.2 多目标非协作 LSRE-SDP

```
Algorithm: Noncooperative RSS-LSRE-SDP for multiple targetsInput:    anchor positions    target-anchor RSS matrix    model parameters P0, beta, d0Output:    target_pos_est ∈ R^{2×Nt}For each target j = 1,...,Nt:    1. Extract RSS measurements from target j to anchors.    2. Filter valid anchors.    3. If valid anchors < 3:           mark target j invalid.           continue.    4. Compute d_tilde for target j.    5. Build q vectors.    6. Solve one 3×3 SDP.    7. Extract x_hat_j = Z(1:2,3).    8. Save target status and runtime.Return all target estimates.
```

10.3 CVX 伪代码

```
function sol = solve_one_noncoop_lsre_sdp(anchor_pos, rss_vec, cfg)P0   = cfg.model.P0;beta = cfg.model.beta;d0   = cfg.model.d0;valid = isfinite(rss_vec);A = anchor_pos(:, valid);rss = rss_vec(valid);if numel(rss) < 3    sol.valid = false;    sol.status = 'not_enough_anchors';    sol.x_est = [NaN; NaN];    return;enddtilde = d0 .* 10.^((P0 - rss) ./ (10 * beta));K = numel(dtilde);Q = zeros(3, K);for k = 1:K    Q(:, k) = [A(:, k); -1];endcvx_begin sdp quiet    variable Z(3,3) symmetric    variables u(K) v(K)    minimize( sum( u ./ (dtilde(:).^2) + (dtilde(:).^2) .* v ) )    subject to        Z == semidefinite(3);        Z(1:2,1:2) == eye(2);        for k = 1:K            u(k) == Q(:,k)' * Z * Q(:,k);            [v(k), 1; 1, u(k)] == semidefinite(2);        endcvx_endsol.status = cvx_status;sol.optval = cvx_optval;if strcmp(cvx_status, 'Solved') || strcmp(cvx_status, 'Inaccurate/Solved')    sol.valid = true;    sol.x_est = Z(1:2,3);else    sol.valid = false;    sol.x_est = [NaN; NaN];endend
```

10.4 实现时不要做的事
不要在 CVX 里写：

```
dtilde(k)^2 / u(k)
```

因为这不是 DCP 友好的表达。
不要写：

```
1 / u(k)
```

而应使用：

```
[v(k), 1; 1, u(k)] == semidefinite(2);
```

不要把 ZZ 写成：

```
Z = [eye(2), x; x', z]
```

再试图让 CVX 自动处理 xTxx^Tx。正确做法是直接把 ZZ 作为矩阵变量。

11. 与传统 LS/SDP 方法的区别
11.1 与普通 LS 的区别
普通 LS 往往先把 RSS 反演成距离：
d~i\tilde d_i
然后最小化：
∑i(∥x−ai∥−d~i)2\sum_i
(\|\mathbf{x}-\mathbf{a}_i\|-\tilde d_i)^2
或者平方距离误差：
∑i(∥x−ai∥2−d~i2)2\sum_i
(\|\mathbf{x}-\mathbf{a}_i\|^2-\tilde d_i^2)^2
这种方法的核心是绝对误差。
LSRE-SDP 最小化的是比例误差：
di2d~i2+d~i2di2\frac{d_i^2}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{d_i^2}
因此更符合 RSS 反演后的乘性误差结构。
11.2 与 LLS 的区别
LLS 通常通过锚点差分把非线性距离方程线性化，求一个闭式或伪逆解。
优点：

快；

实现简单；

不需要 CVX。

缺点：

线性化会引入误差；

噪声较大时性能下降明显；

对锚点布局敏感；

没有显式建模乘性误差。

LSRE-SDP 不做锚点差分线性化，而是保留相对误差目标，再通过 SDP 松弛求解。
11.3 与 WLS 的区别
WLS 会给不同测量赋予权重，例如噪声方差小的测量权重大。
但 WLS 的核心仍然通常是绝对误差，只是对误差加权。
LSRE-SDP 的关键不只是加权，而是改变误差准则：
absolute error→relative error\text{absolute error}
\rightarrow
\text{relative error}
11.4 与 Ouyang 2010 RSS-SDP 的区别
Ouyang 2010 也使用相对比值思想和 SDP，是本项目重要基线。其核心残差类似：
max⁡(di2βi2,βi2di2)\max\left(
\frac{d_i^2}{\beta_i^2},
\frac{\beta_i^2}{d_i^2}
\right)
而 LSRE-SDP 使用的是平方相对误差展开后的和式：
di2d~i2+d~i2di2\frac{d_i^2}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{d_i^2}
两者都体现了正反比例误差，但目标形式不同。
【综合推断】论文中可以写：

Ouyang 类 RSS-SDP 可视为传统相对比值 SDP 基线，而 Wang 2019 LSRE-SDP 则进一步从 least squared relative error 准则出发，将乘性误差下的相对误差目标写成更适合求和优化的 SDP 形式。

11.5 与协作 LSRE-SDP 的区别
非协作 LSRE-SDP：

每个未知节点单独求解；

只使用 source-anchor 边；

ZZ 是 3×33\times3；

计算量较小；

不利用未知节点之间的互测信息。

协作 LSRE-SDP：

多个未知节点联合求解；

使用 source-anchor 和 source-source 边；

ZZ 是 (Nt+2)×(Nt+2)(N_t+2)\times(N_t+2)；

计算量更大；

在锚点少或 RSS 噪声大时可能更准。

12. 实验中的验证方式
12.1 非协作算法应验证什么
非协作 LSRE-SDP 的实验验证应回答：

随着 RSS 噪声增大，LSRE-SDP 是否比 LS/LLS 更稳？

随着锚节点数量增加，定位误差是否下降？

锚点布局变化时，LSRE-SDP 是否仍然稳定？

非协作 LSRE-SDP 与 Ouyang-SDP 相比表现如何？

CVX 求解时间是否可接受？

SDP 求解失败率是否可控？

12.2 指标：RMSE
对第 mm 次 Monte Carlo、第 jj 个目标：
ej(m)=∥x^j(m)−xj(m)∥e_{j}^{(m)}
=
\|\hat{\mathbf{x}}_{j}^{(m)}-\mathbf{x}_{j}^{(m)}\|
整体 RMSE：
RMSE=1McNt∑m=1Mc∑j=1Nt∥x^j(m)−xj(m)∥2\mathrm{RMSE}
=
\sqrt{
\frac{1}{M_cN_t}
\sum_{m=1}^{M_c}
\sum_{j=1}^{N_t}
\|\hat{\mathbf{x}}_{j}^{(m)}-\mathbf{x}_{j}^{(m)}\|^2
}
其中：

McM_c：Monte Carlo 次数；

NtN_t：目标节点数量。

12.3 实验 1：RMSE vs σdB\sigma_{\mathrm{dB}}
固定：

区域大小；

锚点数量；

目标数量；

P0P_0、β\beta、d0d_0。

扫描：
σdB∈{1,2,3,4,5,6}\sigma_{\mathrm{dB}}\in\{1,2,3,4,5,6\}
比较：

LS；

Ouyang-SDP；

LSRE-SDP。

预期：
σdB 越大，所有方法 RMSE 越大\sigma_{\mathrm{dB}}
\text{ 越大，所有方法 RMSE 越大}
但 LSRE-SDP 应该比普通 LS 更稳。
12.4 实验 2：RMSE vs 锚点数量
固定：

噪声标准差；

区域大小；

目标数量。

扫描：
M∈{4,8,12,16,20}M\in\{4,8,12,16,20\}
预期：

锚点越多，几何约束越充分；

RMSE 应整体下降；

锚点过少时非协作方法不稳定；

LSRE-SDP 在噪声较大时相对优势更明显。

12.5 实验 3：不同锚点部署
比较：

角点锚点；

边界均匀锚点；

随机锚点；

圆形锚点；

不规则锚点。

目的：

验证几何布局对定位误差的影响；

检查 LSRE-SDP 对锚点布局的敏感性。

12.6 实验 4：运行时间
记录每个目标求解时间：
TjT_j
统计：
Tˉ=1Nt∑jTj\bar T=\frac{1}{N_t}\sum_jT_j
比较：

LS 最快；

Ouyang-SDP 和 LSRE-SDP 较慢；

LSRE-SDP 每个目标求一个 3×33\times3 SDP，单次规模较小，但 Monte Carlo 多时仍然耗时。

Wang 2019 卡片中也记录了 CVX 求解和运行时间相关内容，说明这类 SDP 方法精度较好但复杂度高于简单基线。
12.7 项目已有实验入口关系
项目架构中已经规划了与非协作实验相关的脚本和绘图函数，包括非协作 sigma 扫描、Ouyang Fig.2 风格 RMSE vs sigma、Ouyang Fig.3 风格 RMSE vs anchors，以及正式实验包中的 sigma 扫描和锚点部署扫描。

13. 后续进入实现文档的内容
13.1 函数接口建议
核心函数：

```
sol = solve_noncoop_lsre_sdp(net, meas, cfg)
```

输入：
输入内容net.anchor_pos2×M2\times M 锚点坐标meas.rss_at 或 meas.rsstarget-anchor RSS 测量cfg.model.P0参考功率cfg.model.beta路径损耗指数cfg.model.d0参考距离cfg.model.d_min最小距离保护cfgCVX、实验、仿真配置
输出：
输出内容sol.method'noncoop_lsre_sdp'sol.target_pos_est2×Nt2\times N_t 估计位置sol.valid1×Nt1\times N_t 每个目标是否有效sol.target_status每个目标的 CVX/错误状态sol.target_runtime_sec每个目标运行时间sol.cvx_statusCVX 状态sol.optval目标函数值
13.2 参数验证
进入 CVX 前检查：

```
assert(isfield(cfg.model,'P0'));assert(isfield(cfg.model,'beta'));assert(isfield(cfg.model,'d0'));assert(isscalar(cfg.model.P0));assert(isscalar(cfg.model.beta) && cfg.model.beta > 0);assert(isscalar(cfg.model.d0) && cfg.model.d0 > 0);
```

检查锚点：

```
assert(size(net.anchor_pos,1) == 2);
```

检查 RSS：

```
valid = isfinite(rss_vec);
```

检查有效锚点数量：

```
if nnz(valid) < 3    status = 'not_enough_anchors';end
```

13.3 CVX 不可用处理
如果 CVX 不可用：

```
sol.valid(:) = false;sol.target_pos_est(:,:) = NaN;sol.status = 'cvx_unavailable';
```

项目架构中已经要求 CVX 不可用时返回 cvx_unavailable 状态，而不是让程序崩溃。
13.4 数值保护
建议：

```
dtilde = max(dtilde, cfg.model.d_min);
```

并可添加：

```
u >= cfg.model.d_min^2;v >= 0;
```

虽然 LMI 已经隐含 u,vu,v 非负，但显式约束有助于调试。
13.5 测试项
test_noncoop_solver 应至少检查：

target_pos_est 尺寸为 2×Nt2\times N_t；

valid 尺寸为 1×Nt1\times N_t；

CVX 不可用时能正常跳过或返回状态；

有效锚点不足时返回 NaN；

正常场景下输出有限值；

target_status 不为空；

每个目标求解时间有记录。

项目架构中的测试层已经包含 test_noncoop_solver，用于检查 solve_noncoop_ls 和 solve_noncoop_lsre_sdp 的输出合约。

14. 暂不进入实现但保留为论文材料的内容
14.1 unknown P0P_0
本章假设 P0P_0 已知。Shi 2020 专门研究 unknown transmit power 条件下的 LSRE-SDP，它引入 rr、gg、y=gxy=gx、Z=zzTZ=zz^T 等复合变量，是未来拓展方向。
第一版不纳入 unknown P0P_0，原因是：

主线已经足够完整；

unknown P0P_0 会改变变量结构；

推导复杂度明显增加；

本项目题目重点是相对误差准则和非协作/协作 LSRE-SDP。

14.2 unknown β\beta
本章假设 β\beta 已知。未知 PLE 会影响 RSS 反演距离：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
如果 β\beta 也未知，那么 d~i\tilde d_i 不再是常量，SDP 形式会被破坏。
因此 unknown β\beta 只保留为论文未来工作。
14.3 NLOS / multipath
本章只考虑 log-normal shadowing，不考虑 NLOS 偏置和多径额外损耗。
Wang 2019 设定中未考虑 NLOS，多径也不作为显式模型；这与本项目第一版一致。
14.4 rank recovery
第一版直接从 Z(1:2,3)Z(1:2,3) 恢复位置，不加入随机化或低秩恢复。
论文中可写为局限：

由于 SDP 松弛去除了 rank 约束，理论上可能存在松弛不紧问题。本文采用标准矩阵块提取方式恢复坐标，并通过仿真实验验证其有效性。

14.5 CRLB
CRLB 可作为性能下界材料，但本章算法实现不依赖 CRLB。
Wang 2019 卡片中包含 CRLB 推导相关内容，可在实验验证体系或论文性能分析中保留，但不进入非协作 solver 的第一版代码。

15. 本章知识点之间的递进关系
本章递进链条如下：
非协作场景\text{非协作场景}
⇓\Downarrow
只有 source-anchor RSS 测量\text{只有 source-anchor RSS 测量}
⇓\Downarrow
Pi=P0−10βlog⁡10(di/d0)+niP_i=P_0-10\beta\log_{10}(d_i/d_0)+n_i
⇓\Downarrow
d~i=d010(P0−Pi)/(10β)\tilde d_i=d_0 10^{(P_0-P_i)/(10\beta)}
⇓\Downarrow
d~i=diεi\tilde d_i=d_i\varepsilon_i
⇓\Downarrow
乘性误差适合相对误差\text{乘性误差适合相对误差}
⇓\Downarrow
min⁡∑i(di2d~i2+d~i2di2)\min
\sum_i
\left(
\frac{d_i^2}{\tilde d_i^2}
+
\frac{\tilde d_i^2}{d_i^2}
\right)
⇓\Downarrow
ui=di2,vi≥1/uiu_i=d_i^2,\quad v_i\ge1/u_i
⇓\Downarrow
ui=qiTZqiu_i=\mathbf{q}_i^TZ\mathbf{q}_i
⇓\Downarrow
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0
⇓\Downarrow
非协作 LSRE-SDP\text{非协作 LSRE-SDP}
⇓\Downarrow
x^=Z(1:2,3)\hat{\mathbf{x}}=Z(1:2,3)

16. 待核对问题

Wang 2019 非协作 LSRE-SDP 的原文公式编号需要最终核对。
当前章节按知识库统一符号推导，最终论文写作时应回到原文核对 Eq. 编号。

d~i\tilde d_i 是否显式包含 d0d_0。
Wang 2019 仿真中 d0=1d_0=1，公式中可能省略 d0d_0。本项目知识库统一保留 d0d_0。

非协作场景是否默认全连接。
文献中初始实验多采用全连接；项目实现可支持 NaN 过滤和有限可见锚点，但论文表述要区分。

有效锚点不足时的处理策略。
代码建议返回 not_enough_anchors，论文实验统计时应说明是否剔除无效样本。

锚点共线性检查是否实现。
第一版可只检查锚点数量，若实验中出现异常，再加入几何条件数检查。

是否显式添加 ui≥dmin⁡2u_i\ge d_{\min}^2。
理论上 LMI 隐含非负，但数值实现中可能需要正下界，需实验验证。

CVX 状态 Inaccurate/Solved 是否计为有效。
建议计为有效但单独记录状态；最终实验表中可统计失败率。

Ouyang-SDP 与 LSRE-SDP 的对比是否放在本章还是第 09 章。
本章只讲差异，第 09 章集中讲实验验证。

非协作 LSRE-SDP 是否要对所有目标逐个求解。
项目实现建议逐目标求解；论文中应说明它不是协作联合定位。

目标函数是否保留常数项 −2-2。
推导时可以写出，最终优化问题中必须去掉，因为它不影响最优解。

第 06 章完成。下一章进入：

```
07_协作RSS_LSRE_SDP知识条目.md
```

---


进入07_协作RSS_LSRE_SDP知识条目.mdShow moreShow less

---


我会进入第 07 章，把第 06 章的“逐目标非协作小 SDP”扩展成“多目标协作联合 SDP”。这一章会重点讲 source-anchor 边、source-source 边、全局提升矩阵和通信半径。

---


07_协作RSS_LSRE_SDP知识条目
0. 本章定位
本章是主线算法的第二个落地章节：协作 RSS-LSRE-SDP。
第 06 章处理的是非协作场景：每个未知节点只依靠自己与锚节点之间的 RSS 测量独立定位。第 07 章在此基础上加入未知节点之间的 RSS 测量，也就是：
source-anchor RSS+source-source RSS\text{source-anchor RSS}
+
\text{source-source RSS}
协作定位的核心思想是：

多个未知节点不再各自独立定位，而是把所有未知节点的位置放进同一个联合优化问题中，通过锚节点约束和未知节点之间的相互测量一起估计全部位置。

本章对应整个知识链条中的这一段：
多未知节点→AT边 + TT边→协作RSS模型→协作LSRE目标→全局提升矩阵→AT/TT距离矩阵表示→Schur补→协作SDP→一次性恢复全部未知节点位置\text{多未知节点}
\rightarrow
\text{AT边 + TT边}
\rightarrow
\text{协作RSS模型}
\rightarrow
\text{协作LSRE目标}
\rightarrow
\text{全局提升矩阵}
\rightarrow
\text{AT/TT距离矩阵表示}
\rightarrow
\text{Schur补}
\rightarrow
\text{协作SDP}
\rightarrow
\text{一次性恢复全部未知节点位置}
Wang 2019 是本章最核心来源。文献卡片明确说明该论文同时包含非协作与协作定位，协作场景下联立估计多个源节点位置，并假设存在中央信息处理器收集全部 RSS 测量后执行集中式算法。

1. 协作定位问题定义
1.1 人话解释
协作定位中，未知节点不仅能听到锚节点的信号，还能听到其他未知节点的信号。于是，一个未知节点即使离锚节点较远、能连接到的锚点较少，也可能通过和附近未知节点的测量关系获得额外约束。
非协作定位像是每个目标“自己解自己的题”：
xj←{target j 到 anchors 的 RSS}\mathbf{x}_j
\leftarrow
\{\text{target }j\text{ 到 anchors 的 RSS}\}
协作定位则是“所有目标一起解一道大题”：
[x1,…,xN]←{target-anchor RSS}+{target-target RSS}[\mathbf{x}_1,\dots,\mathbf{x}_N]
\leftarrow
\{\text{target-anchor RSS}\}
+
\{\text{target-target RSS}\}
这里的关键变化是：

非协作：每个未知节点一个小 SDP；

协作：所有未知节点一个全局 SDP；

非协作只用锚点信息；

协作同时用锚点信息和未知节点之间的信息；

协作精度可能更好，但计算量更大。

1.2 数学表达
设二维空间中有 MM 个锚节点：
a1,…,aM∈R2\mathbf{a}_1,\dots,\mathbf{a}_M\in\mathbb{R}^2
有 NN 个未知源节点：
x1,…,xN∈R2\mathbf{x}_1,\dots,\mathbf{x}_N\in\mathbb{R}^2
把所有未知节点组成矩阵：
X=[x1,x2,…,xN]∈R2×NX=
[\mathbf{x}_1,\mathbf{x}_2,\dots,\mathbf{x}_N]
\in\mathbb{R}^{2\times N}
未知节点索引集：
S={1,2,…,N}\mathcal{S}=\{1,2,\dots,N\}
对于每个未知节点 jj，定义：
Aj\mathcal{A}_j
表示能与第 jj 个未知节点通信的锚节点集合。
再定义：
Bj\mathcal{B}_j
表示能与第 jj 个未知节点通信的其他未知节点集合。
因此协作定位的输入包括两类 RSS 测量：
PijA,i∈AjP_{ij}^{A},
\quad i\in\mathcal{A}_j
PijB,i∈BjP_{ij}^{B},
\quad i\in\mathcal{B}_j
其中上标 AA 表示 anchor-target 或 anchor-source 边，上标 BB 表示 target-target 或 source-source 边。
1.3 本章统一命名
为避免文献之间术语混乱，本章统一使用：
本章术语等价术语含义锚节点 anchorreference node / RN / anchor node位置已知节点未知节点 sourcetarget / sensor / unknown node / BN位置待估节点AT 边source-anchor / target-anchor未知节点与锚节点之间的测量边TT 边source-source / target-target未知节点之间的测量边MManchor 数锚节点数量NNsource 数 / target 数未知节点数量XXsource 位置矩阵所有未知节点坐标
Wang 2019 的卡片中，MM 表示锚节点数量，NN 表示源节点数量，X=[x1,…,xN]\mathbf{X}=[\mathbf{x}_1,\dots,\mathbf{x}_N] 表示所有源节点坐标矩阵；同时定义 Aj\mathcal{A}_j 和 Bj\mathcal{B}_j 分别表示与第 jj 个源节点通信的锚节点和其他源节点集合。
1.4 对毕业设计的作用
协作定位是本项目从“基础算法”走向“毕业设计完整性”的关键部分。它说明本项目不仅能解决单目标或逐目标定位，还能处理 WSN 中更真实的多节点联合定位问题。
论文中可以这样写：

在非协作定位基础上，进一步考虑未知节点之间可相互接收 RSS 测量的协作定位场景。通过引入 source-source 测量边，将多个未知节点的位置联合建模，并构造全局半定规划问题，从而利用节点间的额外测量信息提升定位性能。

2. AT 边与 TT 边
2.1 AT 边：source-anchor 边
2.1.1 人话解释
AT 边就是未知节点和锚节点之间的测量边。
例如第 jj 个未知节点能接收到第 ii 个锚节点相关的 RSS 测量，则存在一条 AT 边：
(i,j)∈EAT(i,j)\in \mathcal{E}_{AT}
或者写成：
i∈Aji\in\mathcal{A}_j
其中：

ii：锚节点编号；

jj：未知节点编号。

AT 边提供的是“未知节点到已知位置节点”的距离信息，是定位中最直接的绝对位置约束。
2.1.2 数学表达
第 jj 个未知节点到第 ii 个锚节点的真实距离：
dijA=∥xj−ai∥d_{ij}^{A}
=
\|\mathbf{x}_j-\mathbf{a}_i\|
对应 RSS 测量：
PijAP_{ij}^{A}
AT 边集合可以写为：
EAT={(i,j):i∈Aj, j∈S}\mathcal{E}_{AT}
=
\{(i,j): i\in\mathcal{A}_j,\ j\in\mathcal{S}\}
如果有通信半径 RR，则可定义：
Aj={i:∥xj−ai∥≤R}\mathcal{A}_j
=
\{i:\|\mathbf{x}_j-\mathbf{a}_i\|\le R\}
2.1.3 对定位的作用
AT 边把未知节点连接到已知坐标系。没有 AT 边，整个未知节点群即使彼此距离关系都知道，也只能确定相对形状，不能确定绝对位置。
【综合推断】在协作定位中，AT 边负责“把网络钉在地图上”，TT 边负责“把未知节点之间拉成一个更稳定的几何结构”。

2.2 TT 边：source-source 边
2.2.1 人话解释
TT 边就是两个未知节点之间的测量边。
例如第 jj 个未知节点和第 ii 个未知节点之间可以互相通信或接收 RSS，则存在一条 TT 边：
(i,j)∈ETT(i,j)\in\mathcal{E}_{TT}
或者：
i∈Bji\in\mathcal{B}_j
TT 边提供的是“未知节点到未知节点”的距离信息。它不能单独给出绝对位置，但能补充几何约束。
2.2.2 数学表达
第 jj 个未知节点到第 ii 个未知节点的真实距离：
dijB=∥xj−xi∥d_{ij}^{B}
=
\|\mathbf{x}_j-\mathbf{x}_i\|
对应 RSS 测量：
PijBP_{ij}^{B}
TT 边集合：
ETT={(i,j):i∈Bj, j∈S}\mathcal{E}_{TT}
=
\{(i,j): i\in\mathcal{B}_j,\ j\in\mathcal{S}\}
若用通信半径 RR 构造：
Bj={i:i≠j, ∥xj−xi∥≤R}\mathcal{B}_j
=
\{i:i\ne j,\ \|\mathbf{x}_j-\mathbf{x}_i\|\le R\}
为了避免重复计边，通常只保留一个方向，例如：
i>ji>j
或：
i<ji<j
具体采用哪一种要和代码保持一致。
2.2.3 对定位的作用
TT 边的作用是增加未知节点之间的约束。如果某个未知节点能连接到的锚点较少，但它能连接到其他已经被锚点约束较好的未知节点，那么它的位置估计会得到间接帮助。
Tomic 2015 的卡片也总结了协作定位中源-锚边和源-源边由通信半径 RR 控制；该文献认为协作定位在锚点较少时更有效，因为 target-target 链路带来更多 RSS 读数。
2.2.4 TT 边的风险
TT 边并不是越多越无条件好。它也会带来：

更多带噪声的 RSS；

误差可能沿未知节点网络传播；

全局 SDP 规模变大；

如果图不连通，部分节点仍然无法可靠定位；

如果 TT 边非常密集，计算量明显上升。

【综合推断】协作定位的优势来自额外几何约束，风险来自噪声传播和计算复杂度。

3. 协作 RSS 测量模型
3.1 AT 边 RSS 模型
对于 AT 边：
i∈Aji\in\mathcal{A}_j
RSS 模型为：
PijA=P0−10βlog⁡10dijAd0+nijAP_{ij}^{A}
=
P_0
-
10\beta\log_{10}\frac{d_{ij}^{A}}{d_0}
+
n_{ij}^{A}
其中：
dijA=∥xj−ai∥d_{ij}^{A}
=
\|\mathbf{x}_j-\mathbf{a}_i\|
噪声：
nijA∼N(0,σdB2)n_{ij}^{A}
\sim
\mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
3.2 TT 边 RSS 模型
对于 TT 边：
i∈Bji\in\mathcal{B}_j
RSS 模型为：
PijB=P0−10βlog⁡10dijBd0+nijBP_{ij}^{B}
=
P_0
-
10\beta\log_{10}\frac{d_{ij}^{B}}{d_0}
+
n_{ij}^{B}
其中：
dijB=∥xj−xi∥d_{ij}^{B}
=
\|\mathbf{x}_j-\mathbf{x}_i\|
噪声：
nijB∼N(0,σdB2)n_{ij}^{B}
\sim
\mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
3.3 统一写法
为了简化，可以把 AT 和 TT 边统一写成：
Pk=P0−10βlog⁡10dkd0+nkP_k
=
P_0
-
10\beta\log_{10}\frac{d_k}{d_0}
+
n_k
其中 kk 表示任意一条测量边：
k∈E=EAT∪ETTk\in\mathcal{E}
=
\mathcal{E}_{AT}
\cup
\mathcal{E}_{TT}
AT 边时：
dk=∥xj−ai∥d_k=\|\mathbf{x}_j-\mathbf{a}_i\|
TT 边时：
dk=∥xj−xi∥d_k=\|\mathbf{x}_j-\mathbf{x}_i\|
3.4 RSS 反演距离
对任意边 kk，定义 RSS 反演距离：
d~k=d010P0−Pk10β\tilde d_k
=
d_0
10^{\frac{P_0-P_k}{10\beta}}
则得到乘性模型：
d~k=dkεk\tilde d_k
=
d_k\varepsilon_k
其中：
εk=10−nk10β\varepsilon_k=
10^{-\frac{n_k}{10\beta}}
因此，AT 和 TT 边都可以使用同一个 LSRE 误差准则。
项目架构文档也明确指出，已知参数下的距离反演公式为：
dtilde=d0⋅10(P0−RSS)/(10β)d_{\text{tilde}} = d_0\cdot 10^{(P_0-RSS)/(10\beta)}
并且 AT 和 TT 边使用相同公式。
3.5 本项目统一假设
本章默认：

P0P_0 已知；

β\beta 已知；

d0d_0 已知；

AT 和 TT 边使用相同的 P0,β,d0P_0,\beta,d_0；

噪声为 dB 域零均值高斯；

不考虑 NLOS；

不考虑锚点位置误差；

不考虑 unknown transmit power。

这些设定与 Wang 2019 主线一致：其问题设定中 P0,β,d0P_0,\beta,d_0 已知，NLOS 和锚点位置误差不纳入第一版主线，并使用 CVX 求解 SDP。

4. 协作 LSRE 目标函数
4.1 单条边的 LSRE
由乘性模型：
d~k=dkεk\tilde d_k=d_k\varepsilon_k
对每条边构造 LSRE 项：
dk2d~k2+d~k2dk2\frac{d_k^2}{\tilde d_k^2}
+
\frac{\tilde d_k^2}{d_k^2}
忽略常数项 −2-2，总目标就是所有边的求和。
4.2 AT 边目标
对 AT 边：
i∈Aji\in\mathcal{A}_j
有：
dijA=∥xj−ai∥d_{ij}^{A}
=
\|\mathbf{x}_j-\mathbf{a}_i\|
对应 LSRE 项：
(dijA)2(d~ijA)2+(d~ijA)2(dijA)2\frac{(d_{ij}^{A})^2}{(\tilde d_{ij}^{A})^2}
+
\frac{(\tilde d_{ij}^{A})^2}{(d_{ij}^{A})^2}
其中：
d~ijA=d010P0−PijA10β\tilde d_{ij}^{A}
=
d_0
10^{\frac{P_0-P_{ij}^{A}}{10\beta}}
4.3 TT 边目标
对 TT 边：
i∈Bji\in\mathcal{B}_j
有：
dijB=∥xj−xi∥d_{ij}^{B}
=
\|\mathbf{x}_j-\mathbf{x}_i\|
对应 LSRE 项：
(dijB)2(d~ijB)2+(d~ijB)2(dijB)2\frac{(d_{ij}^{B})^2}{(\tilde d_{ij}^{B})^2}
+
\frac{(\tilde d_{ij}^{B})^2}{(d_{ij}^{B})^2}
其中：
d~ijB=d010P0−PijB10β\tilde d_{ij}^{B}
=
d_0
10^{\frac{P_0-P_{ij}^{B}}{10\beta}}
4.4 协作总目标
协作 LSRE 原始目标可以写成：
min⁡X∑j∈S∑i∈Aj((dijA)2(d~ijA)2+(d~ijA)2(dijA)2)+∑j∈S∑i∈Bj((dijB)2(d~ijB)2+(d~ijB)2(dijB)2)\min_X
\sum_{j\in\mathcal{S}}
\sum_{i\in\mathcal{A}_j}
\left(
\frac{(d_{ij}^{A})^2}{(\tilde d_{ij}^{A})^2}
+
\frac{(\tilde d_{ij}^{A})^2}{(d_{ij}^{A})^2}
\right)
+
\sum_{j\in\mathcal{S}}
\sum_{i\in\mathcal{B}_j}
\left(
\frac{(d_{ij}^{B})^2}{(\tilde d_{ij}^{B})^2}
+
\frac{(\tilde d_{ij}^{B})^2}{(d_{ij}^{B})^2}
\right)
其中：
X=[x1,…,xN]X=[\mathbf{x}_1,\dots,\mathbf{x}_N]
4.5 统一边形式
为了代码实现方便，可以把所有 AT/TT 边统一编号为：
k=1,…,Kk=1,\dots,K
令：
uk=dk2u_k=d_k^2
目标写成：
min⁡∑k=1K(ukd~k2+d~k2uk)\min
\sum_{k=1}^{K}
\left(
\frac{u_k}{\tilde d_k^2}
+
\frac{\tilde d_k^2}{u_k}
\right)
其中 KK 是所有有效 AT 边和 TT 边数量总和。
Wang 2019 卡片中的协作 SDP 最终形式也采用对所有测量边求和的形式，优化变量包括增广矩阵 ZZ 以及所有边的 uij,viju_{ij},v_{ij}。

5. 为什么协作问题更复杂
5.1 变量更多
非协作时，每次只估计一个：
x∈R2\mathbf{x}\in\mathbb{R}^2
协作时要同时估计：
X=[x1,…,xN]∈R2×NX=
[\mathbf{x}_1,\dots,\mathbf{x}_N]
\in\mathbb{R}^{2\times N}
变量数量从 2 增加到 2N2N。
5.2 边更多
非协作只有 AT 边：
EAT\mathcal{E}_{AT}
协作有：
EAT+ETT\mathcal{E}_{AT}
+
\mathcal{E}_{TT}
当未知节点数量增加时，TT 边最多可能达到：
N(N−1)2\frac{N(N-1)}{2}
因此边数可能快速增长。
5.3 节点之间耦合
非协作中，每个目标可以独立求解：
x^j=f(target j 的 AT 测量)\hat{\mathbf{x}}_j
=
f(\text{target }j\text{ 的 AT 测量})
协作中，目标之间通过 TT 边耦合：
dijB=∥xj−xi∥d_{ij}^{B}
=
\|\mathbf{x}_j-\mathbf{x}_i\|
因此 xi\mathbf{x}_i 和 xj\mathbf{x}_j 必须同时出现在一个优化问题中。
5.4 SDP 矩阵更大
非协作提升矩阵：
Z∈S3Z\in\mathbb{S}^{3}
协作提升矩阵：
Z∈SN+2Z\in\mathbb{S}^{N+2}
项目架构文档中也写明，协作 LSRE-SDP 的 ZZ 大小为 (2+Nt)×(2+Nt)(2+N_t)\times(2+N_t)，是多目标全局 CVX 联合求解，而非逐目标求解。
5.5 图连通性问题
非协作中，只需检查每个目标是否有足够锚点测量。
协作中要检查整个图：

是否有孤立未知节点；

是否有不含锚点的未知节点子图；

每个未知节点是否能通过 AT/TT 边连接到锚点；

是否存在只有 TT 边、没有锚点锚定的连通分量。

如果某个未知节点群只和自己内部相连，却完全没有通向锚点的路径，那么它只能确定相对位置，无法确定绝对位置。

6. 协作 ZZ 矩阵结构
6.1 位置矩阵
协作定位中，未知位置矩阵为：
X=[x1,x2,…,xN]∈R2×NX=
[\mathbf{x}_1,\mathbf{x}_2,\dots,\mathbf{x}_N]
\in\mathbb{R}^{2\times N}
其中：
xj=[xjyj]\mathbf{x}_j=
\begin{bmatrix}
x_j\\
y_j
\end{bmatrix}
6.2 Gram 矩阵
定义：
Y=XTX∈RN×NY=X^TX
\in\mathbb{R}^{N\times N}
其中：
Yij=xiTxjY_{ij}=\mathbf{x}_i^T\mathbf{x}_j
如果有 Y=XTXY=X^TX，则所有 source-source 距离都可以由 YY 和 XX 表达。
6.3 协作提升矩阵
构造：
Z=[I2XXTY]∈SN+2Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
\in\mathbb{S}^{N+2}
精确情况下：
Y=XTXY=X^TX
但这是非凸约束，因此通过 SDP 松弛改为：
Z⪰0Z\succeq0
并保留：
Z1:2,1:2=I2Z_{1:2,1:2}=I_2
6.4 半定松弛含义
由 Schur 补：
[I2XXTY]⪰0\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
\succeq0
意味着：
Y−XTX⪰0Y-X^TX\succeq0
精确等价还需要：
Y=XTXY=X^TX
或等价低秩约束。SDR 的做法是删除低秩约束，只保留半正定约束。
08.md 卡片中也整理了协作提升结构：
Q=[I2XXTZ]⪰0Q=
\begin{bmatrix}
I_2 & X\\
X^T & Z
\end{bmatrix}
\succeq0
并给出 source-anchor 与 source-source 边的二次型表示。
6.5 本章符号统一说明
为避免和第 05、06 章混乱，本章统一使用：
Z=[I2XXTY]Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
也就是说：

大写 ZZ：最终 SDP 提升矩阵；

XX：未知节点坐标矩阵；

YY：Gram 矩阵；

有些文献把提升矩阵叫 QQ，把 Gram 矩阵叫 ZZ。本知识库统一改成上面的写法。

【综合推断】最终论文中可在公式前说明：“为统一本文记号，下文将协作 SDP 的增广半正定矩阵记为 ZZ，与部分文献中 QQ 的含义相同。”

7. AT 距离的线性矩阵表示
7.1 目标
对于 AT 边：
i∈Aji\in\mathcal{A}_j
要把：
(dijA)2=∥xj−ai∥2(d_{ij}^{A})^2
=
\|\mathbf{x}_j-\mathbf{a}_i\|^2
写成：
(qijA)TZqijA(\mathbf{q}_{ij}^{A})^T Z \mathbf{q}_{ij}^{A}
7.2 构造选择向量
令 ej∈RN\mathbf{e}_j\in\mathbb{R}^N 为第 jj 个标准基向量：
ej=[0,…,0,1,0,…,0]T\mathbf{e}_j=
[0,\dots,0,1,0,\dots,0]^T
第 jj 个位置为 1。
构造 AT 向量：
qijA=[ai−ej]∈RN+2\mathbf{q}_{ij}^{A}
=
\begin{bmatrix}
\mathbf{a}_i\\
-\mathbf{e}_j
\end{bmatrix}
\in\mathbb{R}^{N+2}
其中：
ai∈R2\mathbf{a}_i\in\mathbb{R}^2
ej∈RN\mathbf{e}_j\in\mathbb{R}^N
所以：
qijA∈RN+2\mathbf{q}_{ij}^{A}\in\mathbb{R}^{N+2}
7.3 二次型展开
(qijA)TZqijA=[ai−ej]T[I2XXTY][ai−ej](\mathbf{q}_{ij}^{A})^TZ\mathbf{q}_{ij}^{A}
=
\begin{bmatrix}
\mathbf{a}_i\\
-\mathbf{e}_j
\end{bmatrix}^T
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
\begin{bmatrix}
\mathbf{a}_i\\
-\mathbf{e}_j
\end{bmatrix}
展开：
=aiTai−2aiTXej+ejTYej=
\mathbf{a}_i^T\mathbf{a}_i
-
2\mathbf{a}_i^TX\mathbf{e}_j
+
\mathbf{e}_j^TY\mathbf{e}_j
由于：
Xej=xjX\mathbf{e}_j=\mathbf{x}_j
如果精确满足：
Y=XTXY=X^TX
则：
ejTYej=xjTxj\mathbf{e}_j^TY\mathbf{e}_j
=
\mathbf{x}_j^T\mathbf{x}_j
所以：
(qijA)TZqijA=aiTai−2aiTxj+xjTxj=∥xj−ai∥2(\mathbf{q}_{ij}^{A})^TZ\mathbf{q}_{ij}^{A}
=
\mathbf{a}_i^T\mathbf{a}_i
-
2\mathbf{a}_i^T\mathbf{x}_j
+
\mathbf{x}_j^T\mathbf{x}_j
=
\|\mathbf{x}_j-\mathbf{a}_i\|^2
因此定义：
uijA=(qijA)TZqijAu_{ij}^{A}
=
(\mathbf{q}_{ij}^{A})^TZ\mathbf{q}_{ij}^{A}
7.4 人话解释
这个二次型就是在大矩阵 ZZ 中“取出第 jj 个未知节点和第 ii 个锚点之间的平方距离”。
锚点坐标 ai\mathbf{a}_i 是常量，ej\mathbf{e}_j 只是选择第 jj 个未知节点，所以 qijA\mathbf{q}_{ij}^{A} 是常量。于是：
(qijA)TZqijA(\mathbf{q}_{ij}^{A})^TZ\mathbf{q}_{ij}^{A}
对优化变量 ZZ 是线性的，可以写进 CVX。
项目架构文档中协作 LSRE-SDP 的 AT 约束也写为：
uat(k)=[ai;−ei]TZ[ai;−ei]u_{\text{at}}(k)=[a_i;-e_i]^TZ[a_i;-e_i]
其中 eie_i 为单位向量。

8. TT 距离的线性矩阵表示
8.1 目标
对于 TT 边：
i∈Bji\in\mathcal{B}_j
要把：
(dijB)2=∥xj−xi∥2(d_{ij}^{B})^2
=
\|\mathbf{x}_j-\mathbf{x}_i\|^2
写成：
(qijB)TZqijB(\mathbf{q}_{ij}^{B})^TZ\mathbf{q}_{ij}^{B}
8.2 构造 TT 向量
定义：
qijB=[02ei−ej]∈RN+2\mathbf{q}_{ij}^{B}
=
\begin{bmatrix}
\mathbf{0}_2\\
\mathbf{e}_i-\mathbf{e}_j
\end{bmatrix}
\in\mathbb{R}^{N+2}
其中：
02=[00]\mathbf{0}_2=
\begin{bmatrix}
0\\
0
\end{bmatrix}
ei,ej∈RN\mathbf{e}_i,\mathbf{e}_j\in\mathbb{R}^N
8.3 二次型展开
(qijB)TZqijB=[02ei−ej]T[I2XXTY][02ei−ej](\mathbf{q}_{ij}^{B})^TZ\mathbf{q}_{ij}^{B}
=
\begin{bmatrix}
\mathbf{0}_2\\
\mathbf{e}_i-\mathbf{e}_j
\end{bmatrix}^T
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
\begin{bmatrix}
\mathbf{0}_2\\
\mathbf{e}_i-\mathbf{e}_j
\end{bmatrix}
由于上方是 02\mathbf{0}_2，只剩下：
=(ei−ej)TY(ei−ej)=
(\mathbf{e}_i-\mathbf{e}_j)^T
Y
(\mathbf{e}_i-\mathbf{e}_j)
如果：
Y=XTXY=X^TX
则：
=(ei−ej)TXTX(ei−ej)=
(\mathbf{e}_i-\mathbf{e}_j)^T
X^TX
(\mathbf{e}_i-\mathbf{e}_j)
=∥X(ei−ej)∥2=
\|X(\mathbf{e}_i-\mathbf{e}_j)\|^2
又因为：
Xei=xi,Xej=xjX\mathbf{e}_i=\mathbf{x}_i,
\quad
X\mathbf{e}_j=\mathbf{x}_j
所以：
=∥xi−xj∥2=
\|\mathbf{x}_i-\mathbf{x}_j\|^2
因此定义：
uijB=(qijB)TZqijBu_{ij}^{B}
=
(\mathbf{q}_{ij}^{B})^TZ\mathbf{q}_{ij}^{B}
8.4 人话解释
AT 边要比较“未知节点和锚点”，所以向量里有锚点坐标 ai\mathbf{a}_i。
TT 边要比较“两个未知节点”，所以不需要锚点坐标，只需要两个标准基向量做差：
ei−ej\mathbf{e}_i-\mathbf{e}_j
这个差向量的作用就是从 XX 中取出：
xi−xj\mathbf{x}_i-\mathbf{x}_j
项目架构文档中 TT 约束也写成：
utt(k)=[0;0;ei−ej]TZ[0;0;ei−ej]u_{\text{tt}}(k)=[0;0;e_i-e_j]^TZ[0;0;e_i-e_j]
与这里的推导一致。
8.5 标准基向量维度待核对
有些文献卡片指出，原文中标准基向量维度可能存在符号不一致：从矩阵维度看，ej\mathbf{e}_j 应该是 NN 维，即未知节点数量维度，而不是锚节点数量维度。
【综合推断】本项目实现中必须使用：
ej∈RN\mathbf{e}_j\in\mathbb{R}^{N}
其中 NN 是未知节点数量，而不是锚节点数量 MM。

9. 最终协作 SDP
9.1 引入辅助变量
对每条 AT 边定义：
uijA=(dijA)2u_{ij}^{A}=(d_{ij}^{A})^2
vijA≥1uijAv_{ij}^{A}\ge \frac{1}{u_{ij}^{A}}
对每条 TT 边定义：
uijB=(dijB)2u_{ij}^{B}=(d_{ij}^{B})^2
vijB≥1uijBv_{ij}^{B}\ge \frac{1}{u_{ij}^{B}}
对应 Schur 补约束：
[vijA11uijA]⪰0\begin{bmatrix}
v_{ij}^{A} & 1\\
1 & u_{ij}^{A}
\end{bmatrix}
\succeq0
[vijB11uijB]⪰0\begin{bmatrix}
v_{ij}^{B} & 1\\
1 & u_{ij}^{B}
\end{bmatrix}
\succeq0
Wang 2019 卡片中也明确整理：协作最终 SDP 对所有测量边引入 uij,viju_{ij},v_{ij}，并通过 2×22\times2 LMI 表达 vij≥1/uijv_{ij}\ge 1/u_{ij}。
9.2 AT 约束
对于：
j∈S,i∈Ajj\in\mathcal{S},\quad i\in\mathcal{A}_j
有：
uijA=(qijA)TZqijAu_{ij}^{A}
=
(\mathbf{q}_{ij}^{A})^TZ\mathbf{q}_{ij}^{A}
其中：
qijA=[ai−ej]\mathbf{q}_{ij}^{A}
=
\begin{bmatrix}
\mathbf{a}_i\\
-\mathbf{e}_j
\end{bmatrix}
9.3 TT 约束
对于：
j∈S,i∈Bjj\in\mathcal{S},\quad i\in\mathcal{B}_j
有：
uijB=(qijB)TZqijBu_{ij}^{B}
=
(\mathbf{q}_{ij}^{B})^TZ\mathbf{q}_{ij}^{B}
其中：
qijB=[02ei−ej]\mathbf{q}_{ij}^{B}
=
\begin{bmatrix}
\mathbf{0}_2\\
\mathbf{e}_i-\mathbf{e}_j
\end{bmatrix}
9.4 最终优化问题
min⁡Z,u,v∑j∈S∑i∈Aj(uijA(d~ijA)2+(d~ijA)2vijA)+∑j∈S∑i∈Bj(uijB(d~ijB)2+(d~ijB)2vijB)s.t.uijA=(qijA)TZqijA,j∈S, i∈AjuijB=(qijB)TZqijB,j∈S, i∈Bj[vijA11uijA]⪰0,j∈S, i∈Aj[vijB11uijB]⪰0,j∈S, i∈BjZ1:2,1:2=I2Z⪰0\boxed{
\begin{aligned}
\min_{Z,u,v}
\quad
&
\sum_{j\in\mathcal{S}}
\sum_{i\in\mathcal{A}_j}
\left(
\frac{u_{ij}^{A}}{(\tilde d_{ij}^{A})^2}
+
(\tilde d_{ij}^{A})^2v_{ij}^{A}
\right)
\\
&
+
\sum_{j\in\mathcal{S}}
\sum_{i\in\mathcal{B}_j}
\left(
\frac{u_{ij}^{B}}{(\tilde d_{ij}^{B})^2}
+
(\tilde d_{ij}^{B})^2v_{ij}^{B}
\right)
\\[4pt]
\text{s.t.}
\quad
&
u_{ij}^{A}
=
(\mathbf{q}_{ij}^{A})^TZ\mathbf{q}_{ij}^{A},
\quad
j\in\mathcal{S},\ i\in\mathcal{A}_j
\\
&
u_{ij}^{B}
=
(\mathbf{q}_{ij}^{B})^TZ\mathbf{q}_{ij}^{B},
\quad
j\in\mathcal{S},\ i\in\mathcal{B}_j
\\
&
\begin{bmatrix}
v_{ij}^{A} & 1\\
1 & u_{ij}^{A}
\end{bmatrix}
\succeq0,
\quad
j\in\mathcal{S},\ i\in\mathcal{A}_j
\\
&
\begin{bmatrix}
v_{ij}^{B} & 1\\
1 & u_{ij}^{B}
\end{bmatrix}
\succeq0,
\quad
j\in\mathcal{S},\ i\in\mathcal{B}_j
\\
&
Z_{1:2,1:2}=I_2
\\
&
Z\succeq0
\end{aligned}
}
9.5 统一边写法
代码实现中更推荐把 AT/TT 合并为一组边：
k=1,…,Kk=1,\dots,K
每条边对应：

edge_type(k)：AT 或 TT；

q(:,k)：该边的二次型向量；

dtilde(k)：该边的 RSS 反演距离；

uku_k、vkv_k：该边的辅助变量。

最终写成：
min⁡Z,u,v∑k=1K(ukd~k2+d~k2vk)s.t.uk=qkTZqk,k=1,…,K[vk11uk]⪰0,k=1,…,KZ1:2,1:2=I2Z⪰0\boxed{
\begin{aligned}
\min_{Z,u,v}
\quad
&
\sum_{k=1}^K
\left(
\frac{u_k}{\tilde d_k^2}
+
\tilde d_k^2v_k
\right)
\\
\text{s.t.}
\quad
&
u_k=\mathbf{q}_k^TZ\mathbf{q}_k,
\quad k=1,\dots,K
\\
&
\begin{bmatrix}
v_k & 1\\
1 & u_k
\end{bmatrix}
\succeq0,
\quad k=1,\dots,K
\\
&
Z_{1:2,1:2}=I_2
\\
&
Z\succeq0
\end{aligned}
}
这种统一写法最适合进入代码。
项目架构文档也将协作 LSRE-SDP 写成 AT 与 TT 两类目标项相加，并分别施加 AT/TT 约束和 Schur LMI。

10. 从 SDP 解恢复全部未知节点位置
10.1 理想结构
协作提升矩阵为：
Z=[I2XXTY]Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
因此，如果 SDP 解为：
Z⋆Z^\star
则位置矩阵估计为：
X^=Z1:2,3:N+2⋆\hat X
=
Z^\star_{1:2,3:N+2}
也就是取 Z⋆Z^\star 的前两行、第 3 列到最后一列。
10.2 MATLAB 表达

```
X_est = Z(1:2, 3:end);
```

其中：
Xest∈R2×NX_{\text{est}}\in\mathbb{R}^{2\times N}
第 jj 列就是第 jj 个未知节点的位置估计：
x^j=Xest(:,j)\hat{\mathbf{x}}_j=X_{\text{est}}(:,j)
10.3 与非协作恢复的区别
非协作：
x^=Z(1:2,3)\hat{\mathbf{x}}=Z(1:2,3)
协作：
X^=Z(1:2,3:end)\hat X=Z(1:2,3:end)
协作一次性恢复所有目标位置，而不是逐目标循环。
10.4 松弛不紧问题
如果 SDP 松弛精确，则：
Y=XTXY=X^TX
如果不精确，则：
Y−XTX⪰0Y-X^TX\succeq0
可能不为零。
第一版实现仍然直接取：
Z(1:2,3:end)Z(1:2,3:end)
作为位置估计。Wang 2019 卡片也整理出协作解恢复直接输出 XX，未提及 EVD、randomization 或松弛不紧时的特殊后处理。
【综合推断】论文中应说明：本文采用标准矩阵块恢复方式，松弛不紧带来的误差通过仿真实验评估，不在第一版中加入随机化或低秩后处理。

11. 通信半径与图连通性
11.1 通信半径的作用
通信半径 RR 决定哪些 AT/TT 边存在。
AT 边：
i∈Aj⟺∥xj−ai∥≤Ri\in\mathcal{A}_j
\quad\Longleftrightarrow\quad
\|\mathbf{x}_j-\mathbf{a}_i\|\le R
TT 边：
i∈Bj⟺∥xj−xi∥≤Ri\in\mathcal{B}_j
\quad\Longleftrightarrow\quad
\|\mathbf{x}_j-\mathbf{x}_i\|\le R
通信半径越大：

AT 边可能越多；

TT 边可能越多；

图更连通；

定位约束更多；

SDP 规模更大。

通信半径越小：

边数减少；

部分未知节点可能孤立；

部分子图可能无法锚定；

求解可能失败或误差增大。

Wang 2019 设定中明确考虑通信半径，并在实验中专门扫描 communication range；Tomic 2015 也把通信半径 RR 作为协作定位中构造边集的关键参数。 
11.2 全连接与有限通信范围
协作实验可以分两种：
情况 1：全连接
所有未知节点能连接所有锚点，所有未知节点之间也都有 TT 边：
Aj={1,…,M}\mathcal{A}_j=\{1,\dots,M\}
Bj=S∖{j}\mathcal{B}_j=\mathcal{S}\setminus\{j\}
这时信息最多，但不够真实。
情况 2：有限通信范围
只保留距离不超过 RR 的边。
这是更真实的 WSN 场景，也能体现协作定位的价值：当锚点连接不足时，TT 边可以帮助传播几何约束。
11.3 图连通性
构造一个图：
G=(V,E)\mathcal{G}=(\mathcal{V},\mathcal{E})
其中节点包括：

所有锚节点；

所有未知节点。

边包括：

AT 边；

TT 边。

协作定位至少需要每个未知节点能通过某条路径连接到锚点集合。
如果某个未知节点所在连通分量没有任何锚点，则该分量无法确定绝对位置。
【综合推断】这类情况应在进入 CVX 前直接判定为：

```
graph_not_anchor_reachable
```

项目架构文档中 test_coop_solver() 已经设计了“清空 AT 边 → 验证返回 graph_not_anchor_reachable + NaN + all(false)”的测试路径，说明项目实现已经把图不可达作为协作求解器的重要异常情况。
11.4 最小可定位条件
严格的图刚性和可定位性条件比较复杂，第一版不建议展开完整图刚性理论。
【综合推断】第一版可以采用工程检查：

至少存在一条 AT 边；

每个未知节点至少有一条有效测量边；

每个未知节点通过 AT/TT 图可达某个锚点；

边数 K>0K>0；

RSS 测量不是全 NaN；

可选：锚点数量至少 3，且不共线。

这些检查不等价于完整可定位性证明，但足够用于毕业设计第一版仿真系统。

12. 协作定位的优势
12.1 增加测量冗余
非协作只有：
EAT\mathcal{E}_{AT}
协作加入：
ETT\mathcal{E}_{TT}
所以总测量数增加：
K=∣EAT∣+∣ETT∣K
=
|\mathcal{E}_{AT}|
+
|\mathcal{E}_{TT}|
更多测量边意味着更多约束，理论上可以降低估计不确定性。
12.2 弥补锚点不足
当某些未知节点离锚点远、能连接到的锚点少时，非协作定位可能不稳定。
协作中，这些节点可以通过 TT 边连接到其他未知节点，再间接获得锚点约束。
【综合推断】协作定位对“锚点稀疏、目标节点较多、节点之间通信范围适中”的场景尤其有价值。
12.3 提高几何结构稳定性
TT 边相当于在未知节点之间加入“相对距离约束”。这些约束可以减少单个节点因 RSS 噪声导致的漂移。
例如两个未知节点都只连接少量锚点时，如果它们之间还有 TT 边，则优化器需要同时满足：
∥xj−ai∥\|\mathbf{x}_j-\mathbf{a}_i\|
和：
∥xj−xk∥\|\mathbf{x}_j-\mathbf{x}_k\|
因此解空间被进一步压缩。
12.4 在通信范围实验中的预期表现
随着通信半径 RR 增大：

边数增加；

图连通性增强；

RMSE 下降；

到一定程度后，全连接近似达成，性能趋于饱和；

计算时间增加。

Tomic 2015 卡片也总结了类似结论：通信范围增大后精度提高并趋于饱和，低通信范围时协作方法优势明显。

13. 协作定位的风险与限制
13.1 计算量更大
非协作每个目标是一个 3×33\times3 SDP。
协作是一个：
(N+2)×(N+2)(N+2)\times(N+2)
的全局 SDP。
当 NN 增大时，变量矩阵规模和 LMI 数量都增加。
项目架构文档中也明确把协作 LSRE-SDP 的全局 SDP 复杂度列为已知限制，大规模网络性能受限。
13.2 噪声传播
TT 边连接的是两个未知节点。如果某个未知节点估计偏差较大，它可能通过 TT 约束影响相邻节点。
当然，在全局优化中不是先估计一个节点再传播给另一个节点，而是同时估计所有节点；但从误差结构上看，TT 测量会把节点误差耦合起来。
【综合推断】协作定位不是简单“边越多越好”，边的质量和图结构也很重要。
13.3 图不连通风险
如果通信半径太小，图可能断开。
断开图会导致：

某些节点无解；

某些连通分量没有锚点；

SDP 结果不稳定；

求解器可能返回 infeasible 或数值异常。

13.4 模型参数一致性假设
本章默认 AT 和 TT 边共用同一组：
P0,β,d0P_0,\beta,d_0
但现实中不同节点发射功率可能不同，设备校准也可能不同。
这属于第 08 章 unknown P0P_0 或 heterogeneous transmit power 拓展，不进入第一版主线。
13.5 CVX 求解稳定性
协作 SDP 比非协作更容易遇到：

求解时间长；

Inaccurate/Solved；

数值尺度问题；

稠密边导致内存压力；

极端 RSS 导致 d~\tilde d 过大或过小。

因此实现中要做：

RSS NaN 过滤；

边索引合法性检查；

距离下界保护；

图连通性检查；

CVX 状态记录；

失败样本处理。

14. 算法流程伪代码
14.1 协作 LSRE-SDP 总流程

```
Algorithm: Cooperative RSS-LSRE-SDPInput:    anchor positions A = [a_1,...,a_M] ∈ R^{2×M}    target-anchor edge list E_AT    target-target edge list E_TT    AT RSS measurements    TT RSS measurements    model parameters P0, beta, d0Output:    estimated target positions X_hat ∈ R^{2×N}    solver status    runtime    validity flag1. Validate model parameters:       P0 exists       beta > 0       d0 > 02. Validate anchor positions:       anchor_pos is 2×M3. Validate target count N.4. Filter AT edges:       remove invalid indices       remove NaN RSS       compute d_tilde_AT5. Filter TT edges:       remove invalid indices       remove self-loops       remove duplicated edges if needed       remove NaN RSS       compute d_tilde_TT6. Check graph anchor reachability:       every target should be connected to at least one anchor through AT/TT graph.       If not:           return graph_not_anchor_reachable.7. Build global edge list:       each edge has:           type = AT or TT           q vector           d_tilde8. Define SDP variable:       Z ∈ S^{N+2}       u ∈ R^K       v ∈ R^K9. Solve SDP:       minimize Σ_k (u_k/d_tilde_k² + d_tilde_k² v_k)       subject to:           u_k = q_k^T Z q_k           [v_k, 1; 1, u_k] ⪰ 0           Z(1:2,1:2) = I_2           Z ⪰ 010. Recover:       X_hat = Z(1:2, 3:end)11. Return X_hat, status, objective value, runtime.
```

14.2 CVX 伪代码

```
function sol = solve_coop_lsre_sdp(net, meas, cfg)P0   = cfg.model.P0;beta = cfg.model.beta;d0   = cfg.model.d0;A = net.anchor_pos;        % 2 x MN = infer_num_targets(net, meas);% 1. Filter AT and TT edgesedgeAT = filter_at_edges(meas.edge_at_idx, meas.rss_at, A, N);edgeTT = filter_tt_edges(meas.edge_tt_idx, meas.rss_tt, N);% 2. Compute RSS-inverted distancesdAT = d0 .* 10.^((P0 - edgeAT.rss) ./ (10 * beta));dTT = d0 .* 10.^((P0 - edgeTT.rss) ./ (10 * beta));% 3. Build q vectorsQ = [];dtilde = [];for k = 1:numel(edgeAT.rss)    anchor_id = edgeAT.anchor(k);    target_id = edgeAT.target(k);    e = zeros(N,1);    e(target_id) = 1;    q = [A(:,anchor_id); -e];    Q(:,end+1) = q;    dtilde(end+1,1) = dAT(k);endfor k = 1:numel(edgeTT.rss)    target_i = edgeTT.i(k);    target_j = edgeTT.j(k);    ei = zeros(N,1);    ej = zeros(N,1);    ei(target_i) = 1;    ej(target_j) = 1;    q = [zeros(2,1); ei - ej];    Q(:,end+1) = q;    dtilde(end+1,1) = dTT(k);endK = numel(dtilde);if K == 0    sol.status = 'no_valid_edges';    sol.valid = false;    sol.target_pos_est = NaN(2,N);    return;end% 4. Optional graph reachability checkif ~check_graph_anchor_reachable(edgeAT, edgeTT, N)    sol.status = 'graph_not_anchor_reachable';    sol.valid = false;    sol.target_pos_est = NaN(2,N);    return;end% 5. Solve SDPcvx_begin sdp quiet    variable Z(N+2, N+2) symmetric    variables u(K) v(K)    minimize( sum( u ./ (dtilde.^2) + (dtilde.^2) .* v ) )    subject to        Z == semidefinite(N+2);        Z(1:2,1:2) == eye(2);        for k = 1:K            u(k) == Q(:,k)' * Z * Q(:,k);            [v(k), 1; 1, u(k)] == semidefinite(2);        endcvx_endsol.status = cvx_status;sol.optval = cvx_optval;if strcmp(cvx_status,'Solved') || strcmp(cvx_status,'Inaccurate/Solved')    sol.valid = true(1,N);    sol.target_pos_est = Z(1:2,3:end);else    sol.valid = false(1,N);    sol.target_pos_est = NaN(2,N);endend
```

14.3 关键实现注意事项

AT 边的 qq 向量长度是 N+2N+2。

TT 边的 qq 向量长度也是 N+2N+2。

ej\mathbf{e}_j 的维度是未知节点数 NN，不是锚节点数 MM。

所有 q' * Z * q 中的 q 必须是常量。

dtilde 必须是常量，不能是 CVX 变量。

不要直接写 1/u(k)。

使用 [v(k),1;1,u(k)] == semidefinite(2)。

使用 Z == semidefinite(N+2)。

CVX 失败时返回 NaN，而不是让实验脚本中断。

图不可达时不进入 CVX。

项目架构文档中协作 solver 的输入验证流程也包含检查 edge_at_idx / edge_tt_idx / rss_at / rss_tt、推断目标数、验证模型参数、过滤无效边等步骤。

15. 后续进入实现文档的内容
15.1 函数接口建议
核心函数：

```
sol = solve_coop_lsre_sdp(net, meas, cfg)
```

输入结构：
字段含义net.anchor_pos2×M2\times M 锚点坐标net.target_pos_true2×N2\times N 真实目标坐标，仅评估用meas.edge_at_idxAT 边索引meas.edge_tt_idxTT 边索引meas.rss_atAT RSS 测量meas.rss_ttTT RSS 测量cfg.model.P0参考功率cfg.model.beta路径损耗指数cfg.model.d0参考距离cfg.model.d_min最小距离保护cfg.coop.tt_rangeTT 通信半径cfg.coop.at_rangeAT 通信半径
输出结构：
字段含义sol.method'coop_lsre_sdp'sol.target_pos_est2×N2\times N 估计位置sol.valid1×N1\times N 每个目标是否有效sol.status求解状态sol.cvx_statusCVX 原始状态sol.optvalSDP 目标值sol.runtime_sec求解耗时sol.n_edges_at有效 AT 边数量sol.n_edges_tt有效 TT 边数量sol.n_edges_total总有效边数量
15.2 build_edges.m 应输出的内容
建议 build_edges 输出：

```
meas.edge_at_idx   % E_AT x 2, [target_id, anchor_id] 或 [anchor_id, target_id] 需统一meas.edge_tt_idx   % E_TT x 2, [target_i, target_j]meas.degree_atmeas.degree_ttmeas.degree_totalmeas.isolated_targetsmeas.anchor_reachable
```

需要在文档中明确 edge_at_idx 每一列的含义，避免后续 AT 约束中把锚点编号和目标编号写反。
15.3 generate_rss_measurements.m 应输出的内容
AT RSS：

```
meas.rss_at
```

TT RSS：

```
meas.rss_tt
```

并且要保证：

AT RSS 与 edge_at_idx 对齐；

TT RSS 与 edge_tt_idx 对齐；

无边处可以用 NaN；

对称 TT 边只保留一份或两份必须统一；

若保留双向 RSS，要避免求解时重复计边。

15.4 测试项
test_coop_solver 应检查：

正常路径下 target_pos_est 尺寸为 2×N2\times N；

valid 尺寸为 1×N1\times N；

status 字段存在；

runtime_sec 字段存在；

AT/TT 边为空时能返回合理状态；

清空 AT 边且图不可达时返回 graph_not_anchor_reachable；

CVX 不可用时返回 cvx_unavailable；

Inaccurate/Solved 可被记录但不静默忽略；

输出位置不应出现复数；

正常小规模网络下 RMSE 有限。

项目架构文档中测试层已经规划了 test_coop_solver()，覆盖正常路径、不可达图、CVX 缺失和求解状态检查。

16. 待核对问题

AT 边索引顺序必须统一。
有些表达写 (i,j)(i,j) 表示 anchor ii、source jj，代码中可能写 [target, anchor]。实现文档必须固定一种顺序。

TT 边是否单向计数必须统一。
如果 TT 边对称，只保留 i<ji<j 或 i>ji>j 中一种；否则目标函数会重复计量同一条物理边。

ej\mathbf{e}_j 的维度必须核对。
从协作提升矩阵维度看，ej∈RN\mathbf{e}_j\in\mathbb{R}^{N}，其中 NN 是未知节点数量。部分文献符号可能写得不够清楚，需要在论文中统一说明。

协作 ZZ 的符号与文献不完全一致。
有些文献用 ZZ 表示 Gram 矩阵，用 QQ 表示增广矩阵。本知识库统一用 ZZ 表示最终增广 SDP 矩阵，论文引用原文时要说明符号映射。

图可达不等于严格可定位。
anchor_reachable 是工程检查，不是完整图刚性证明。毕业论文可说明这是仿真实现中的可用性检查。

AT 和 TT 是否共用 P0,β,d0P_0,\beta,d_0。
第一版默认共用。若未来考虑不同节点发射功率，则要进入 unknown P0P_0 拓展。

通信半径实验中的边构建依据。
仿真中可以根据真实距离建边；真实系统中应根据是否收到 RSS 或 RSS 是否超过阈值建边。第一版仿真用真实距离建边即可，但论文要说明这是仿真设定。

uku_k 是否加正下界。
理论 LMI 隐含 uk≥0u_k\ge0，但为数值稳定可加：
uk≥dmin⁡2u_k\ge d_{\min}^2
是否加入要通过实验确认。

CVX 求解失败样本如何统计。
建议实验统计失败率；RMSE 统计时要说明是否剔除失败样本或将其记为 NaN。

协作是否一定优于非协作。
一般预期协作利用更多信息会更好，但如果 TT RSS 噪声很大、图结构差或模型参数不准确，协作也可能不明显优于非协作。论文表述不要写成绝对结论。

复杂度公式是否精确写入。
项目文档中给出协作全局 SDP 随 NtN_t 增长复杂度受限，但如果论文要写严格复杂度，需要回到 Wang 2019 原文核对变量数、约束数和半定锥维度。

协作偏差问题是否进入主线讨论。
Wang 2019 卡片提到协作估计可能出现偏差，尤其网络边缘节点；本项目可在实验分析中观察，但不必在算法推导中展开。

17. 本章递进关系
本章的知识链条如下：
多个未知节点\text{多个未知节点}
⇓\Downarrow
X=[x1,…,xN]X=[\mathbf{x}_1,\dots,\mathbf{x}_N]
⇓\Downarrow
AT边：∥xj−ai∥\text{AT边：}\|\mathbf{x}_j-\mathbf{a}_i\|
⇓\Downarrow
TT边：∥xj−xi∥\text{TT边：}\|\mathbf{x}_j-\mathbf{x}_i\|
⇓\Downarrow
Pij=P0−10βlog⁡10(dij/d0)+nijP_{ij}=P_0-10\beta\log_{10}(d_{ij}/d_0)+n_{ij}
⇓\Downarrow
d~ij=d010(P0−Pij)/(10β)\tilde d_{ij}=d_0 10^{(P_0-P_{ij})/(10\beta)}
⇓\Downarrow
d~ij=dijεij\tilde d_{ij}=d_{ij}\varepsilon_{ij}
⇓\Downarrow
协作LSRE目标\text{协作LSRE目标}
⇓\Downarrow
Z=[I2XXTY]⪰0Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
\succeq0
⇓\Downarrow
uk=qkTZqku_k=\mathbf{q}_k^TZ\mathbf{q}_k
⇓\Downarrow
[vk11uk]⪰0\begin{bmatrix}
v_k & 1\\
1 & u_k
\end{bmatrix}
\succeq0
⇓\Downarrow
全局协作SDP\text{全局协作SDP}
⇓\Downarrow
X^=Z(1:2,3:end)\hat X=Z(1:2,3:end)

第 07 章完成。下一章进入：

```
08_拓展方向_unknownP0_unknownBeta_NLOS_realTest.md
```

---


进入08_拓展方向_unknownP0_unknownBeta_NLOS_realTest.mdShow moreShow less

---


我会进入第 08 章，把前面刻意排除出主线的内容整理成“拓展方向库”。这一章会明确区分：哪些适合写进论文展望，哪些可作为后续算法扩展，哪些暂时只做风险说明。

---


08_拓展方向_unknownP0_unknownBeta_NLOS_realTest
0. 本章定位
第 02–07 章已经形成第一版主线：
RSS模型→距离反演→乘性误差→相对误差准则→LSRE→SDP/SDR→非协作LSRE-SDP→协作LSRE-SDP\text{RSS模型}
\rightarrow
\text{距离反演}
\rightarrow
\text{乘性误差}
\rightarrow
\text{相对误差准则}
\rightarrow
\text{LSRE}
\rightarrow
\text{SDP/SDR}
\rightarrow
\text{非协作LSRE-SDP}
\rightarrow
\text{协作LSRE-SDP}
但第一版主线做了很多理想化假设：

P0P_0 已知；

β\beta 或 PLE 已知；

锚节点位置精确已知；

只有 log-normal shadowing，没有显式 NLOS 偏置；

没有单独建模多径；

主要做 MATLAB 仿真；

使用集中式 CVX/SDP；

第一版不做真实硬件实验；

第一版不处理不同节点发射功率不一致；

第一版不处理 BLE/WiFi/ZigBee 设备差异。

这些假设是为了让毕业设计第一版形成清晰闭环，而不是说这些问题不重要。本章的任务就是把这些“暂时不做但必须保留”的内容整理成知识库拓展方向，服务三类用途：

论文中的“局限性与展望”；

答辩时老师追问；

后续如果继续扩展项目，可以知道从哪里接上。

用户原始知识库要求也明确规定：unknown P0P_0、unknown β\beta/PLE、NLOS、anchor uncertainty、real field test、mixed SDP-SOCP 等内容作为拓展方向，不直接混入第一版主线，但必须保留在知识库中。

1. 为什么需要拓展方向
1.1 人话解释
第一版算法的目标是做出一个可解释、可推导、可实现、可验证的主线闭环。它不是要一次性解决 RSS 定位所有现实问题。
RSS 定位之所以难，不仅因为模型非凸，还因为现实环境会破坏模型假设。例如：

发射功率不一定知道；

不同节点的发射功率可能不一样；

路径损耗指数 β\beta 会随环境变化；

锚点位置可能有测量误差；

墙体遮挡会造成 NLOS 偏置；

多径会让 RSS 波动不再服从简单高斯阴影模型；

真实设备 RSS 采样会有硬件差异、天线方向性和校准问题。

如果把这些全部放进第一版主线，问题会变成：
定位+参数估计+鲁棒优化+硬件实验+设备标定+非凸联合求解\text{定位}
+
\text{参数估计}
+
\text{鲁棒优化}
+
\text{硬件实验}
+
\text{设备标定}
+
\text{非凸联合求解}
这会导致毕业设计主线失焦。
所以本项目第一版应该坚持：
P0,β,d0,锚点位置已知\boxed{
P_0,\beta,d_0,\text{锚点位置已知}
}
然后把更复杂的现实因素作为拓展方向逐层保留。
1.2 拓展方向与主线的关系
拓展方向是否进入第一版主线是否进入知识库作用unknown P0P_0否是论文展望、算法扩展unknown β\beta/PLE否是参数敏感性、未来工作锚点位置误差否是现实误差来源NLOS否是鲁棒定位方向多径否是无线环境复杂性说明真实实验不复现是实验充分性参考BLE/WiFi/ZigBee不实现是应用背景与硬件扩展mixed SDP-SOCP不作为主方法是对比/拓展优化路线CRLB可选是性能下界材料分布式/低复杂度否是大规模网络拓展
1.3 文献共同结论
8 篇文献卡片中，拓展方向主要来自以下几类材料：

Shi 2020：unknown transmit power 下的 LSRE-SDP，是 unknown P0P_0 拓展最直接来源；但它主要是非协作单源定位，不直接覆盖本项目协作主线。

Vaghefi/Gholami/Buehrer/Ström：协作 RSS 定位中考虑未知发射功率，提供协作 SDP 建模和未知功率框架，但不是 LSRE/LARE 方法。

Li 2023 mixed SDP-SOCP：面向 unknown transmit powers 的协作定位，使用 mixed SDP-SOCP，可作为优化路线拓展和 baseline。

Ding 2022：有真实实验和 unknown L0L_0 相关基线，可作为非协作真实实验与参考参数未知的材料来源。

开题报告参考文献：已经列出 NLOS RSS 定位、减轻环境与终端差异影响、2024 experimental validation 等方向，可作为论文展望中的相关工作线索，但具体内容需要后续核对原文。

2. 未知发射功率 / unknown P0P_0
2.1 现实意义
2.1.1 人话解释
第一版主线假设 P0P_0 已知。这里的 P0P_0 表示参考距离 d0d_0 处的接收功率。它等价于系统已经完成了发射功率和参考路径损耗的标定。
但现实中，P0P_0 不一定已知，原因包括：

发射节点功率未知；

节点电池电量变化导致发射功率漂移；

不同硬件设备发射功率不同；

天线方向性导致实际接收功率变化；

环境改变导致参考路径损耗不稳定；

多个未知节点可能各自有不同发射功率。

因此 unknown P0P_0 是 RSS 定位走向真实系统时非常自然的拓展方向。
Shi 2020 的文献卡片明确指出，该论文核心就是“未知发射功率条件下的 RSS 单源定位问题”，采用指数变换、LSRE 相对误差准则、复合变量和 SDR/SDP 凸松弛。
2.1.2 与第一版主线的差异
第一版已知 P0P_0 时，RSS 反演距离是已知量：
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
其中 PiP_i 是测量值，P0,β,d0P_0,\beta,d_0 都是已知参数。
如果 P0P_0 未知，那么：
d~i\tilde d_i
本身也未知。这样就不能像第 06、07 章那样先把 RSS 直接反演成已知距离观测量，再构造 LSRE-SDP。

2.2 数学困难
2.2.1 原始模型
RSS 模型：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
其中：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
第一版中：
P0 已知,x 未知P_0 \text{ 已知},\quad \mathbf{x}\text{ 未知}
unknown P0P_0 拓展中：
P0 未知,x 未知P_0 \text{ 未知},\quad \mathbf{x}\text{ 未知}
因此优化变量变成：
(x,P0)(\mathbf{x},P_0)
2.2.2 距离反演失效
已知 P0P_0 时：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
是已知常量。
未知 P0P_0 时：
d~i(P0)=d010P0−Pi10β\tilde d_i(P_0)
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
变成 P0P_0 的函数，不再是已知输入。
这会破坏第 06 章非协作 LSRE-SDP 的核心形式：
∑i(uid~i2+d~i2vi)\sum_i
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
\right)
因为 d~i\tilde d_i 不再是常量，目标函数会引入新的非线性耦合。
2.2.3 指数变量耦合
常见处理是定义：
r=10P010βr=10^{\frac{P_0}{10\beta}}
dˉi=10Pi10β\bar d_i=10^{\frac{P_i}{10\beta}}
当 d0=1d_0=1 时，可得到类似：
rdˉi=diξi\frac{r}{\bar d_i}=d_i\xi_i
其中：
ξi=10−ni10β\xi_i=10^{-\frac{n_i}{10\beta}}
Shi 2020 卡片中明确给出 unknown P0P_0 下的核心模型：
rdˉi=diξi\frac{r}{\bar d_i}=d_i\xi_i
并指出其引入 g=1/rg=1/r、y=gxy=gx、Z=zzTZ=zz^T 等复合变量来构造 LSRE-SDP。
2.2.4 新增变量导致的复杂性
unknown P0P_0 会引入：
r=10P010βr=10^{\frac{P_0}{10\beta}}
或：
g=1rg=\frac{1}{r}
这会让位置变量和功率变量耦合：
gxg\mathbf{x}
因此需要定义复合变量：
y=gx\mathbf{y}=g\mathbf{x}
再构造：
z=[yg]\mathbf{z}=
\begin{bmatrix}
\mathbf{y}\\
g
\end{bmatrix}
以及：
Z=zzTZ=\mathbf{z}\mathbf{z}^T
这和第一版已知 P0P_0 的 ZZ 矩阵不同。

2.3 文献解决思路
2.3.1 Shi 2020：unknown P0P_0 的 LSRE-SDP
Shi 2020 是 unknown P0P_0 拓展中最直接的文献来源。其核心特点：

非协作单源定位；

P0P_0 与位置 x\mathbf{x} 联合估计；

使用 RSS 指数变换得到乘性模型；

构造 LSRE 目标；

引入 g=1/rg=1/r、y=gx\mathbf{y}=g\mathbf{x}；

使用 SDR/SDP 求解；

可恢复 x^\hat{\mathbf{x}} 和 P^0\hat P_0。

卡片也明确建议：unknown P0P_0 联合估计、复合变量技巧、P^0\hat P_0 恢复公式等内容可选保留为拓展，但不进入第一版主线。
2.3.2 Vaghefi 等：协作 unknown transmit powers
Vaghefi 等文献关注协作 RSS 定位中各未知节点发射功率未知的问题。它包含非协作与协作两部分，协作中多个 source nodes 联合估计，并把 P0P_0 作为 nuisance parameter 或不同节点的未知发射功率处理。该文献不是 LSRE/LARE 方法，而是 ML 近似、一阶 Taylor 变换和 SDP 松弛路线。
它对本项目的价值是：

提供 unknown transmit power 下协作定位建模模板；

提供 source-anchor 和 source-source RSS 框架；

可作为未来“协作 + unknown P0P_0”扩展参考；

不适合作为第一版 LSRE 主线。

2.3.3 Li 2023：mixed SDP-SOCP
Li 2023 处理的是 RSS 协作定位中节点发射功率未知且各节点功率不同的问题，采用 Taylor 展开、SDR 和 SOCP 得到 mixed SDP-SOCP 凸问题。该文献卡片明确指出：它可作为方法对比或实验设计依据，但不直接作为本项目主线算法核心公式来源，因为本项目主线假设 P0P_0 已知且使用相对误差准则。
2.3.4 本项目可借鉴路线
【综合推断】如果后续扩展 unknown P0P_0，可以分三步：
第一步：先实现 非协作 unknown P0P_0 LSRE-SDP，参考 Shi 2020。
第二步：再研究 协作 unknown P0P_0，参考 Vaghefi 或 Li 的协作变量结构。
第三步：最后考虑 每个未知节点不同 P0jP_{0j}，即 heterogeneous transmit power。

2.4 与主线的关系
2.4.1 为什么第一版不做
unknown P0P_0 不进入第一版主线，原因是：

第一版主线已经包含非协作和协作 LSRE-SDP；

unknown P0P_0 会改变 RSS 反演距离定义；

SDP 变量结构会变化；

需要同时恢复位置和发射功率；

协作场景下不同节点 P0jP_{0j} 会让模型更复杂；

容易导致毕业设计范围过大。

Shi 2020 卡片也明确把 unknown transmit power 作为“可选/拓展”，并指出本项目第一版暂定 P0P_0 已知，因此不能原封不动作为第一版主算法。
2.4.2 可以写进论文的位置
适合放在：

第二章相关工作；

第三章模型假设说明；

第五章总结与展望；

答辩问答准备。

可以写成：

本文第一版假设参考功率 P0P_0 已知，即系统已经完成基础标定。若 P0P_0 未知，则 RSS 反演距离不再是常量，定位问题需要同时估计位置与发射功率。已有研究可通过引入指数变量和复合变量构造 unknown P0P_0 下的 LSRE-SDP，该方向可作为后续扩展。

3. 未知路径损耗指数 β\beta / PLE
3.1 现实意义
3.1.1 人话解释
路径损耗指数 β\beta 描述信号随距离衰减的速度。它和环境强相关：

空旷空间中 β\beta 较小；

室内墙体、遮挡、家具密集时 β\beta 可能变大；

不同楼层、走廊、实验室环境的 β\beta 可能不同；

真实系统中 β\beta 往往需要标定。

第一版主线假设 β\beta 已知，相当于默认环境已经校准。
但真实系统中，β\beta 估计错误会直接影响距离反演：
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
如果 β\beta 偏小或偏大，所有距离观测都会系统性偏差。
3.1.2 文献关系
Shi 2020 卡片中记录：其模型中 β\beta 作为已知参数，但真实实验中先用测量估计 PLE 后用于定位；同时卡片指出真实实验的 PLE 估计方法未说明，只给出若干估计结果，因此该部分复现需要谨慎。
Vaghefi 等卡片中也说明主要算法假设 PLE 已知或有估计值，并讨论 PLE 不准确会影响性能；卡片最终摘要指出 PLE 误差会显著降低性能。
3.2 数学困难
3.2.1 β\beta 在指数分母中
RSS 反演距离：
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
如果 β\beta 是未知变量，则：
d~i(β)\tilde d_i(\beta)
不是常量，而是未知变量的非线性指数函数。
原本 LSRE-SDP 的目标：
uid~i2+d~i2vi\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
在 d~i\tilde d_i 为常量时是线性的；但若 β\beta 未知，目标变成：
uid0210P0−Pi5β+d0210P0−Pi5βvi\frac{u_i}{d_0^2 10^{\frac{P_0-P_i}{5\beta}}}
+
d_0^2 10^{\frac{P_0-P_i}{5\beta}}v_i
这不再是标准 SDP。
3.2.2 P0P_0 与 β\beta 可能耦合
RSS 模型：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
若 P0P_0 和 β\beta 都未知，则二者会共同影响 RSS 预测值：
P0−10βlog⁡10diP_0
-
10\beta\log_{10}d_i
某些情况下，P0P_0 偏移和 β\beta 偏移可能互相补偿，导致参数辨识困难。
3.2.3 优化问题不再是简单 SDP
unknown β\beta 可能需要：

网格搜索 β\beta；

交替优化 x\mathbf{x} 和 β\beta；

先标定 β\beta，再定位；

使用非凸迭代方法；

引入鲁棒区间 β∈[βmin⁡,βmax⁡]\beta\in[\beta_{\min},\beta_{\max}]。

这些方法会破坏第一版“单次 CVX 求解 SDP”的简洁性。
3.3 可能解决思路
路线 1：离线标定
先用已知位置节点采样 RSS，拟合：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
得到：
β^\hat\beta
再把 β^\hat\beta 作为已知参数代入主算法。
这是最适合第一版论文表述的现实解释：

本文假设 P0P_0 与 β\beta 经过离线标定已知。

路线 2：网格搜索
给定候选集合：
β∈{β1,β2,…,βL}\beta\in\{\beta_1,\beta_2,\dots,\beta_L\}
对每个 βl\beta_l 运行一次 LSRE-SDP，选择残差最小者。
缺点是计算量乘以 LL。
路线 3：交替优化
固定 β\beta，求 x\mathbf{x}；
固定 x\mathbf{x}，更新 β\beta。
重复直到收敛。
缺点是可能依赖初始化，不再是纯凸优化。
路线 4：鲁棒优化
假设：
β∈[βmin⁡,βmax⁡]\beta\in[\beta_{\min},\beta_{\max}]
构造对最坏 β\beta 的鲁棒定位目标。
这比较复杂，不建议本科毕业设计第一版实现。
3.4 与主线的关系
【综合推断】unknown β\beta 比 unknown P0P_0 更不适合进入第一版主线。原因是 unknown P0P_0 至少已经有 Shi 2020 的 LSRE-SDP 复合变量路线，而 unknown β\beta 会让指数变换本身依赖未知变量，直接破坏 LSRE-SDP 的线性目标结构。
论文中可写为：

本文假设路径损耗指数 β\beta 已通过先验标定获得。实际场景中 β\beta 会随环境变化，估计误差会影响 RSS 到距离的反演精度。后续可研究 β\beta 不确定条件下的鲁棒 LSRE-SDP 或联合估计算法。

4. 锚点位置误差 / anchor uncertainty
4.1 现实意义
4.1.1 人话解释
第一版假设锚点位置完全准确：
ai 已知且无误差\mathbf{a}_i \text{ 已知且无误差}
但现实中，锚点位置可能来自：

人工测量；

GPS；

建筑平面图；

机器人部署；

前期定位算法。

这些位置本身可能有误差。
如果锚点位置有误差，实际锚点位置应写成：
aitrue=ai+Δai\mathbf{a}_i^{true}
=
\mathbf{a}_i+\Delta \mathbf{a}_i
其中 ai\mathbf{a}_i 是系统认为的锚点位置，Δai\Delta \mathbf{a}_i 是未知误差。
4.1.2 对 RSS 定位的影响
真实距离应为：
di=∥x−aitrue∥=∥x−(ai+Δai)∥d_i
=
\|\mathbf{x}-\mathbf{a}_i^{true}\|
=
\|\mathbf{x}-(\mathbf{a}_i+\Delta\mathbf{a}_i)\|
但第一版算法使用：
∥x−ai∥\|\mathbf{x}-\mathbf{a}_i\|
因此会产生系统误差。
4.2 数学困难
如果把 Δai\Delta\mathbf{a}_i 作为未知变量，那么每条距离变成：
di=∥x−ai−Δai∥d_i
=
\|\mathbf{x}-\mathbf{a}_i-\Delta\mathbf{a}_i\|
如果 Δai\Delta\mathbf{a}_i 没有约束，问题不可辨识：未知节点位置和锚点误差可以互相补偿。
因此必须加入误差模型，例如：
∥Δai∥≤ρi\|\Delta\mathbf{a}_i\|\le \rho_i
或：
Δai∼N(0,Σai)\Delta\mathbf{a}_i\sim\mathcal{N}(0,\Sigma_{a_i})
这会引入鲁棒优化或随机优化。
4.3 文献关系
当前 8 篇主卡片中，大多数文献默认锚点位置精确已知。Shi 2020 卡片明确写到锚点位置误差未考虑，第一版可不考虑。
开题报告参考文献列表中提到一篇 2024 年的 “Experimental validation of cooperative RSS-based localization with unknown transmit power, path loss exponent, and precise anchor location”，题名显示其涉及 unknown transmit power、path loss exponent 和 precise anchor location，但当前知识库没有该论文的施工级卡片，因此不能在本章编造其具体方法，只能作为后续待读文献。
4.4 可能解决思路
路线 1：锚点误差敏感性实验
在仿真中人为加入：
aiused=aitrue+Δai\mathbf{a}_i^{used}
=
\mathbf{a}_i^{true}
+
\Delta\mathbf{a}_i
其中：
Δai∼N(0,σa2I)\Delta\mathbf{a}_i\sim\mathcal{N}(0,\sigma_a^2I)
然后观察 RMSE 随 σa\sigma_a 的变化。
这是最简单的扩展实验，不需要改变算法。
路线 2：鲁棒 SDP
假设：
∥Δai∥≤ρi\|\Delta\mathbf{a}_i\|\le \rho_i
构造最坏情况下的约束或目标函数。
这会显著增加推导难度。
路线 3：联合估计锚点误差
同时估计：
x,Δai\mathbf{x},\Delta\mathbf{a}_i
但需要强先验，否则问题不可辨识。
4.5 与主线的关系
【综合推断】锚点位置误差不应进入第一版主算法，但可以作为论文展望中的“模型假设局限”：

本文默认锚节点位置准确。实际部署中，锚点坐标可能存在测量误差，该误差会通过距离模型传播到定位结果。后续可研究锚点位置不确定条件下的鲁棒 LSRE-SDP 或误差敏感性分析。

5. NLOS 与多径
5.1 NLOS 的现实意义
NLOS 是 Non-Line-of-Sight，即非视距传播。
在 NLOS 环境中，信号不是沿直线路径传播，而是经过墙体、人体、家具或障碍物遮挡、反射、绕射后到达接收节点。
这会造成 RSS 出现额外衰减。简单模型可以写成：
Pi=P0−10βlog⁡10did0−bi+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
-
b_i
+
n_i
其中：
bi≥0b_i\ge0
表示 NLOS 额外损耗。
如果使用原始模型：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
算法会把额外损耗误认为“距离更远”，导致距离反演偏大。
5.2 多径的现实意义
多径是指信号通过多条路径到达接收端，导致 RSS 波动、衰落和干涉。
多径不一定只是固定偏置，它可能随位置、方向、时间快速变化。
简单 log-normal shadowing 模型把环境随机性合并进 nin_i，但没有单独区分：

阴影衰落；

NLOS 偏置；

多径小尺度衰落；

硬件噪声。

5.3 文献关系
Shi 2020 卡片明确指出，论文未来工作包括未考虑 multipath 和 NLOS，需要修改 measurement model，增加 additional path loss term，并扩展为缓解 multipath/NLOS effects。
开题报告参考文献中也列出了“非视距环境下基于二阶锥规划的 RSS 定位算法”和“减轻环境和终端差异影响的无线定位方法”等相关工作，说明 NLOS 和环境差异是项目后续可引用的现实问题线索。
5.4 数学困难
5.4.1 NLOS 偏置不是零均值
第一版假设：
ni∼N(0,σ2)n_i\sim\mathcal{N}(0,\sigma^2)
如果 NLOS 有额外损耗：
bi≥0b_i\ge0
则整体误差：
−bi+ni-b_i+n_i
不是零均值高斯噪声。
RSS 反演后：
d~i=di⋅10bi−ni10β\tilde d_i
=
d_i
\cdot
10^{\frac{b_i-n_i}{10\beta}}
如果 bi>0b_i>0，则：
d~i\tilde d_i
系统性偏大。
5.4.2 NLOS 链路需要识别或鲁棒处理
若不知道哪些边是 NLOS，就需要：

识别 NLOS 边；

给 NLOS 边较低权重；

用鲁棒损失函数；

引入稀疏异常项；

采用混合 LOS/NLOS 模型。

这些都会改变目标函数。
5.4.3 多径可能不是简单加性偏置
多径可能造成 RSS 波动，不能简单用：
bi≥0b_i\ge0
表示。真实模型可能需要：

经验测量；

位置指纹；

时间平均；

多通道频率特征；

设备标定。

5.5 可能解决思路
路线 1：NLOS 偏置项
引入：
bi≥0b_i\ge0
模型：
Pi=P0−10βlog⁡10did0−bi+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
-
b_i
+
n_i
如果认为只有少数链路 NLOS，可以假设：
b\mathbf{b}
是稀疏的。
目标中加入：
λ∥b∥1\lambda\|\mathbf{b}\|_1
这会形成鲁棒/稀疏定位问题。
路线 2：边权重抑制
给每条边一个置信权重：
wiw_i
目标变为：
∑iwi(uid~i2+d~i2vi)\sum_i
w_i
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
\right)
疑似 NLOS 边给较小权重。
路线 3：异常边剔除
先运行一次 LSRE-SDP，计算每条边残差。若某些边残差异常大，则剔除后重新求解。
路线 4：鲁棒损失函数
将平方型或线性和式目标换成 Huber、ℓ1\ell_1 或 capped loss。
但这会带来新的优化问题，未必还能保持标准 SDP。
5.6 与主线的关系
【综合推断】NLOS 和多径是非常适合写入论文展望的内容，但不适合第一版实现。原因是：

第一版主要验证相对误差准则；

NLOS 需要额外误差模型；

多径需要硬件或更复杂统计模型；

若引入鲁棒项，会改变 SDP 推导；

仿真实验参数也需要新增 NLOS 比例、NLOS 偏置分布、多径模型等。

论文可以写成：

本文仅考虑 log-normal shadowing 下的 RSS 测量误差，未显式建模 NLOS 和多径效应。实际环境中，NLOS 会引入额外路径损耗，使 RSS 反演距离产生系统偏差。后续可通过引入稀疏 NLOS 偏置、鲁棒权重或异常链路剔除机制，扩展 LSRE-SDP 在复杂传播环境下的适用性。

6. 真实实验验证
6.1 现实意义
仿真实验可以控制：

节点位置；

P0P_0；

β\beta；

噪声标准差；

通信半径；

Monte Carlo 次数。

但真实实验中，这些都不一定可控。
真实实验的价值是验证算法在真实 RSS 数据上的可用性，尤其是：

RSS 是否符合 log-normal shadowing；

P0,βP_0,\beta 标定是否可行；

设备 RSS 噪声是否稳定；

多径和 NLOS 是否严重；

算法对真实环境误差是否鲁棒。

6.2 文献关系
Shi 2020 卡片记录其真实实验在室内学生实验室进行，房间尺寸为 7.2×22.23 m27.2\times22.23\text{ m}^2，但设备细节和 PLE 估计方法不充分，因此本项目不建议直接复现。
Shi 2020 卡片还明确把“真实实验拓扑和参数”列为可选保留，把“真实实验复现”列为第一版应剔除内容，原因是论文未给设备细节且本项目可能无硬件。
Ding 2022 卡片中也记录其有实验室测试，可作为真实实验参考，但不是 LSRE/LARE 主线文献。
6.3 真实实验需要什么
如果后续要做真实实验，至少需要：

若干无线节点；

能读取 RSS/RSSI；

固定锚节点位置；

可移动目标节点；

精确测量真实坐标；

采集多组 RSS 样本；

标定 P0P_0；

标定 β\beta；

判断 LOS/NLOS；

做数据清洗和平均。

6.4 真实实验流程建议
Step 1：设备选择
可选：

WiFi RSSI；

BLE RSSI；

ZigBee RSSI；

UWB 不适合作为 RSS 主线，因为 UWB 通常偏 TOA/TDOA。

Step 2：标定 P0P_0
在参考距离 d0=1 md_0=1\text{ m} 处采样 RSS：
P0≈1T∑t=1TP(t)P_0\approx \frac{1}{T}\sum_{t=1}^{T}P(t)
Step 3：标定 β\beta
在若干已知距离 dld_l 处采样 RSS：
Pl=P0−10βlog⁡10dld0+nlP_l=P_0-10\beta\log_{10}\frac{d_l}{d_0}+n_l
用线性回归估计：
Pl−P0=−10βlog⁡10dld0+nlP_l-P_0=-10\beta \log_{10}\frac{d_l}{d_0}+n_l
Step 4：采集定位数据
固定锚点，放置未知节点于若干测试点，记录：
PijP_{ij}
Step 5：运行算法
使用：
d~ij=d010P0−Pij10β\tilde d_{ij}=d_0 10^{\frac{P_0-P_{ij}}{10\beta}}
然后运行非协作或协作 LSRE-SDP。
Step 6：评价误差
计算：
ej=∥x^j−xjtrue∥e_j=\|\hat{\mathbf{x}}_j-\mathbf{x}_j^{true}\|
并统计 mean、median、RMSE、CDF。
6.5 第一版为什么不做真实实验
第一版不做真实实验的理由：

本项目核心是算法设计，不是硬件系统搭建；

真实 RSS 数据采集需要设备、场地、时间；

需要标定 P0,βP_0,\beta；

多径和 NLOS 会引入额外变量；

设备 RSSI 接口和采样频率存在不确定性；

若真实实验失败，可能反而影响主线完整性。

【综合推断】本科毕业设计第一版用仿真实验完全合理；真实实验作为展望即可。如果老师要求提高实验可信度，可以补充“半真实数据”或“参数敏感性实验”，不一定做硬件。

7. BLE / WiFi / ZigBee 拓展
7.1 人话解释
本项目主线说的是 RSS/RSSI 定位，不绑定具体无线技术。实际 RSS 可以来自：

WiFi；

BLE；

ZigBee；

LoRa；

cellular；

其他低功耗无线模块。

不同技术的 RSSI 采样方式不同，但路径损耗模型形式可以类似：
P=P0−10βlog⁡10(d/d0)+nP=P_0-10\beta\log_{10}(d/d_0)+n
因此算法层面可以迁移。
7.2 技术差异
技术优点风险WiFi设备普遍、RSSI 易获取多径严重、AP 功率不一定可控BLE低功耗、适合室内 beaconRSSI 波动较大、方向性明显ZigBeeWSN 背景匹配设备获取和开发门槛较高LoRa远距离低功耗RSS 与距离关系更粗糙Cellular覆盖广基站参数和控制权不足
7.3 与主线关系
主线中的 PiP_i 可以理解为任意设备测得的 RSS/RSSI，只要经过标定能对应到：
P0,β,d0P_0,\beta,d_0
即可。
但不同技术会影响：

P0P_0 标定；

β\beta 取值；

RSS 噪声分布；

NLOS 和多径程度；

采样平均策略；

硬件一致性。

7.4 论文写法建议
【综合推断】毕业论文中不需要深入写 BLE/WiFi/ZigBee 协议细节，只要写：

本文方法不依赖特定无线硬件，理论上适用于能提供 RSS/RSSI 测量的 WiFi、BLE、ZigBee 等低成本无线网络。但不同硬件平台的发射功率、天线增益和 RSSI 采样特性不同，实际应用前需要进行 P0P_0 和 β\beta 标定。

8. mixed SDP-SOCP 拓展
8.1 人话解释
前面主线使用 SDP，因为 LSRE-SDP 的关键约束包括：
Z⪰0Z\succeq0
以及：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq0
但某些定位问题也可以写成 SOCP，或者同时包含 SDP 和 SOCP 约束。这就是 mixed SDP-SOCP。
SOCP 通常比 SDP 轻量，但表达能力不如 SDP。mixed SDP-SOCP 试图在表达能力和计算复杂度之间折中。
8.2 文献关系
Li 2023 文献卡片明确将其定位为：RSS 协作定位中发射功率未知且各节点功率不同，采用 Taylor 展开、SDR 和 SOCP 形成 mixed SDP-SOCP 凸问题；它可作为协作定位的 SDP/SOCP 框架参考和 baseline，但不作为本项目主线算法依据。
Tomic 2015 也提供了非协作 SOCP 与协作 SDP 的凸松弛框架，可被本项目作为传统凸松弛路线材料。
8.3 与 LSRE-SDP 的关系
LSRE-SDP 的目标来自：
uid~i2+d~i2vi\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2v_i
并用 Schur LMI 表示：
vi≥1uiv_i\ge\frac{1}{u_i}
这天然适合 SDP/LMI 表达。
mixed SDP-SOCP 主要适合：

unknown transmit power；

平方距离辅助变量；

范数约束；

部分二阶锥可表达的距离约束；

部分半正定约束。

8.4 第一版为什么不做
第一版不做 mixed SDP-SOCP，原因是：

主线已经采用 Wang 2019 的 LSRE-SDP；

mixed SDP-SOCP 对应的目标函数不是 LSRE/LARE；

实现复杂度更高；

对本科毕业设计而言，会分散主线；

可以作为对比或展望，不必实现。

8.5 可写入论文的内容
可写成：

除 SDP 松弛外，RSS 定位中还存在 SOCP 及 mixed SDP-SOCP 凸松弛路线。相关研究可在未知发射功率或协作定位条件下构造混合锥优化问题。本文聚焦于相对误差准则下的 LSRE-SDP，未进一步实现 mixed SDP-SOCP，后续可将其作为低复杂度或 unknown transmit power 场景下的扩展方向。

9. CRLB 与性能下界拓展
9.1 人话解释
CRLB 是 Cramér-Rao Lower Bound，即无偏估计器理论上能达到的最小方差下界。
在定位问题中，CRLB 可以回答：

在给定噪声模型、节点布局和参数条件下，再好的算法理论上误差也不可能低于多少？

它不是定位算法本身，而是性能 benchmark。
9.2 文献关系
Shi 2020 卡片中把 CRLB 列为可选 benchmark，并说明其论文实验比较了 LSRE-SDP、ANLS-SDP、Three-Step-SOCP 和 CRLB。
Li 2023 卡片也明确包含 CRLB 推导，可作为本项目 CRLB 参考。
9.3 第一版是否需要 CRLB
第一版可以不实现 CRLB，原因是：

CRLB 推导需要 Fisher 信息矩阵；

非协作和协作 CRLB 形式不同；

unknown P0P_0、unknown β\beta 会改变参数向量；

本项目核心是算法设计和仿真对比；

只比较 LS、Ouyang-SDP、LSRE-SDP 已经足够支撑实验。

但论文中可以提：

CRLB 可作为后续性能分析的理论下界。

10. 第一版不实现这些拓展的统一理由
10.1 不是不重要，而是要控制范围
第一版不实现 unknown P0P_0、unknown β\beta、NLOS、anchor uncertainty、real field test、mixed SDP-SOCP，并不是因为它们没有价值，而是因为第一版必须先完成：
主线理论+主线算法+主线仿真\text{主线理论}
+
\text{主线算法}
+
\text{主线仿真}
如果第一版同时引入所有拓展，会导致：

模型过于复杂；

推导过长；

代码难以调试；

实验变量过多；

论文主线不清晰。

10.2 各拓展不实现的理由表
拓展方向第一版不实现原因保留方式unknown P0P_0改变距离反演和 SDP 变量结构未来工作 / Shi 2020 参考unknown β\beta指数项依赖未知变量，破坏 SDP 线性结构参数敏感性 / 展望锚点位置误差需要鲁棒优化或联合估计局限性说明NLOS需要额外偏置模型或异常边识别展望多径需要更复杂无线信道模型或真实数据展望真实实验需要硬件、场地和标定实验局限性BLE/WiFi/ZigBee需要设备协议和采样接口应用拓展mixed SDP-SOCP不是 LSRE 主线，增加实现复杂度相关工作 / 对比方向CRLB推导复杂，不影响算法实现闭环可选 benchmark
10.3 论文中的边界声明
可以写：

为突出相对误差准则在 RSS 乘性误差模型下的作用，本文第一阶段假设参考功率、路径损耗指数和锚点位置均已知，并主要在仿真环境下验证非协作与协作 LSRE-SDP 算法。未知发射功率、路径损耗指数不确定、NLOS、多径和真实硬件实验等问题将在后续工作中进一步研究。

11. 可写入论文展望的内容
11.1 展望 1：unknown P0P_0 的 LSRE-SDP
可以写：

后续可研究参考功率 P0P_0 未知条件下的相对误差定位方法。由于 P0P_0 未知时 RSS 反演距离不再是已知量，需要引入发射功率指数变量及复合位置变量，将位置估计与功率估计联合建模，并通过 SDR/SDP 进行求解。

11.2 展望 2：unknown β\beta / PLE 不确定
可以写：

本文假设路径损耗指数 β\beta 已知。实际环境中 β\beta 与传播场景密切相关，估计误差会造成距离反演偏差。后续可研究 PLE 不确定条件下的鲁棒 LSRE-SDP，或通过离线标定、网格搜索和交替优化实现位置与 PLE 的联合估计。

11.3 展望 3：NLOS 和多径鲁棒定位
可以写：

在 NLOS 或多径环境中，RSS 测量会产生额外路径损耗和非高斯误差，导致现有 log-normal shadowing 模型失配。后续可引入稀疏 NLOS 偏置、鲁棒损失函数或异常链路检测机制，提高算法在复杂室内环境下的可靠性。

11.4 展望 4：锚点位置不确定
可以写：

本文默认锚节点位置精确已知。实际部署中，锚点坐标可能存在测量误差。后续可考虑锚点位置误差有界或服从高斯分布的情况，构造鲁棒半定规划定位算法。

11.5 展望 5：真实实验与设备标定
可以写：

本文主要通过 MATLAB 仿真验证算法性能。后续可基于 BLE、WiFi 或 ZigBee 平台采集真实 RSSI 数据，完成 P0P_0 和 β\beta 标定，并进一步验证 LSRE-SDP 在真实室内环境中的定位精度。

11.6 展望 6：低复杂度与分布式求解
可以写：

协作 LSRE-SDP 需要求解全局 SDP，计算复杂度随未知节点数量和测量边数增加而上升。后续可研究 SOCP 近似、分布式优化或 ADMM 框架，以提高大规模 WSN 场景下的计算效率。

12. 后续如果真的扩展，推荐优先级
12.1 优先级排序
【综合推断】如果毕业设计后期还有时间，拓展优先级建议如下：
优先级拓展理由1β\beta 参数敏感性实验不改算法，只改仿真参数2P0P_0 参数敏感性实验不改算法，只观察失配影响3unknown P0P_0 非协作 LSRE-SDP有 Shi 2020 可参考4NLOS 偏置仿真实验可先只做误差影响，不改算法5锚点误差敏感性实验可先做仿真扰动6mixed SDP-SOCP baseline实现成本较高7真实实验成本最高，不建议本科第一版硬做8unknown P0+βP_0+\beta 联合估计难度最大
12.2 最小扩展实验建议
如果只想增强论文“完整性”，不改 solver，可以做三组敏感性实验：
实验 A：P0P_0 失配
算法使用：
P0used=P0true+ΔP0P_0^{used}=P_0^{true}+\Delta P_0
扫描：
ΔP0∈{−5,−3,−1,0,1,3,5} dB\Delta P_0\in\{-5,-3,-1,0,1,3,5\}\text{ dB}
观察 RMSE。
实验 B：β\beta 失配
算法使用：
βused=βtrue+Δβ\beta^{used}=\beta^{true}+\Delta \beta
扫描：
Δβ∈{−0.5,−0.25,0,0.25,0.5}\Delta\beta\in\{-0.5,-0.25,0,0.25,0.5\}
观察 RMSE。
实验 C：NLOS 偏置影响
随机选择一部分边加入额外损耗：
bi∼U(bmin⁡,bmax⁡)b_i\sim \mathcal{U}(b_{\min},b_{\max})
模型：
Pi=P0−10βlog⁡10(di/d0)−bi+niP_i=P_0-10\beta\log_{10}(d_i/d_0)-b_i+n_i
观察 RMSE 随 NLOS 比例变化。
这些实验不需要改 LSRE-SDP，只是在测量生成阶段改变数据。

13. 与代码架构的关系
13.1 第一版代码不改的部分
当前第一版代码继续保持：

```
cfg.model.P0cfg.model.betacfg.model.d0
```

为已知常量。
非协作与协作 solver 仍然使用：

```
dtilde = d0 .* 10.^((P0 - rss) ./ (10 * beta));
```

13.2 可预留的配置字段
可以预留但不启用：

```
cfg.ext.enable_unknown_p0 = false;cfg.ext.enable_unknown_beta = false;cfg.ext.enable_nlos_bias = false;cfg.ext.enable_anchor_uncertainty = false;cfg.ext.enable_real_data = false;
```

13.3 参数失配实验配置
可以加入：

```
cfg.exp.p0_mismatch_list = [-5 -3 -1 0 1 3 5];cfg.exp.beta_mismatch_list = [-0.5 -0.25 0 0.25 0.5];cfg.exp.nlos_ratio_list = [0 0.1 0.2 0.3];
```

但这属于增强实验，不是主线必须内容。
13.4 unknown P0P_0 solver 未来接口
未来可以新增：

```
solve_noncoop_unknown_p0_lsre_sdp.m
```

输出：

```
sol.x_estsol.P0_estsol.status
```

协作 unknown P0P_0 可新增：

```
solve_coop_unknown_p0_lsre_sdp.m
```

但这不进入第一版实现。

14. 本章知识点之间的递进关系
本章递进链条如下：
第一版主线假设\text{第一版主线假设}
P0,β,ai 已知；无NLOS；仿真验证P_0,\beta,\mathbf{a}_i\text{ 已知；无NLOS；仿真验证}
⇓\Downarrow
现实问题出现\text{现实问题出现}
P0 未知, β 未知, ai 有误差, NLOS/多径, 真实设备差异P_0\text{ 未知},\ \beta\text{ 未知},\ \mathbf{a}_i\text{ 有误差},\ \text{NLOS/多径},\ \text{真实设备差异}
⇓\Downarrow
RSS反演距离不再可靠\text{RSS反演距离不再可靠}
d~=d010(P0−P)/(10β)\tilde d=d_0 10^{(P_0-P)/(10\beta)}
⇓\Downarrow
需要新增变量或鲁棒模型\text{需要新增变量或鲁棒模型}
P0,β,bi,ΔaiP_0,\beta,b_i,\Delta \mathbf{a}_i
⇓\Downarrow
原有LSRE-SDP结构被改变\text{原有LSRE-SDP结构被改变}
⇓\Downarrow
第一版不实现，但作为展望保留\text{第一版不实现，但作为展望保留}

15. 待核对问题

Shi 2020 的 unknown P0P_0 SDP 公式编号需要最终核对。
当前知识库只保留其思想链条：rr、gg、y=gx\mathbf{y}=g\mathbf{x}、Z=zzTZ=zz^T。正式论文若引用公式，应回到原文确认编号。

unknown P0P_0 下是否保留 d0d_0。
很多文献仿真取 d0=1d_0=1，公式中可能省略 d0d_0。本项目若统一模型，应明确 d0d_0 是否被吸收进 rr。

unknown β\beta 是否有直接 LSRE-SDP 文献。
当前卡片只说明 PLE uncertainty 是未来方向或实验敏感性问题，未提供完整 unknown β\beta LSRE-SDP 推导，不能编造。

锚点位置误差的具体算法来源不足。
当前 8 篇核心卡片多数默认锚点位置精确。开题报告中出现 2024 experimental validation 相关参考，但尚未做施工级卡片，需要后续精读。

NLOS 模型不能随意写死。
可以写额外损耗 bi≥0b_i\ge0 作为常见建模方式，但如果要实现，需要明确 bib_i 的分布、比例和识别方法。

多径是否等价于 log-normal shadowing。
不能简单等价。第一版 log-normal shadowing 只是统计近似，不代表已完整处理多径。

真实实验设备细节缺失。
Shi 2020 有真实实验，但设备细节和 PLE 估计方法不足，不适合直接复现。

BLE/WiFi/ZigBee 不能写成算法已验证。
除非本项目实际采集这些设备数据，否则只能作为可迁移应用场景。

mixed SDP-SOCP 不是 LSRE 主线。
Li 2023 可作为 baseline 或拓展，但其核心目标不是 LSRE/LARE，论文中不能混写成“本文主方法的直接来源”。

CRLB 是否实现需要取舍。
若论文篇幅有限，可只作为相关工作和性能下界说明，不实现。





---


Pasted text.txtDocument我已经写完前八章，你从第九章开始，启动最大思考强度和时间以及最大输出长度Show moreShow less

---


我会直接生成第九章“实验验证体系知识库”，把前八篇卡片中与仿真实验、真实实验、参数扫描、评价指标、对比算法、可复现实验风险相关的信息重新合成为主题级知识。



是，上一条应该是只发出了开头，正文没出来。下面直接补上第九章。
09_实验验证体系知识库

本章目标：把 8 篇文献卡片中的实验信息打散重组为“实验验证体系”，用于后续毕业论文实验设计、项目实现文档和结果分析。这里不按论文逐篇复述，而是按实验目的、实验变量、指标体系、对比算法和结论模式来组织。
本章依据你的知识库构建要求：第 9 步需要整理区域大小、节点数量、锚节点部署、未知节点部署、P0P_0、β\beta、σ\sigma、MC 次数、通信半径、对比算法、RMSE、NRMSE、runtime、CRLB、真实实验和常见趋势。

1. 实验验证的共同目标
1.1 人话解释
实验验证不是简单地“跑几张图”，而是要回答毕业设计中几个核心问题：

RSS 定位为什么难？

传统 LS / LLS / WLS / ML / SDP 方法在什么条件下会退化？

相对误差准则是否真的适合 RSS 的乘性误差结构？

LSRE-SDP 在非协作场景下是否优于传统方法？

协作 LSRE-SDP 是否能利用 source-source 测量改善定位？

噪声、锚节点数量、未知节点数量、通信半径、锚点部署方式分别如何影响定位精度？

SDP 方法精度更高的代价是否是运行时间变长？

CRLB 能否作为理论性能下界说明算法还有多少提升空间？

【综合推断】本项目的实验验证体系应该分成三层：
第一层是正确性验证：确认 RSS 生成、距离反演、LSRE-SDP 求解和 RMSE 计算流程能跑通。
第二层是性能验证：通过噪声强度、锚节点数量、目标节点数量、通信半径等参数扫描，验证主方法优于基线方法。
第三层是解释性验证：通过 CRLB、runtime、拓扑图、连通性统计、凸包内外测试等内容，解释为什么方法有效、什么时候失效、代价是什么。
1.2 数学表达
定位实验的基本结构可以抽象为：
Generate network→Generate RSS measurements→Run algorithms→Evaluate errors→Average over Monte Carlo runs.\text{Generate network}
\rightarrow
\text{Generate RSS measurements}
\rightarrow
\text{Run algorithms}
\rightarrow
\text{Evaluate errors}
\rightarrow
\text{Average over Monte Carlo runs}.
给定第 mm 次 Monte Carlo 实验中第 jj 个未知节点真实位置 xj(m)\mathbf{x}_{j}^{(m)} 和估计位置 x^j(m)\hat{\mathbf{x}}_{j}^{(m)}，常用 RMSE 为：
RMSE=1McNs∑m=1Mc∑j=1Ns∥x^j(m)−xj(m)∥2.\mathrm{RMSE}
=
\sqrt{
\frac{1}{M_c N_s}
\sum_{m=1}^{M_c}
\sum_{j=1}^{N_s}
\left\|
\hat{\mathbf{x}}_{j}^{(m)}
-
\mathbf{x}_{j}^{(m)}
\right\|^2
}.
其中：

McM_c：Monte Carlo 次数；

NsN_s：未知节点数量；

非协作单目标时 Ns=1N_s=1；

协作多目标时 Ns=NN_s=N 或 MM，具体符号取决于文献。

如果需要归一化误差，则可写为：
NRMSE=1McNs∑m=1Mc∑j=1Ns∥x^j(m)−xj(m)∥2Dnorm.\mathrm{NRMSE}
=
\frac{
\sqrt{
\frac{1}{M_c N_s}
\sum_{m=1}^{M_c}
\sum_{j=1}^{N_s}
\left\|
\hat{\mathbf{x}}_{j}^{(m)}
-
\mathbf{x}_{j}^{(m)}
\right\|^2
}
}{
D_{\mathrm{norm}}
}.
其中 DnormD_{\mathrm{norm}} 可以是区域尺度、网络边长、节点坐标均方尺度或文献自定义归一化常数。不同文献归一化方式可能不同，若卡片未提供具体定义，应标注“待核对”。
1.3 文献共同结论
几类实验目标在文献中反复出现：

噪声扫描：验证阴影噪声 σ\sigma 增大时定位误差如何上升。

锚节点数量扫描：验证锚点越多是否定位越准。

未知节点数量扫描：协作定位中，目标节点增多可能带来更多 target-target 链路。

通信半径扫描：验证协作图从稀疏到近似全连接时性能变化。

部署方式对比：规则/不规则、凸包内/凸包外、角点/边界/随机部署都会影响定位精度。

算法对比：LSRE-SDP / SDPRSS / SDP / SOCP / LLS / WLS / ML / CRLB 等。

runtime 对比：说明 SDP 精度提升伴随更高计算量。

真实实验：少数文献包含真实 RSS 测量，但本项目第一版不应强行实现。

2. 常见仿真场景
2.1 非协作单目标定位场景
人话解释
非协作实验中，一个未知节点只依靠多个锚节点的 RSS 测量定位。未知节点之间没有互相通信，也没有 source-source RSS 边。
这是最适合本科毕业设计第一阶段实现的实验，因为变量少、边结构简单、结果容易解释。
数学表达
设未知节点为：
x∈R2\mathbf{x}\in\mathbb{R}^2
锚节点为：
ai∈R2,i=1,…,M\mathbf{a}_i\in\mathbb{R}^2,\quad i=1,\dots,M
非协作 RSS 测量为：
Pi=P0−10βlog⁡10∥x−ai∥d0+ni.P_i
=
P_0
-
10\beta\log_{10}\frac{\|\mathbf{x}-\mathbf{a}_i\|}{d_0}
+
n_i.
如果 P0,β,d0P_0,\beta,d_0 已知，则可反演距离观测：
d~i=d010P0−Pi10β=diεi.\tilde d_i
=
d_0
10^{\frac{P_0-P_i}{10\beta}}
=
d_i\varepsilon_i.
文献关系

Wang 2019 的主线方法提供了 LSRE-SDP 的非协作与协作框架，卡片中明确其核心模型为 log-normal shadowing 到乘性距离模型，并给出 5 锚、20 源、100×100 m2100\times100\text{ m}^2、β=4\beta=4、σ=1∼6 dB\sigma=1\sim6\text{ dB}、300 次蒙特卡洛等实验设置。

Ouyang 2010 的 SDPRSS 实验中，非协作部分包含 RMSE vs σ\sigma、RMSE vs 锚节点数量、凸包内外几何布局影响等，是本项目非协作基线实验的重要参考。

Shi 2020 虽然研究 unknown P0P_0，但其实验设置中包含 2D2D、[−50,50]2 m2[-50,50]^2\text{ m}^2、P0=40 dBmP_0=40\text{ dBm}、d0=1 md_0=1\text{ m}、β=4\beta=4、σ=1∼6 dB\sigma=1\sim6\text{ dB}、MC=3000、CVX+SeDuMi 等内容，可作为非协作实验参数参考。

对毕业设计的作用
非协作实验应该作为本项目的第一组正式实验，用来证明：

RSS 乘性误差下，简单 LS / LLS 不够稳健；

LSRE-SDP 在中高噪声下更有优势；

锚节点数量增加会改善定位；

凸包外或几何条件差时，基于相对误差和 SDP 松弛的方法更值得使用。

2.2 协作多目标定位场景
人话解释
协作定位中，不止一个未知节点。未知节点不仅可以听到锚节点的 RSS，还可以听到其他未知节点的 RSS。这样网络里出现两类边：

source-anchor 边；

source-source 边。

协作的核心价值是：当锚点少、噪声大、某些未知节点离锚点较远时，未知节点之间的相互测量可以补充信息。
数学表达
设未知节点为：
xj∈R2,j=1,…,N\mathbf{x}_j\in\mathbb{R}^2,\quad j=1,\dots,N
锚节点为：
ai∈R2,i=1,…,M\mathbf{a}_i\in\mathbb{R}^2,\quad i=1,\dots,M
source-anchor 距离：
dijA=∥xj−ai∥,i∈Aj.d_{ij}^{A}
=
\|\mathbf{x}_j-\mathbf{a}_i\|,
\quad i\in\mathcal{A}_j.
source-source 距离：
dijB=∥xj−xi∥,i∈Bj.d_{ij}^{B}
=
\|\mathbf{x}_j-\mathbf{x}_i\|,
\quad i\in\mathcal{B}_j.
协作 RSS 测量统一写成：
Pij=P0−10βlog⁡10dijd0+nij.P_{ij}
=
P_0
-
10\beta\log_{10}\frac{d_{ij}}{d_0}
+
n_{ij}.
RSS 反演后：
d~ij=dijεij.\tilde d_{ij}
=
d_{ij}\varepsilon_{ij}.
文献关系
Ouyang 2010 明确把 SDPRSS 扩展到协作场景，并用 A,B,CA,B,C 等边集合表示 BN-RN 和 BN-BN 测量；其关键图表中包含协作 NRMSE vs σ\sigma、NRMSE vs 通信半径 RR、NRMSE vs RN 数量、随机网络平均 NRMSE 等实验。
Tomic / Li 类文献强调协作定位中的通信半径和邻居集定义，实验中出现 100×100 m2100\times100\text{ m}^2、N=5∼20N=5\sim20、M=5∼20M=5\sim20、Rc=50∼110 mR_c=50\sim110\text{ m}、σ=1∼9 dB\sigma=1\sim9\text{ dB}、Monte Carlo 5000 次、NRMSE、CRLB、Bias、CPU time 等设置。
对毕业设计的作用
协作实验应该作为本项目的第二阶段验证，用来证明：

source-source 边能改善定位；

通信半径越大，边越多，定位越准；

当通信半径达到某个阈值后，网络接近全连接，继续增大半径的收益变小；

协作 SDP 的计算量高于非协作，需要 runtime 或复杂度解释。

2.3 规则网络、不规则网络与凸包内外场景
人话解释
RSS 定位不是只受算法影响，还强烈受几何布局影响。锚点如果围住未知节点，定位通常更稳定；未知节点如果落在锚点凸包外，误差容易放大。不规则网络、有空洞、有节点簇时，协作定位也会更难。
数学表达
可以用锚节点凸包来描述几何好坏：
x∈conv{a1,…,aM}\mathbf{x}\in \mathrm{conv}\{\mathbf{a}_1,\dots,\mathbf{a}_M\}
表示未知节点在锚点凸包内部；
x∉conv{a1,…,aM}\mathbf{x}\notin \mathrm{conv}\{\mathbf{a}_1,\dots,\mathbf{a}_M\}
表示未知节点在凸包外部。
【综合推断】凸包外实验适合用来展示“普通线性化方法对几何条件敏感，而 SDP/相对误差方法更稳健”。
文献关系
Ouyang 2010 的关键图表清单中明确包含三种 BN 几何位置：较好几何、非中心位置、凸包外位置，并指出凸包外场景中 LLS 极差，SDP 也较差，而 SDPRSS 和 ML 更稳定。
对毕业设计的作用
本项目可以设置一个补充实验：

规则锚点：四角或圆周；

随机未知节点：多数在凸包内；

特殊未知节点：放到凸包外；

比较 LS / LLS / SDP / LSRE-SDP 的 RMSE。

该实验不一定作为主实验，但非常适合论文结果分析和老师提问时说明“几何布局影响”。

3. 常见参数设置总表
下表不是要求完全照搬，而是把文献中的常见参数整理成知识库。后续项目实现文档应从中筛选一组适合本科算力和论文篇幅的参数。
参数类别常见取值文献关系对本项目建议空间维度2D多数文献主推 2D，3D 通常称可扩展第一版只做 2D区域大小100×100 m2100\times100\text{ m}^2Wang 2019 / Li 类协作实验常见可作为协作主场景区域大小[−50,50]×[−50,50] m2[-50,50]\times[-50,50]\text{ m}^2Shi 2020 仿真设置可作为非协作拓展场景圆形锚点半径20 m20\text{ m}Ouyang 2010 非协作圆形 RN 部署可用于复现式实验d0d_01 m1\text{ m}多数 RSS 文献采用统一设为 1 mP0/L0P_0/L_0P0=−40 dBmP_0=-40\text{ dBm}、40 dBm40\text{ dBm}、L0=40 dBL_0=40\text{ dB} 等不同文献 RSS/path-loss 符号不同必须统一符号，避免 dBm/dB 混淆β/γ\beta/\gamma3 或 4Ouyang 常用 γ=3\gamma=3，Wang/Shi 常见 β=4\beta=4主线建议 β=4\beta=4，对比可设 3σ\sigma1∼6 dB1\sim6\text{ dB}Wang/Shi/Ding 常见主线必做σ\sigma1∼9 dB1\sim9\text{ dB}Li / mixed SDP-SOCP 类实验拓展实验可做锚节点数4、5、6、8、10、12、16、20多文献扫描主线建议 4/8/12/16未知节点数非协作 1；协作 10、20、30Ouyang/Wang/Li 类协作实验本科实现建议 5/10/15/20通信半径全连接或 R=8∼15R=8\sim15、Rc=50∼110 mR_c=50\sim110\text{ m}Ouyang / Li 类协作实验主线必做通信半径扫描Monte Carlo 次数100、300、1000、3000、5000、10000、50000文献差异很大本科建议 smoke=1~5，正式=50~300，论文说明算力限制SolverCVX + SeDuMi / SDPT3Shi 明确 CVX+SeDuMi；多文献使用 CVX项目用 MATLAB/CVX，solver 可选 SDPT3指标RMSE、NRMSE、CRLB、runtime、bias、CDF多文献共同出现主线至少 RMSE + runtime，CRLB 可选增强
【综合推断】本科毕业设计不应该盲目追求 3000、5000、50000 次 Monte Carlo。更合理的是：先保证算法正确和结果趋势清晰，再根据算力设置 Mc=50∼300M_c=50\sim300，论文中说明文献使用更高 MC 次数，而本项目受限于 CVX 求解时间采用较小次数。

4. 实验类型
4.1 RMSE vs 噪声强度
人话解释
这是最重要的实验。RSS 模型中的阴影噪声越大，定位误差越大。如果相对误差准则真的适合乘性误差，那么它应该在中高噪声下比普通 LS / LLS / 传统 SDP 更稳。
数学表达
扫描：
σdB∈{1,2,3,4,5,6}\sigma_{\mathrm{dB}}
\in
\{1,2,3,4,5,6\}
或拓展为：
σdB∈{1,2,…,9}.\sigma_{\mathrm{dB}}
\in
\{1,2,\dots,9\}.
每个 σ\sigma 下重复 McM_c 次：
RMSE(σ)=1McNs∑m=1Mc∑j=1Ns∥x^j(m)(σ)−xj(m)∥2.\mathrm{RMSE}(\sigma)
=
\sqrt{
\frac{1}{M_cN_s}
\sum_{m=1}^{M_c}
\sum_{j=1}^{N_s}
\|
\hat{\mathbf{x}}_{j}^{(m)}(\sigma)
-
\mathbf{x}_{j}^{(m)}
\|^2
}.
文献共同结论

σ\sigma 增大时，所有算法误差都会上升。

LS / LLS 这类线性化方法在高噪声下退化更明显。

SDP / SDPRSS / LSRE-SDP 通常更稳定。

CRLB 也随 σ\sigma 上升。

高噪声是展示相对误差准则优势的关键场景。

Ouyang 2010 的关键图表总结中特别指出，平均 RMSE vs σ\sigma 是展示 SDPRSS 优于 general SDP 的核心对比图，高噪声是展示相对误差优势的关键实验。
对毕业设计的作用
本项目第一组正式实验建议设为：
σdB=[1,2,3,4,5,6].\sigma_{\mathrm{dB}}=[1,2,3,4,5,6].
对比算法：

LS / LLS；

传统 SDP 或 Ouyang SDPRSS；

非协作 LSRE-SDP；

协作 LSRE-SDP；

可选 CRLB。

输出图：

RMSE vs σ\sigma；

可选 runtime vs σ\sigma。

4.2 RMSE vs 锚节点数量
人话解释
锚节点越多，定位信息越充分。这个实验回答“锚点数量增加是否能提高定位精度，以及提高到什么程度后收益变小”。
数学表达
扫描：
M∈{4,8,12,16,20}M
\in
\{4,8,12,16,20\}
或：
M∈{5,10,15,20}.M
\in
\{5,10,15,20\}.
固定：
σdB=3 或 4 dB.\sigma_{\mathrm{dB}}=3\text{ 或 }4\text{ dB}.
计算：
RMSE(M).\mathrm{RMSE}(M).
文献共同结论

锚节点数量增加通常降低 RMSE。

锚节点从很少增加到中等数量时提升明显。

达到一定数量后，边际收益递减。

锚点少时，协作定位或 SDP 方法的优势更明显。

Li / mixed SDP-SOCP 类卡片中总结：锚点数 >10>10 后边际效用递减，同时协作定位在高噪声、少锚点时显著优于非协作。
对毕业设计的作用
本项目第二组正式实验建议设为：
M=[4,8,12,16,20],σ=3 dB 或 4 dB.M=[4,8,12,16,20],
\quad
\sigma=3\text{ dB 或 }4\text{ dB}.
锚点部署方式可以先采用边界均匀部署，避免随机性过强。

4.3 RMSE vs 未知节点数量
人话解释
这个实验主要服务协作定位。未知节点越多，一方面待估变量变多，问题规模更大；另一方面 source-source 测量边也可能更多，协作信息更丰富。因此目标节点数量对误差的影响不是单纯“越多越差”。
数学表达
扫描未知节点数量：
Ns∈{5,10,15,20}N_s
\in
\{5,10,15,20\}
或：
Ns∈{10,20,30}.N_s
\in
\{10,20,30\}.
若通信半径固定为 RcR_c，则 source-source 边数量大致随节点密度增加而增加：
∣B∣=#{(i,j):∥xi−xj∥≤Rc, i<j}.|\mathcal{B}|
=
\#\{(i,j):\|\mathbf{x}_i-\mathbf{x}_j\|\le R_c,\ i<j\}.
评价：
RMSE(Ns),runtime(Ns),∣B∣(Ns).\mathrm{RMSE}(N_s),
\quad
\mathrm{runtime}(N_s),
\quad
|\mathcal{B}|(N_s).
文献共同结论
Li / Tomic 类协作实验中，目标节点数量增加时，协作方法性能可能改善，因为更多 target-target 链路提供了额外约束；但计算复杂度也会增加。
对毕业设计的作用
本项目第三组正式实验可以设置为：
Ns=[5,10,15,20],M=8 或 12,Rc固定,σ=3 或 4 dB.N_s=[5,10,15,20],
\quad
M=8\text{ 或 }12,
\quad
R_c固定,
\quad
\sigma=3\text{ 或 }4\text{ dB}.
建议同时记录：

RMSE；

平均 source-source 边数；

平均孤立节点数量；

runtime。

【综合推断】只画 RMSE vs 未知节点数量可能解释不充分，必须同时统计边数或平均节点度，否则读者无法判断性能变化是由“协作信息变多”还是“变量变多”造成的。

4.4 RMSE vs 通信半径
人话解释
通信半径决定哪些节点之间有 RSS 测量。半径太小，图可能断开，某些节点无法被有效定位；半径变大，边变多，定位更准；半径足够大后，网络接近全连接，继续增大收益有限。
数学表达
source-anchor 边：
Aj={i:∥xj−ai∥≤Rc}.\mathcal{A}_j
=
\{i:\|\mathbf{x}_j-\mathbf{a}_i\|\le R_c\}.
source-source 边：
Bj={i:∥xj−xi∥≤Rc, i>j}.\mathcal{B}_j
=
\{i:\|\mathbf{x}_j-\mathbf{x}_i\|\le R_c,\ i>j\}.
扫描：
Rc∈{R1,R2,…,RK}.R_c
\in
\{R_1,R_2,\dots,R_K\}.
评价：
RMSE(Rc),∣A∣(Rc),∣B∣(Rc),connectedness(Rc).\mathrm{RMSE}(R_c),
\quad
|\mathcal{A}|(R_c),
\quad
|\mathcal{B}|(R_c),
\quad
\text{connectedness}(R_c).
文献共同结论
Ouyang 2010 的协作实验中，通信范围 RR 增大时，节点获得更多信息，CRLB 下降，SDPRSS 稳定改善。
Li / mixed SDP-SOCP 类卡片中也明确：RcR_c 增大带来性能改善，但网络几乎全连接后改进不明显。
对毕业设计的作用
本项目第四组正式实验建议设为：
Rc=[0.2L,0.3L,0.4L,0.5L,0.6L,0.8L,1.0L]R_c
=
[0.2L,0.3L,0.4L,0.5L,0.6L,0.8L,1.0L]
其中 LL 是正方形区域边长。
如果区域为 15×15 m215\times15\text{ m}^2，可以设：
Rc=[2.5,3.5,4.5,5.5,6.5,8.0,10.0] m.R_c=[2.5,3.5,4.5,5.5,6.5,8.0,10.0]\text{ m}.
如果区域为 100×100 m2100\times100\text{ m}^2，可以设：
Rc=[30,40,50,60,70,80,100] m.R_c=[30,40,50,60,70,80,100]\text{ m}.
【综合推断】通信半径实验必须同时输出连通性统计，否则只看 RMSE 曲线会掩盖“某些节点因为没有足够边而不可定位”的问题。

4.5 锚点部署方式对比
人话解释
锚点部署方式会显著影响定位性能。相同数量的锚点，如果都挤在一侧，定位效果会差；如果分布在区域边界或四角，通常效果更好。
常见部署方式

四角锚点
锚点位于正方形四个角点。

边界均匀锚点
锚点均匀放在区域边界。

圆形部署
锚点均匀分布在圆周上，常用于非协作几何分析。

随机部署
锚点随机分布，适合统计平均性能。

规则 vs 不规则网络
规则网络节点均匀，不规则网络可能有空洞、簇、边缘节点。

数学表达
锚点几何对 Fisher 信息矩阵、CRLB 和优化问题条件数都会产生影响。直观上，锚点方向向量如果分布更均匀，则定位约束更稳定。
令方向向量为：
ui=x−ai∥x−ai∥.\mathbf{u}_i
=
\frac{\mathbf{x}-\mathbf{a}_i}{\|\mathbf{x}-\mathbf{a}_i\|}.
如果 ui\mathbf{u}_i 方向覆盖充分，位置估计更稳定；如果方向集中，定位问题更病态。
文献关系
Ouyang 2010 中 regular / irregular 网络结构被单独作为拓扑图和性能对比内容，指出 irregular 网络更困难，拓扑会影响 SDPRSS、SDP、MDS 和 ML refinement 的表现。
对毕业设计的作用
本项目可以设置锚点部署实验：

部署 A：四角；

部署 B：边界均匀；

部署 C：随机；

部署 D：偏置部署，即锚点集中在一侧。

指标：
RMSE,runtime,失败率,平均锚点可见数.\mathrm{RMSE},
\quad
\mathrm{runtime},
\quad
\text{失败率},
\quad
\text{平均锚点可见数}.
【综合推断】如果论文篇幅有限，锚点部署方式对比可以作为第四或第五组实验；如果已经有噪声、锚点数、目标数、通信半径四组实验，则部署方式可以放到附加实验或结果讨论中。

4.6 runtime 对比
人话解释
SDP 方法通常比 LS / LLS 慢。毕业设计不能只说“我的方法更准”，还要说“它为什么更慢、慢多少、是否值得”。
数学表达
记录每种方法单次求解时间：
Tmethod=1Mc∑m=1McTmethod(m).T_{\mathrm{method}}
=
\frac{1}{M_c}
\sum_{m=1}^{M_c}
T_{\mathrm{method}}^{(m)}.
也可以记录总时间：
Ttotal=∑m=1McT(m).T_{\mathrm{total}}
=
\sum_{m=1}^{M_c}
T^{(m)}.
文献共同结论
Li / mixed SDP-SOCP 类卡片中 runtime 与复杂度被作为实验项，指出 LLS 最快但精度最差，FCUP 相比 SDP-Tomic 和 SOCP-U 有计算效率优势。
Shi 2020 卡片也指出 LSRE-SDP 性能好，但复杂度略高于 ANLS-SDP。
对毕业设计的作用
本项目 runtime 实验建议只做轻量版：
方法预期速度预期精度是否主线LS / LLS快较差基线WLS快到中等中等可选Ouyang / SDPRSS中等到慢较好基线非协作 LSRE-SDP慢好主线协作 LSRE-SDP最慢通常最好主线ML-True慢且依赖初值理想参考可选
【综合推断】runtime 不宜作为最核心图，但应至少在结果表中给出，防止老师质疑 SDP 方法计算量。

4.7 真实实验
人话解释
真实实验指用实际设备采集 RSS，而不是仿真生成 RSS。真实实验能增强论文说服力，但会引入硬件、环境、多径、NLOS、标定、设备型号等额外复杂性。
文献关系
Shi 2020 卡片中包含真实实验，场景为室内学生实验室，并说明真实实验可作为“实验充分性”参考，但设备细节不足。
Ding 2022 类文献也包含真实实验，但本项目第一版主线主要是 MATLAB/CVX 数值仿真，不应强行加入真实硬件采集。
对毕业设计的作用
真实实验在本项目中建议定位为：

论文展望；

拓展方向；

与仿真实验对比的未来工作；

不作为第一版实现目标。

【综合推断】本科项目如果时间有限，不做真实实验是合理的。只要仿真实验覆盖噪声、锚点、目标数、通信半径、部署方式和 runtime，已经能支撑“算法设计”类毕业设计。

5. 对比算法体系
5.1 对比算法的层级
实验对比算法应分层，不应乱放。
第一层：传统低复杂度基线
LS / LLS
作用：说明传统线性化方法简单但高噪声下不稳定。
特点：

速度快；

实现简单；

对 RSS 距离反演误差敏感；

可能受几何布局影响明显。

WLS
作用：说明加入权重可以改善普通 LS，但不能根本解决乘性误差和非凸性。
特点：

比 LS 更合理；

需要权重设计；

若权重依赖错误噪声模型，效果有限。

第二层：传统凸松弛基线
general SDP / SDP-Minimax / SDPRSS
作用：和本项目 LSRE-SDP 同属 SDP 路线，是最重要的强基线之一。
Ouyang 2010 的最终摘要卡片明确其主线价值是支撑“RSS 乘性误差 → 相对比值残差 → SDR/SDP → MATLAB/CVX 实现”，并可进入代码的部分包含 SDPRSS、general SDP、LLS/MDS/ML baseline、RMSE/NRMSE 实验。
SOCP / mixed SDP-SOCP
作用：作为凸优化路线中的另一类方法，适合说明“不是只有 SDP 一条路”。
Tomic / Li 类卡片中列出 SDP-Tomic、SOCP-U、FCUP、混合 SDP-SOCP 等作为协作定位重要 baseline。
第三层：主线方法
非协作 LSRE-SDP
作用：验证相对误差准则在单目标 RSS 定位中的效果。
协作 LSRE-SDP
作用：验证 source-source RSS 边能进一步提升定位精度。
第四层：理论或理想参考
ML-True
使用真实位置作为初始点的 ML refinement。它不是现实可用算法，而是性能参考。
CRLB
理论性能下界，用来说明算法距离最优估计还有多远。

5.2 本项目建议采用的最小对比组合
【综合推断】为了保证本科毕业设计工作量可控，建议采用以下最小组合：
非协作实验
方法是否必须作用LS / LLS必须传统低复杂度基线Ouyang SDPRSS 或传统 SDP建议强基线非协作 LSRE-SDP必须本项目主线CRLB可选理论参考ML-True可选理想参考
协作实验
方法是否必须作用非协作 LSRE-SDP 逐点估计必须证明协作是否带来提升协作 LSRE-SDP必须本项目主线SDP-Tomic / SDPRSS cooperative建议强基线LLS / MDS可选传统基线CRLB可选理论参考

6. 评价指标体系
6.1 RMSE
人话解释
RMSE 是最核心指标，表示平均定位误差。单位通常是米。
数学表达
非协作：
RMSE=1Mc∑m=1Mc∥x^(m)−x(m)∥2.\mathrm{RMSE}
=
\sqrt{
\frac{1}{M_c}
\sum_{m=1}^{M_c}
\|
\hat{\mathbf{x}}^{(m)}
-
\mathbf{x}^{(m)}
\|^2
}.
协作：
RMSE=1McN∑m=1Mc∑j=1N∥x^j(m)−xj(m)∥2.\mathrm{RMSE}
=
\sqrt{
\frac{1}{M_cN}
\sum_{m=1}^{M_c}
\sum_{j=1}^{N}
\|
\hat{\mathbf{x}}_j^{(m)}
-
\mathbf{x}_j^{(m)}
\|^2
}.
对毕业设计的作用
必须实现。

6.2 NRMSE
人话解释
NRMSE 是归一化 RMSE，用于不同网络尺度之间比较。
数学表达
NRMSE=RMSEDnorm.\mathrm{NRMSE}
=
\frac{\mathrm{RMSE}}{D_{\mathrm{norm}}}.
DnormD_{\mathrm{norm}} 需要明确。可以选择区域边长 LL、区域对角线、平均真实距离等。
待核对
不同文献 NRMSE 定义可能不同，卡片没有统一给出所有文献的归一化方式。正式论文中如果使用 NRMSE，必须写清楚自己的定义。

6.3 CRLB
人话解释
CRLB 是理论下界，不是算法。它告诉我们在给定噪声和网络几何下，任何无偏估计器理论上不可能低于多少误差。
数学表达
设参数向量为：
θ=[x1T,…,xNT]T.\boldsymbol{\theta}
=
[\mathbf{x}_1^T,\dots,\mathbf{x}_N^T]^T.
Fisher 信息矩阵为：
J(θ).\mathbf{J}(\boldsymbol{\theta}).
CRLB 为：
cov(θ^)⪰J−1(θ).\mathrm{cov}(\hat{\boldsymbol{\theta}})
\succeq
\mathbf{J}^{-1}(\boldsymbol{\theta}).
位置误差下界可写为：
CRLBpos=tr(J−1).\mathrm{CRLB}_{\mathrm{pos}}
=
\sqrt{\mathrm{tr}(\mathbf{J}^{-1})}.
文献关系
Ouyang 2010 的关键公式清单包含非协作 FIM、RMSE CRLB、噪声/PLE 影响和网络尺度影响等内容。
对毕业设计的作用
CRLB 是加分项，不是第一版必须项。
【综合推断】如果时间不足，应先完成 RMSE 和 runtime；CRLB 可以在论文中作为“理论性能参考”，实现上可以只做非协作 CRLB 或引用文献趋势。

6.4 runtime / CPU time
人话解释
runtime 说明算法成本。尤其 SDP/CVX 求解很慢，必须给出基本时间对比，哪怕只是在同一台机器上的平均运行时间。
数学表达
Tˉ=1Mc∑m=1McT(m).\bar T
=
\frac{1}{M_c}
\sum_{m=1}^{M_c}T^{(m)}.
对毕业设计的作用
建议在最终实验表中加入：
方法平均 RMSE平均 runtime备注

6.5 CDF / error distribution
人话解释
CDF 能展示误差分布，而不只是平均值。比如两个算法 RMSE 接近，但一个算法偶尔有很大误差，CDF 能看出来。
数学表达
单次定位误差：
ej(m)=∥x^j(m)−xj(m)∥.e_{j}^{(m)}
=
\|
\hat{\mathbf{x}}_{j}^{(m)}
-
\mathbf{x}_{j}^{(m)}
\|.
经验 CDF：
FE(t)=1McN∑m,j1(ej(m)≤t).F_E(t)
=
\frac{1}{M_cN}
\sum_{m,j}
\mathbf{1}(e_j^{(m)}\le t).
对毕业设计的作用
CDF 可作为补充图，不建议一开始就做。

7. 常见实验结论模式
7.1 噪声增大，所有方法误差上升
人话解释
RSS 噪声越大，距离反演越不准，定位误差自然变大。
论文写法模板
随着 σdB\sigma_{\mathrm{dB}} 增大，所有算法的 RMSE 均呈上升趋势。这说明 RSS 阴影噪声是影响定位精度的主要因素之一。

7.2 相对误差 / LSRE 类方法在中高噪声下更稳
人话解释
RSS 转换到距离域后误差是乘性的。距离越大，绝对误差可能越大。相对误差更符合这种结构，因此在噪声较大时更有优势。
论文写法模板
在低噪声区域，各方法差距较小；随着噪声增强，传统 LS/LLS 方法误差增长更快，而 LSRE-SDP 保持更稳定的性能。这与 RSS 距离反演后的乘性误差结构一致。

7.3 锚点越多，误差越低，但边际收益递减
人话解释
一开始锚点少，增加锚点能明显改善定位。但锚点足够多后，信息已经比较充分，再增加锚点提升有限。
论文写法模板
锚节点数量增加时，RMSE 整体下降；当锚节点数量超过一定值后，曲线下降变缓，说明锚点数量的边际收益递减。

7.4 通信半径越大，协作定位越好，但全连接后趋于饱和
人话解释
通信半径决定边数量。边越多，约束越多，定位越准。但如果图已经几乎全连接，继续增加半径不会带来新信息。
论文写法模板
随着通信半径 RcR_c 增大，source-anchor 和 source-source 可用边数量增加，协作定位误差下降。当 RcR_c 增大到网络接近全连接后，RMSE 改善趋于平缓。

7.5 协作定位在少锚点、高噪声时更有价值
人话解释
如果锚点很多，非协作已经能定位得不错，协作提升有限。如果锚点少或噪声大，未知节点之间互相测量能提供额外信息，协作优势更明显。
论文写法模板
在锚节点较少或噪声较高的条件下，协作 LSRE-SDP 相比非协作逐节点估计具有更明显的 RMSE 改善，说明 source-source RSS 测量能够有效补充锚节点信息。

7.6 规则拓扑优于不规则拓扑
人话解释
规则网络几何更均匀，定位约束更稳定。不规则网络可能有空洞、节点聚集、边缘节点，导致误差变大。
论文写法模板
规则部署下算法误差整体较低；不规则部署下，由于节点分布不均和部分区域约束不足，RMSE 上升。该现象说明定位算法性能不仅取决于噪声和算法，也受到网络几何结构影响。

7.7 SDP 精度高，但 runtime 更高
人话解释
SDP 是凸优化，解更稳，但求解矩阵变量和 LMI 约束需要更多时间。
论文写法模板
与 LS/LLS 相比，LSRE-SDP 的运行时间更长，但定位误差明显更低。该结果体现了精度与复杂度之间的权衡。

8. 对后续项目实验设计的启发
8.1 建议的正式实验包
【综合推断】本项目最终实验不宜太散，建议设计成“四主一辅”结构。
实验 1：RMSE vs 噪声强度
目的：验证抗噪声性能。
固定：
M=8 或 12,Ns=10,Rc固定,β=4,d0=1.M=8\text{ 或 }12,\quad
N_s=10,\quad
R_c固定,\quad
\beta=4,\quad
d_0=1.
扫描：
σ=[1,2,3,4,5,6] dB.\sigma=[1,2,3,4,5,6]\text{ dB}.
输出：

RMSE vs σ\sigma；

runtime 表；

可选 CRLB。

实验 2：RMSE vs 锚节点数量
目的：验证锚节点数量影响。
固定：
σ=3 dB 或 4 dB,Ns=10,Rc固定.\sigma=3\text{ dB 或 }4\text{ dB},
\quad
N_s=10,
\quad
R_c固定.
扫描：
M=[4,8,12,16,20].M=[4,8,12,16,20].
输出：

RMSE vs MM；

可选平均可见锚点数。

实验 3：RMSE vs 未知节点数量
目的：验证协作网络规模影响。
固定：
M=8 或 12,σ=3 dB,Rc固定.M=8\text{ 或 }12,
\quad
\sigma=3\text{ dB},
\quad
R_c固定.
扫描：
Ns=[5,10,15,20].N_s=[5,10,15,20].
输出：

RMSE vs NsN_s；

runtime vs NsN_s；

平均 source-source 边数。

实验 4：RMSE vs 通信半径
目的：验证协作图连通性影响。
固定：
M=8,Ns=10,σ=3 或 4 dB.M=8,
\quad
N_s=10,
\quad
\sigma=3\text{ 或 }4\text{ dB}.
扫描：
Rc=[R1,…,RK].R_c=[R_1,\dots,R_K].
输出：

RMSE vs RcR_c；

平均边数 vs RcR_c；

孤立节点数 vs RcR_c。

辅助实验：锚点部署方式对比
目的：验证几何布局影响。
部署：

四角锚点；

边界均匀锚点；

随机锚点；

偏置锚点。

输出：

RMSE；

拓扑图；

误差分布。

8.2 建议的最小可交付实验
如果时间或 CVX 速度有限，最小可交付版本应包含：

非协作 RMSE vs σ\sigma；

非协作 RMSE vs 锚节点数量；

协作 RMSE vs 通信半径；

协作 vs 非协作对比；

runtime 表。

【综合推断】这五项已经足够支撑“基于相对误差准则的 RSS 定位算法设计”的本科毕业设计主线。

8.3 后续可进入项目实现文档的内容
以下内容可以进入项目实现文档：

cfg_default.m 中的默认实验参数；

generate_network.m 中的区域、锚点和目标节点生成方式；

build_edges.m 中的通信半径和边集合构造；

generate_rss_measurements.m 中的 RSS 生成；

solve_noncoop_lsre_sdp.m；

solve_coop_lsre_sdp.m；

evaluate_solution.m 中的 RMSE / NRMSE / runtime；

run_exp_sigma_sweep.m；

run_exp_anchor_sweep.m；

run_exp_target_sweep.m；

run_exp_comm_range_sweep.m；

plot_rmse_curves.m；

plot_topology.m。

已有项目架构中已经出现 formal sigma sweep、targets sweep、comm range sweep、anchor deployment sweep 等正式实验脚本规划，这与本章实验体系是一致的。

8.4 暂不进入实现但保留为论文材料的内容
以下内容建议保留在论文综述、拓展方向或未来工作中，不进入第一版实现：

真实 RSS 实验；

unknown P0P_0 联合估计；

unknown β\beta / PLE 联合估计；

NLOS 偏置建模；

锚点位置误差；

3D 定位；

分布式 SDP；

大规模网络低复杂度近似；

mixed SDP-SOCP 完整复现；

CRLB 的完整协作推导。

9. 待核对问题

RSS 与 path-loss 符号统一问题
有的文献使用 RSS PiP_i，有的文献使用 path-loss LiL_i。二者符号方向相反，必须统一，否则距离反演公式会写错。

P0P_0、L0L_0、发射功率的关系
不同文献中 P0P_0、L0L_0、PTP_T 定义不同。项目第一版应明确：使用已知参考 RSS P0P_0，而不是未知发射功率联合估计。

β\beta 与 γ\gamma 统一问题
RSS 文献中 β\beta、γ\gamma 都可能表示路径损耗指数。项目代码和论文中应统一为 β\beta，并说明其他文献记作 γ\gamma。

NRMSE 归一化方式
如果使用 NRMSE，必须明确除以什么。否则不同文献结果不能直接比较。

Monte Carlo 次数
文献中从 100 到 50000 都有，本项目需根据 CVX 求解时间设置合理次数，并在论文中说明。

随机种子
多数文献未给随机种子。本项目必须固定随机种子，保证结果可复现。

通信半径导致的断连图
当 RcR_c 太小时，某些未知节点可能没有足够边，CVX 结果可能不稳定。实验中需要记录孤立节点和平均度。

锚点数量不足问题
非协作 2D 定位通常至少需要 3 个有效锚点。若可见锚点少于 3，LS/LLS 可能失败，SDP 也可能退化。

CVX 数值稳定性
高噪声、稀疏图、病态拓扑可能导致 infeasible、unbounded、inaccurate。需要在代码中记录 CVX status。

真实实验是否写入正文
可以在相关工作和展望中写，但第一版不建议承诺实现。

runtime 公平性
所有方法应在同一机器、同一 Monte Carlo 设置下比较。CVX 首次启动可能有额外开销，计时方式要统一。

协作与非协作对比是否公平
协作方法使用更多测量边，非协作方法只使用 source-anchor 边。论文中应明确二者信息量不同，不能只说“算法更强”，而应说“协作信息带来提升”。

第九章完成。

---


第九章怎么感觉有点敷衍的味道。继续第十章Show moreShow less

---


你说得对，第九章偏“实验提纲”，不像施工级知识库；第十章我会按“风险—来源—影响—处理策略—是否进入第一版”的粒度写，后面也可以回头把第九章返工成同样密度。

---


你这个判断是对的。第九章我后面应该返工成“逐实验条目 + 参数来源 + 预期图形 + 失败风险 + 代码落点”的版本。先继续第十章，这章我按“风险台账”的密度写。
10_待核对问题与风险清单

本章目的：把前面知识库中所有“不确定、容易写错、容易实现错、容易被老师追问”的点集中管理，防止后续从知识库发展为项目实现文档、算法推导文档和毕业论文时踩坑。
本知识库的总原则要求：不要编造来源不足的信息；综合判断必须标注【综合推断】；unknown P0P_0、unknown β\beta/PLE、NLOS、anchor uncertainty、real field test、mixed SDP-SOCP 等内容应作为拓展方向保留，但不直接混入第一版主线。
第十章原计划就是“待核对问题与风险清单”，并要求覆盖符号与模型风险、公式推导风险、SDP/CVX 实现风险、协作图连通性风险、实验设计风险、文献理解风险、论文写作风险、老师可能追问的问题以及处理策略。

0. 本章使用方式
本章不是普通“问题列表”，而是后续写论文、写代码、做答辩时的风险台账。
每个风险尽量按以下格式理解：

```
风险编号：风险名称：风险类型：风险等级：人话解释：数学/实现表现：来源关系：对毕业设计的影响：处理策略：是否进入第一版：待核对状态：
```

风险等级建议分为：
等级含义处理原则A主线致命风险不解决不能进入实现或论文正文B主线重要风险需要明确假设、公式或代码保护C可控风险可以在论文中解释或作为拓展D展望风险不影响第一版，但需在未来工作中说明
【综合推断】本项目第一版最关键的风险不是“算法不够高级”，而是下面几类：

RSS / path-loss 符号写反；

P0P_0、L0L_0、PTP_T 混用；

把 unknown P0P_0 文献误当成已知 P0P_0 主算法；

LSRE 展开和 SDP 松弛写错；

协作图断连导致结果不可解释；

CVX 维度、半正定约束、Schur 补写错；

实验趋势与论文主张不匹配时没有解释。

1. 符号与模型风险
R01：RSS 与 path-loss 符号方向混淆
风险等级
A：主线致命风险。
人话解释
有的文献直接使用 RSS：
Pi=P0−10βlog⁡10did0+niP_i = P_0 - 10\beta \log_{10}\frac{d_i}{d_0}+n_i
有的文献使用 path-loss：
Li=L0+10γlog⁡10did0+viL_i = L_0 + 10\gamma \log_{10}\frac{d_i}{d_0}+v_i
这两个式子的距离趋势相反：距离越大，RSS 越小；距离越大，path-loss 越大。若把 PiP_i 当 LiL_i 用，或者把 LiL_i 当 PiP_i 用，距离反演会直接错。
Ouyang 2010 明确以 path-loss LiL_i 建模，并把 RSS 与 path-loss 关系写成 Li=PT−PiL_i=P_T-P_i，同时项目中需要把 L0L_0 与本项目常用的 P0P_0 统一。 Ding 2022 也采用 path-loss 形式，而非“RSS 随距离增大而减小”的负号形式，并且卡片已经提醒这类符号方向必须人工确认。
数学表现
RSS 模型下：
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
path-loss 模型下：
d~i=d010Li−L010γ\tilde d_i
=
d_0 10^{\frac{L_i-L_0}{10\gamma}}
二者不能混写成：
d010Pi−P010βd_0 10^{\frac{P_i-P_0}{10\beta}}
否则距离随 RSS 增大而增大，物理意义反了。
对毕业设计的影响
如果这个风险没处理，后续所有 RSS 生成、距离反演、LSRE 目标、SDP 输入都会错。实验图可能仍然能跑出曲线，但结论没有可信度。
处理策略
第一版统一采用 RSS 形式：
Pij=P0−10βlog⁡10dijd0+nijP_{ij}
=
P_0
-
10\beta\log_{10}\frac{d_{ij}}{d_0}
+
n_{ij}
并规定：
d~ij=d010P0−Pij10β\tilde d_{ij}
=
d_0 10^{\frac{P_0-P_{ij}}{10\beta}}
所有 path-loss 文献中的公式进入本项目时，必须先转换为 RSS 形式，不能直接搬。
是否进入第一版
必须进入。
待核对状态
待在代码和论文中统一命名：rss_dbm、path_loss_db 不得混用。

R02：P0P_0、L0L_0、PTP_T 三者混淆
风险等级
A：主线致命风险。
人话解释
不同文献里的 P0P_0、L0L_0、PTP_T 含义不同：

P0P_0：常表示参考距离 d0d_0 处的接收功率，单位 dBm；

L0L_0：常表示参考距离 d0d_0 处的路径损耗，单位 dB；

PTP_T：发射功率，单位 dBm 或线性功率。

本项目题目是 RSS 定位，不是“发射功率估计”。第一版应该固定已知 P0P_0，不要把 unknown transmit power 文献的变量直接并入主线。
Wang 2019 的 LSRE 主线设定为 P0P_0 已知，β\beta 已知，d0=1 md_0=1\text{ m}，并且与本项目“已知模型参数 P0P_0”相匹配。 Shi 2020 虽然也有 LSRE-SDP，但核心是假设未知 P0P_0，卡片已明确说明它不能原封不动作为第一版主算法，只适合作为 unknown P0P_0 拓展方向。 Li 2023 类 mixed SDP-SOCP 文献同样以未知发射功率为核心贡献，卡片明确指出它不作为本项目主线公式来源，只能作为基线或拓展参考。
数学表现
已知 P0P_0 主线：
Pij=P0−10βlog⁡10dijd0+nijP_{ij}=P_0-10\beta\log_{10}\frac{d_{ij}}{d_0}+n_{ij}
未知 P0P_0 拓展：
Pij=Pj−10βlog⁡10dijd0+nijP_{ij}=P_j-10\beta\log_{10}\frac{d_{ij}}{d_0}+n_{ij}
其中 PjP_j 也要作为优化变量或通过指数变量替换。
对毕业设计的影响
如果把 unknown P0P_0 问题混入第一版，会导致：

变量数量增加；

SDP 推导完全变复杂；

代码难度上升；

实验结果不容易解释；

论文主线变散。

处理策略
第一版只写：
P0 已知P_0 \text{ 已知}
unknown P0P_0 放入：

拓展方向；

未来工作；

相关工作对比；

第八章拓展知识库。

是否进入第一版
已知 P0P_0 进入第一版；unknown P0P_0 不进入第一版实现。
待核对状态
需要在论文“问题假设”小节明确写：本文不估计 P0P_0，默认参考功率已通过系统初始化或标定获得。

R03：β\beta、γ\gamma、PLE 符号不统一
风险等级
B：主线重要风险。
人话解释
文献中路径损耗指数有的写 β\beta，有的写 γ\gamma，英文叫 path-loss exponent，简称 PLE。它们本质上是同一个参数，但如果论文中一会写 β\beta、一会写 γ\gamma，读者会误以为是两个变量。
数学表现
统一前：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
Li=L0+10γlog⁡10did0+viL_i=L_0+10\gamma\log_{10}\frac{d_i}{d_0}+v_i
统一后：
β≜path-loss exponent\beta \triangleq \text{path-loss exponent}
所有项目公式使用：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
对毕业设计的影响
不统一会导致：

公式阅读混乱；

代码变量命名混乱；

实验参数表无法对齐；

老师容易追问“β\beta 和 γ\gamma 是什么关系”。

处理策略
论文正文统一用 β\beta。第一次出现时说明：

部分文献记路径损耗指数为 γ\gamma，本文统一记为 β\beta。

代码中建议命名为：

```
cfg.model.beta
```

或：

```
cfg.model.ple
```

但不要同时出现 beta、gamma、ple 三套命名。
是否进入第一版
必须进入。
待核对状态
需要检查所有章节和代码是否有 γ\gamma 残留。

R04：d0d_0 参考距离被默认省略
风险等级
B：主线重要风险。
人话解释
很多文献实验中设 d0=1 md_0=1\text{ m}，公式中就不再写 /d0/d_0。但本项目写论文时不能直接省略，否则读者不知道距离模型是否有单位归一化。
数学表现
完整模型：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
若 d0=1 md_0=1\text{ m}，则：
Pi=P0−10βlog⁡10di+niP_i=P_0-10\beta\log_{10}d_i+n_i
但这个简化只有在距离单位为米且 d0=1 md_0=1\text{ m} 时成立。
对毕业设计的影响
若省略 d0d_0，后面 RSS 反演会出现单位问题：
d~i=d010P0−Pi10β\tilde d_i = d_0 10^{\frac{P_0-P_i}{10\beta}}
如果忘记乘 d0d_0，虽然 d0=1d_0=1 时数值不变，但理论表达不完整。
处理策略
论文公式保留 d0d_0。代码中设置：

```
cfg.model.d0 = 1.0;
```

距离反演函数写成：

```
d_tilde = d0 * 10.^((P0 - rss_dbm) ./ (10 * beta));
```

是否进入第一版
必须进入。
待核对状态
代码中所有距离反演函数都要检查是否包含 d0。

R05：dB 域噪声与距离域噪声混淆
风险等级
A：主线致命风险。
人话解释
RSS 模型中的噪声在 dB 域是加性高斯噪声：
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
但经过指数变换后，它不是加性高斯噪声，而是乘性对数正态噪声。相对误差准则正是因为这个乘性结构才合理。
Wang 2019 的核心链条就是 log-normal shadowing 下 RSS 模型转为乘性模型，再由 LSRE 准则和 SDR 得到 SDP。 Shi 2020 也保留了 RSS log-normal shadowing、指数变换得到乘性模型和 LSRE 目标等内容作为必须进入知识库的主线。
数学表现
RSS 模型：
Pi=P0−10βlog⁡10did0+niP_i=P_0-10\beta\log_{10}\frac{d_i}{d_0}+n_i
距离反演：
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
代入 RSS 模型：
d~i=di10−ni10β=diεi\tilde d_i
=
d_i 10^{-\frac{n_i}{10\beta}}
=
d_i\varepsilon_i
其中：
εi=10−ni10β\varepsilon_i=10^{-\frac{n_i}{10\beta}}
对毕业设计的影响
如果错误地把距离域噪声写成：
d~i=di+ei,ei∼N(0,σ2)\tilde d_i=d_i+e_i,\quad e_i\sim\mathcal{N}(0,\sigma^2)
则相对误差准则的理论动机削弱，项目主线会变成普通距离 LS。
处理策略
论文中必须明确写：

dB 域噪声是加性高斯噪声，距离域误差是乘性对数正态噪声。

实验中 RSS 生成应在 dB 域加噪声，而不是在距离域直接加高斯噪声。
是否进入第一版
必须进入。
待核对状态
检查 generate_rss_measurements.m 是否是在 RSS dBm 域加噪声。

R06：已知参数与待估参数边界不清
风险等级
A：主线致命风险。
人话解释
本项目第一版必须清楚说明哪些是已知的，哪些是未知的。否则算法问题定义会模糊。
第一版统一设定
已知：
ai, P0, β, d0, σdB 或其仿真值, Rc\mathbf{a}_i,\ P_0,\ \beta,\ d_0,\ \sigma_{\mathrm{dB}}\text{ 或其仿真值},\ R_c
未知：
xj,j=1,…,N\mathbf{x}_j,\quad j=1,\dots,N
不估计：
P0, β, d0, NLOS bias, anchor errorP_0,\ \beta,\ d_0,\ \text{NLOS bias},\ \text{anchor error}
对毕业设计的影响
如果不明确边界，老师可能会问：

你的 P0P_0 是怎么来的？

你的 β\beta 是估计的吗？

如果环境变了怎么办？

如果锚节点位置不准怎么办？

处理策略
论文中设单独小节：

```
本文第一版问题假设
```

列出：

锚节点位置已知；

P0P_0 已知；

β\beta 已知；

只考虑 log-normal shadowing；

不考虑 NLOS、多径显式模型；

不考虑锚点位置误差；

不考虑动态节点。

是否进入第一版
必须进入。
待核对状态
需要在第 2 章模型、第三章算法和第四章实验参数表中保持一致。

2. 公式推导风险
R07：LARE 与 LSRE 定义混淆
风险等级
A：主线致命风险。
人话解释
LARE 是 absolute relative error，LSRE 是 squared relative error。二者不是同一个目标。
LARE 更接近：
∑i(∣d~i−didi∣+∣d~i−did~i∣)\sum_i
\left(
\left|\frac{\tilde d_i-d_i}{d_i}\right|
+
\left|\frac{\tilde d_i-d_i}{\tilde d_i}\right|
\right)
LSRE 更接近：
∑i(∣d~i−didi∣+∣d~i−did~i∣)2\sum_i
\left(
\left|\frac{\tilde d_i-d_i}{d_i}\right|
+
\left|\frac{\tilde d_i-d_i}{\tilde d_i}\right|
\right)^2
本项目主线是 LSRE-SDP，不是 LARE-SDP。
数学表现
令 d~i\tilde d_i 为 RSS 反演距离，di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|。
双向相对误差：
ei(1)=d~i−didie_i^{(1)}
=
\frac{\tilde d_i-d_i}{d_i}
ei(2)=d~i−did~ie_i^{(2)}
=
\frac{\tilde d_i-d_i}{\tilde d_i}
LARE 形式：
min⁡x∑i(∣ei(1)∣+∣ei(2)∣)\min_{\mathbf{x}}\sum_i \left(|e_i^{(1)}|+|e_i^{(2)}|\right)
LSRE 形式：
min⁡x∑i(∣ei(1)∣+∣ei(2)∣)2\min_{\mathbf{x}}\sum_i \left(|e_i^{(1)}|+|e_i^{(2)}|\right)^2
对毕业设计的影响
如果把 LARE 和 LSRE 混写，后续 SDP 推导无法对上，因为 SDP 中常用的是平方后展开出的分式项。
处理策略
论文中写：

LARE 是相对误差准则的原始绝对值形式；LSRE 是为了获得更适合凸松弛处理的平方形式。

并明确：

本文实现的是 LSRE-SDP。

是否进入第一版
LSRE 进入；LARE 作为理论递进保留。
待核对状态
需要核对第 4 章中 LSRE 展开式是否与第 6、7 章算法目标完全一致。

R08：relative-to-measured 与 relative-to-true 混淆
风险等级
B：主线重要风险。
人话解释
相对误差有两个分母：

相对于真实距离 did_i；

相对于测量距离 d~i\tilde d_i。

这两个都合理，但含义不同。LSRE 的优势之一是同时考虑两类相对误差。
数学表现
相对于真实距离：
d~i−didi\frac{\tilde d_i-d_i}{d_i}
相对于测量距离：
d~i−did~i\frac{\tilde d_i-d_i}{\tilde d_i}
平方展开后会出现两类项：
d~i2di2+di2d~i2−2\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-
2
常数项 −2-2 对优化无影响，可以丢弃。
对毕业设计的影响
如果只保留一个分母，就不是文献中的对称 LSRE 形式，算法比较时需要说明是变体。
处理策略
第一版采用对称 LSRE：
min⁡∑i(d~i2di2+di2d~i2)\min \sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
其中常数项省略。
是否进入第一版
必须进入。
待核对状态
检查代码目标函数是否同时包含：

```
u ./ d_tilde.^2
```

和：

```
d_tilde.^2 .* v
```

这两部分。

R09：LSRE 展开时漏掉或误处理常数项
风险等级
B：主线重要风险。
人话解释
LSRE 展开后会出现常数项 −2-2。这个常数不影响最优解，所以可以省略。但论文中必须说明，否则读者会觉得推导少了一项。
数学表达
(d~i−didi)(d~i−did~i)\left(
\frac{\tilde d_i-d_i}{d_i}
\right)
\left(
\frac{\tilde d_i-d_i}{\tilde d_i}
\right)
或等价展开中会得到类似：
d~i2di2+di2d~i2−2\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-
2
优化时：
arg⁡min⁡x∑i(d~i2di2+di2d~i2−2)=arg⁡min⁡x∑i(d~i2di2+di2d~i2)\arg\min_{\mathbf{x}}
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-
2
\right)
=
\arg\min_{\mathbf{x}}
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
对毕业设计的影响
如果不说明，会造成推导断裂；如果错误保留常数也不影响优化，但会影响目标函数数值比较。
处理策略
论文写：

常数项 −2-2 与优化变量无关，故在后续优化问题中省略。

代码中不要把常数项加入 CVX 目标，避免目标值解释混乱。
是否进入第一版
必须说明。
待核对状态
核对第 4 章、第 6 章、第 7 章是否都写一致。

R10：距离 did_i 与平方距离 ui=di2u_i=d_i^2 混淆
风险等级
A：主线致命风险。
人话解释
RSS 反演得到的是距离 d~i\tilde d_i，不是平方距离。但 SDP 中为了处理二次型，常引入：
ui=di2u_i=d_i^2
目标函数也会写成：
uid~i2+d~i2vi\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
其中 viv_i 松弛表示 1/ui1/u_i。如果把 d~i\tilde d_i 和 d~i2\tilde d_i^2 混用，目标函数量纲会错。
数学表现
真实距离：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
平方距离变量：
ui=di2u_i=d_i^2
倒数变量：
vi≥1uiv_i\ge \frac{1}{u_i}
LSRE 目标：
min⁡∑i(uid~i2+d~i2vi)\min
\sum_i
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
\right)
对毕业设计的影响
CVX 可能能跑，但结果会错，尤其当距离尺度变化时误差曲线不合理。
处理策略
代码中强制命名：

```
d_tilde      % RSS反演距离d_tilde_sq   % RSS反演距离平方u            % 估计平方距离v            % u的倒数上界变量
```

禁止用 d 既表示距离又表示平方距离。
是否进入第一版
必须进入。
待核对状态
检查所有 solver 文件中的变量命名。

R11：Schur 补方向写反
风险等级
A：主线致命风险。
人话解释
为了表达：
vi≥1uiv_i \ge \frac{1}{u_i}
常用 Schur 补写成：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
前提是：
ui>0u_i>0
如果把矩阵写反，或者写成非对称矩阵，CVX 会报错或产生错误约束。Ding 2022 卡片中已经提示其原文 SDP LMI 公式疑似非对称错误，不能直接复制到 CVX，需要按 Schur 补修正。
数学表现
正确写法：
[vi11ui]⪰0⇒viui−1≥0⇒vi≥1ui\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
\Rightarrow
v_i u_i-1\ge 0
\Rightarrow
v_i\ge \frac{1}{u_i}
如果写成：
[ui11vi]⪰0\begin{bmatrix}
u_i & 1\\
1 & v_i
\end{bmatrix}
\succeq 0
数学上也可以推出 uivi≥1u_i v_i\ge 1，但代码和推导中必须保持一致；如果目标函数中 u,vu,v 位置也换了，就会错。
对毕业设计的影响
这是 LSRE-SDP 能否正确实现的核心约束之一。
处理策略
统一使用：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
CVX 中写：

```
[ v(k), 1;  1,    u(k) ] >= 0
```

或：

```
[ v(k), 1;  1,    u(k) ] == semidefinite(2)
```

是否进入第一版
必须进入。
待核对状态
需要做单元测试：随机给正数 uu，检查最优 vv 是否接近 1/u1/u。

R12：SDR 松弛后忘记 rank 约束已经被丢弃
风险等级
B：主线重要风险。
人话解释
原始提升矩阵满足：
Z=zzTZ=zz^T
因此：
rank⁡(Z)=1\operatorname{rank}(Z)=1
但 rank 约束是非凸的，SDR 会把它去掉，只保留：
Z⪰0Z\succeq 0
这意味着 SDP 解不一定严格等于某个 zzTzz^T。如果直接假装 Z=zzTZ=zz^T，理论上不严谨。
数学表现
原始：
Z=zzT,rank⁡(Z)=1Z=zz^T,\quad \operatorname{rank}(Z)=1
松弛：
Z⪰zzTZ\succeq zz^T
或直接构造增广矩阵：
Z⪰0Z\succeq 0
并固定某些块，例如：
Z1:2,1:2=I2Z_{1:2,1:2}=I_2
对毕业设计的影响
如果 SDP 解高秩，位置恢复可能有误差。论文结果中通常直接从 ZZ 的对应块提取位置，但需要承认这是 SDR 解恢复。
处理策略
论文中写：

去掉 rank 约束后得到凸 SDP，这是原问题的半定松弛。若松弛较紧，则可直接从矩阵块中恢复位置；否则恢复结果为近似解。

代码中记录：

```
rank_ratio = eigs_info(2) / eigs_info(1);
```

或至少记录：

```
min_eig_Z
```

是否进入第一版
进入说明即可；rank 修复不必实现。
待核对状态
需要在结果分析中避免说“精确等价求解原问题”，应说“通过 SDR 得到凸近似解”。

3. SDP/CVX 实现风险
R13：CVX 目标函数不满足 DCP 规则
风险等级
A：主线致命风险。
人话解释
CVX 不能随便写非凸分式，例如：

```
d_tilde^2 / u
```

如果 uu 是变量，这种写法通常违反 DCP 规则。必须通过辅助变量 vv 和 Schur 补把倒数关系凸化。
错误写法

```
minimize( sum(d_tilde_sq ./ u + u ./ d_tilde_sq) )
```

其中 d_tilde_sq ./ u 对变量 u 是非线性分式。
正确写法
引入：
vi≥1uiv_i\ge \frac{1}{u_i}
目标写成：
min⁡∑i(uid~i2+d~i2vi)\min
\sum_i
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
\right)
CVX：

```
minimize( sum( u ./ d_tilde_sq + d_tilde_sq .* v ) )subject to    [v(k), 1; 1, u(k)] == semidefinite(2)
```

对毕业设计的影响
这是代码能不能跑的核心风险。
处理策略
所有 solver 中禁止对变量直接做倒数。统一使用 u,vu,v 和 LMI。
是否进入第一版
必须进入。
待核对状态
需要跑 cvx_expert true 或检查 CVX DCP 报错。

R14：协作 SDP 矩阵维度和索引错位
风险等级
A：主线致命风险。
人话解释
协作定位中有 NN 个未知节点，每个节点 2D 坐标。常见增广矩阵维度是：
Z∈SN+2Z\in\mathbb{S}^{N+2}
其中前 2×22\times2 块对应 I2I_2，后面 NN 个维度对应源节点索引。
已有协作 LSRE-SDP 伪代码中也采用：

```
variable Z(N+2,N+2) symmetric semidefiniteZ(1:2,1:2) == eye(2)X_est = Z(1:2, 3:end)
```

并通过 anchor-source 和 source-source 边对应的二次型构造 uu。
数学表现
对 source-anchor 边：
uij=[aiT, −ejT]Z[aiT, −ejT]Tu_{ij}
=
\left[
\mathbf{a}_i^T,\ -\mathbf{e}_j^T
\right]
Z
\left[
\mathbf{a}_i^T,\ -\mathbf{e}_j^T
\right]^T
对 source-source 边：
uij=[02T, eiT−ejT]Z[02T, eiT−ejT]Tu_{ij}
=
\left[
\mathbf{0}_2^T,\ \mathbf{e}_i^T-\mathbf{e}_j^T
\right]
Z
\left[
\mathbf{0}_2^T,\ \mathbf{e}_i^T-\mathbf{e}_j^T
\right]^T
对毕业设计的影响
如果 eie_i 维度错、ZZ 块顺序错、坐标提取错，协作结果会完全错误，但 CVX 未必报错。
处理策略
固定矩阵布局：
Z=[I2XXTY]Z=
\begin{bmatrix}
I_2 & X\\
X^T & Y
\end{bmatrix}
其中：
X=[x1,…,xN]∈R2×NX=[\mathbf{x}_1,\dots,\mathbf{x}_N]
\in\mathbb{R}^{2\times N}
位置恢复：
X^=Z1:2,3:N+2\hat X=Z_{1:2,3:N+2}
代码中写成：

```
X_est = Z(1:2, 3:N+2);
```

是否进入第一版
必须进入。
待核对状态
需要构造一个无噪声小网络测试，检查恢复误差是否接近 0。

R15：非协作与协作 SDP 变量结构混用
风险等级
B：主线重要风险。
人话解释
非协作单目标可以用较小的提升矩阵，例如：
Z=[XxxT1]Z=
\begin{bmatrix}
X & x\\
x^T & 1
\end{bmatrix}
或其他形式。协作多目标使用的增广 ZZ 结构不同。不能把非协作代码简单复制到协作场景。
对毕业设计的影响
会导致：

维度错；

二次型构造错；

位置恢复错；

协作边无法表达。

处理策略
第一版保留两个 solver：

```
solve_noncoop_lsre_sdp.msolve_coop_lsre_sdp.m
```

不要试图写一个万能 solver。
是否进入第一版
必须进入。
待核对状态
两个 solver 分别写单元测试。

R16：CVX status 未检查
风险等级
B：主线重要风险。
人话解释
CVX 可能返回：

Solved

Inaccurate/Solved

Infeasible

Unbounded

Failed

如果不检查状态，可能把失败解当成有效结果计算 RMSE。
对毕业设计的影响
实验曲线可能出现异常点，或者平均 RMSE 被无效结果污染。
处理策略
每次求解后记录：

```
info.cvx_status = cvx_status;info.cvx_optval = cvx_optval;
```

统计：

```
success = strcmp(cvx_status,'Solved') || strcmp(cvx_status,'Inaccurate/Solved');
```

对于失败样本：

标记；

不纳入 RMSE；

或纳入失败率统计；

论文中说明处理方式。

是否进入第一版
必须进入。
待核对状态
需要在实验结果表中增加 failure count 或 valid runs。

R17：数值尺度导致 SDP 不稳定
风险等级
B：主线重要风险。
人话解释
如果区域尺度很大，距离平方可能很大；如果 RSS 噪声很大，d~i2\tilde d_i^2 可能极端大或小。SDP 目标中同时出现：
uid~i2+d~i2vi\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
当 d~i2\tilde d_i^2 数值跨度太大时，CVX 可能不稳定。
处理策略

区域尺度不要一开始设太大；

初始测试用 15×15 m215\times15\text{ m}^2 或 20×20 m220\times20\text{ m}^2；

正式复现再用 100×100 m2100\times100\text{ m}^2；

对 d~i\tilde d_i 设置下限：

d~i←max⁡(d~i,dmin⁡)\tilde d_i \leftarrow \max(\tilde d_i,d_{\min})

对真实距离设置最小距离保护：

di≥dmin⁡d_i\ge d_{\min}
是否进入第一版
进入代码保护。
待核对状态
需要检查是否有 d_min 参数。

R18：SDP 解恢复后落在区域外
风险等级
C：可控风险。
人话解释
定位优化本身不一定限制未知节点必须在仿真区域内。因此估计位置可能落到区域外。这不是必然错误，但需要解释。
处理策略
第一版可以不加边界约束，保持与文献一致。若实验中大量落到区域外，可增加可选约束：
0≤xj≤L,0≤yj≤L0\le x_j\le L,\quad 0\le y_j\le L
但要说明这是额外先验，不是原始文献主问题。
是否进入第一版
默认不加；作为可选实验。
待核对状态
实验中统计 out-of-bound rate。

4. 协作图连通性风险
R19：通信半径太小导致节点不可定位
风险等级
A：协作主线致命风险。
人话解释
协作定位依赖图结构。如果某个未知节点既连不到足够锚点，也没有足够 source-source 边，定位问题就可能欠定。Ouyang 2010 的卡片已经指出：若 BN 不能连接至少三个 RN，传统非协作可能无法定位；协作通过 BN-BN RSS 测量增强稀疏锚点场景。
数学表现
source-anchor 边集合：
Aj={i:∥xj−ai∥≤Rc}\mathcal{A}_j=
\{i:\|\mathbf{x}_j-\mathbf{a}_i\|\le R_c\}
source-source 边集合：
Bj={i:∥xj−xi∥≤Rc, i>j}\mathcal{B}_j=
\{i:\|\mathbf{x}_j-\mathbf{x}_i\|\le R_c,\ i>j\}
若：
∣Aj∣+∣Bj∣=0|\mathcal{A}_j|+|\mathcal{B}_j|=0
该节点没有任何测量边，必然不可定位。
对毕业设计的影响
通信半径扫描时，小 RcR_c 下 RMSE 可能异常大，CVX 也可能不稳定。
处理策略
实验中记录：
deg⁡A(j)=∣Aj∣\deg_A(j)=|\mathcal{A}_j|
deg⁡B(j)=∣Bj∣\deg_B(j)=|\mathcal{B}_j|
deg⁡(j)=deg⁡A(j)+deg⁡B(j)\deg(j)=\deg_A(j)+\deg_B(j)
并统计：

```
n_isolated = sum(deg == 0);n_underconstrained = sum(deg < 3);
```

是否进入第一版
必须进入协作实验。
待核对状态
需要在 build_edges.m 输出度统计。

R20：全连接假设与有限通信半径混用
风险等级
B：主线重要风险。
人话解释
有些实验默认全连接，有些实验用通信半径。不能在同一个实验里一边说全连接，一边又用 RcR_c 构边。
Wang 2019 的卡片中说明初始实验假设全连接，而通信范围实验释放该假设。 Li 2023 卡片中则明确不假设全连接，边集依赖 RcR_c，当 RcR_c 足够大时网络才接近全连接。
处理策略
实验分清楚两种模式：

```
cfg.coop.mode = 'full'
```

或：

```
cfg.coop.mode = 'range'cfg.coop.comm_range = Rc
```

论文图标题也写清楚：

Full connectivity；

Limited communication range。

是否进入第一版
必须进入。
待核对状态
检查所有实验脚本中 comm_range = inf 是否明确标注为全连接。

R21：source-source 边重复计数
风险等级
B：主线重要风险。
人话解释
source-source RSS 边是无向还是有向，需要统一。若 ii 到 jj 和 jj 到 ii 都加入，会重复计算同一条边，目标函数权重翻倍。
数学处理
只取：
i<ji<j
或：
i>ji>j
例如：
Bj={i:i>j, ∥xi−xj∥≤Rc}\mathcal{B}_j=\{i:i>j,\ \|\mathbf{x}_i-\mathbf{x}_j\|\le R_c\}
处理策略
build_edges.m 中强制只生成一次：

```
for i = 1:N-1    for j = i+1:N        if norm(x(:,i)-x(:,j)) <= Rc            add edge (i,j)        end    endend
```

是否进入第一版
必须进入。
待核对状态
单元测试：N=5N=5 全连接时 source-source 边数应为：
N(N−1)2=10\frac{N(N-1)}{2}=10

R22：协作信息传播误差被过度美化
风险等级
C：可控风险。
人话解释
协作定位会增加信息，但 source-source 测量本身也有噪声。协作不是永远无条件更好。如果 source-source 边噪声大、图结构差，协作可能引入误差传播。
Ouyang 卡片中明确提到 source-source 测量是否传播误差，论文未直接讨论，不能编造结论。
处理策略
论文中避免绝对化表述：
错误写法：

协作定位一定优于非协作定位。

推荐写法：

在锚节点较少、通信图连通性较好、source-source RSS 测量可用的条件下，协作定位通常能够提供额外约束，从而改善定位精度。

是否进入第一版
进入结果讨论。
待核对状态
实验中若出现协作不如非协作，需要结合边数、噪声和拓扑解释。

5. 实验设计风险
R23：Monte Carlo 次数不足导致曲线不稳定
风险等级
B：主线重要风险。
人话解释
文献常用几百到几千次 Monte Carlo，但 CVX 求解很慢。本科项目如果只跑 5 次，曲线可能抖动很大；如果强行跑 5000 次，可能算不完。
Shi 2020 卡片中实验设置包含 MC=3000、CVX+SeDuMi。 Li 2023 卡片中实验使用 5000 次 Monte Carlo，并记录 NRMSE、CRLB、Bias、CPU time 等指标。
处理策略
分层设置：

```
smoke test: MC = 1~3debug test: MC = 10formal quick: MC = 30~50formal final: MC = 100~300
```

论文中说明：

由于 SDP/CVX 求解计算量较大，本文在保证趋势稳定的前提下采用 Mc=⋯M_c=\cdots 次 Monte Carlo。

是否进入第一版
必须进入。
待核对状态
最终论文参数表要写实际 MC 次数，不能写文献次数。

R24：只画 RMSE，不记录失败率
风险等级
B：主线重要风险。
人话解释
如果某些 CVX 运行失败、图断连、估计点 NaN，只画平均 RMSE 会掩盖问题。
处理策略
每组实验至少记录：

```
stats.rmsestats.mean_errorstats.median_errorstats.max_errorstats.valid_runsstats.failed_runsstats.failure_rate
```

通信半径实验额外记录：

```
stats.mean_degreestats.isolated_nodesstats.edge_count_atstats.edge_count_tt
```

是否进入第一版
必须进入。
待核对状态
结果保存结构体要包含 failure 字段。

R25：对比算法不公平
风险等级
B：主线重要风险。
人话解释
协作 LSRE-SDP 使用 source-anchor 和 source-source 两类测量；非协作方法只使用 source-anchor 测量。若直接说“协作算法更好”，可能被质疑信息量不一致。
处理策略
实验对比分两类：
第一类：同信息量对比。

```
非协作 LS vs 非协作 SDP vs 非协作 LSRE-SDP
```

第二类：协作价值对比。

```
非协作逐点 LSRE-SDP vs 协作 LSRE-SDP
```

论文中说明：

协作方法的性能提升部分来自算法准则，部分来自额外的 source-source RSS 测量信息。

是否进入第一版
必须进入。
待核对状态
实验章节要明确每个算法使用哪些边。

R26：实验参数照搬文献但与项目代码尺度不匹配
风险等级
C：可控风险。
人话解释
文献可能用 100×100 m2100\times100\text{ m}^2、5000 次 MC、大量节点。项目代码如果直接照搬，CVX 可能非常慢。
处理策略
先用小场景验证：
L=15 m,M=8,N=10L=15\text{ m},\quad M=8,\quad N=10
正式实验再选中等规模：
L=50 m 或 100 mL=50\text{ m 或 }100\text{ m}
论文中不要说“完全复现某文献”，而说：

参数设置参考相关文献，并结合本文仿真规模调整。

是否进入第一版
进入实验设计说明。
待核对状态
第九章需要返工时补上每组实验的“文献参数”和“本项目参数”两列。

R27：真实实验被过度承诺
风险等级
C：可控风险。
人话解释
部分文献有真实实验，但设备、环境、标定过程未必完整；本项目第一版主要是 MATLAB/CVX 数值仿真。
Shi 2020 卡片中有真实 RSS 测量，但同时指出设备细节不足，可作为实验充分性参考。 Ding 2022 卡片也有真实实验，但本项目不应强行承诺真实硬件复现。
处理策略
论文写：

本文主要完成算法设计与数值仿真验证，真实场景 RSS 采集与硬件实验作为未来工作。

不要在开题或论文中写“完成真实环境测试”，除非确实有数据。
是否进入第一版
不进入实现；进入展望。
待核对状态
检查摘要、结论中是否误写“真实实验验证”。

6. 文献理解风险
R28：把非 LSRE 文献误写成 LSRE 文献
风险等级
A：论文主线致命风险。
人话解释
不是所有 RSS-SDP 文献都用了相对误差准则。有些是 ML 近似，有些是 Taylor 线性化，有些是 WLS，有些是 mixed SDP-SOCP。
Li 2023 明确不基于相对误差准则，其价值是协作 SDP/SOCP 框架、baseline 和 CRLB，而不是主线算法公式来源。 Tomic / convex relaxation 类卡片也提醒，有的文献不贡献相对误差准则本身，而是提供 dB 到距离域、LS、凸松弛、SDP/SOCP 的架构骨架。
处理策略
文献分类时写成：

```
1. 相对误差 / LSRE 主线文献2. 传统 ML / LS / WLS 文献3. SDP / SOCP 凸松弛文献4. unknown P0 / unknown beta 拓展文献5. 实验与 CRLB 参考文献
```

是否进入第一版
必须进入文献综述。
待核对状态
检查论文“国内外研究现状”是否把所有 SDP 都说成 LSRE。

R29：把 unknown P0P_0 文献当成主算法直接引用
风险等级
A：主线致命风险。
人话解释
Shi 2020 和 Li 2023 都对本项目有价值，但它们的核心是 unknown transmit power。第一版主线是 known P0P_0。
处理策略
论文表述：

Shi 等将 LSRE 思想扩展至未知发射功率条件，通过复合变量和 SDR 处理 P0P_0 与位置的耦合；本文第一版假设 P0P_0 已知，因此主要借鉴其乘性误差与 LSRE-SDP 思路，而不直接采用其联合估计模型。

是否进入第一版
作为拓展背景进入；不作为主算法。
待核对状态
第八章拓展方向中保留；第六、七章主算法不要混入 g=1/r,y=gxg=1/r,y=gx 的 unknown P0P_0 变量，除非专门标注拓展。

R30：文献年份、DOI、出版信息不一致
风险等级
C：论文写作风险。
人话解释
部分卡片中已经标注：某些论文年份、最终出版信息、DOI 缺失或需人工核对。例如 2012/2013 版本、未明确 DOI、预印本与正式发表版本差异等。
处理策略
写论文参考文献前，必须逐条核对：

作者；

题名；

期刊/会议；

年份；

卷期页码；

DOI。

是否进入第一版
进入参考文献整理。
待核对状态
待人工用学校数据库、IEEE Xplore、Google Scholar 或出版社页面核对。

R31：OCR 公式缺失导致公式搬运错误
风险等级
A：公式推导风险。
人话解释
上传 PDF 解析成 md 后，可能丢失范数符号、平方、半正定符号、矩阵括号等。Ouyang 卡片开头就提醒 PDF 解析存在 OCR 公式符号缺失，涉及范数、平方、半正定符号处已按上下文恢复，并在待核对点列出。
处理策略
关键公式不能只看 md 卡片，要回到 PDF 原文或手动核对：

RSS 模型；

距离反演；

LSRE 展开；

Schur 补 LMI；

SDP 最终形式；

CRLB/FIM；

实验参数表。

是否进入第一版
必须进入。
待核对状态
正式论文公式前必须人工核对 PDF。

7. 论文写作风险
R32：主线讲成“我提出全新算法”
风险等级
B：论文表达风险。
人话解释
本项目是本科毕业设计，主线是“基于相对误差准则的 RSS 定位算法设计与实现”。如果写成完全原创 LSRE-SDP，容易被质疑。更稳妥的表述是：

在已有相对误差准则和 SDP 松弛方法基础上，完成面向非协作与协作 RSS 定位场景的算法推导、MATLAB/CVX 实现和数值仿真验证。

处理策略
贡献写成：

梳理 RSS 乘性误差与相对误差准则关系；

建立非协作 LSRE-SDP 模型；

扩展或实现协作 LSRE-SDP 模型；

完成 MATLAB/CVX 仿真；

对比传统 LS/SDP/SOCP 方法；

分析噪声、锚点、目标数、通信半径影响。

是否进入第一版
必须进入论文摘要和绪论。
待核对状态
检查“创新点”措辞，避免夸大。

R33：旧方法被删得太干净
风险等级
B：论文结构风险。
人话解释
用户原始要求中明确：ML、LS、LLS、WLS、传统 SDP/SOCP、CRLB 等旧方法都要保留为理论递进和论文综述材料，不能删掉。
处理策略
论文结构中保留：

ML：理论最自然，但非凸；

LS/LLS：简单低复杂度，但误差模型不匹配；

WLS：改进权重，但仍有线性化问题；

SDP/SOCP：缓解非凸，但目标准则可能仍是绝对误差或近似误差；

LSRE-SDP：针对乘性误差结构引入相对误差。

是否进入第一版
必须进入第二章或相关工作。
待核对状态
第 03 章和论文综述要保持一致。

R34：把拓展方向写进主线导致论文发散
风险等级
B：论文结构风险。
人话解释
unknown P0P_0、unknown β\beta、NLOS、锚点误差、真实实验、mixed SDP-SOCP 都很有价值，但不能全写进主算法，否则主线失焦。
处理策略
论文主线只保留：
known P0, known β, known anchors, log-normal shadowing\text{known }P_0,\ \text{known }\beta,\ \text{known anchors},\ \text{log-normal shadowing}
拓展方向统一放到：

```
总结与展望
```

是否进入第一版
拓展方向进入论文，不进入代码主线。
待核对状态
检查第 08 章和论文展望对应关系。

R35：结果描述过度绝对化
风险等级
C：论文表达风险。
人话解释
不能写：

LSRE-SDP 在所有情况下都优于其他方法。

更稳妥：

在本文设定的仿真条件下，LSRE-SDP 在中高噪声和协作信息充分时表现出更低 RMSE。

处理策略
结果分析使用条件句：

在给定参数下；

在本文仿真场景中；

当通信图连通性较好时；

当 P0,βP_0,\beta 已知时；

在 log-normal shadowing 假设下。

是否进入第一版
必须进入论文写作规范。
待核对状态
检查实验结论段落。

8. 老师可能追问的问题
Q01：为什么不用普通 LS，非要用相对误差？
回答要点
RSS 在 dB 域是加性高斯噪声，但指数变换到距离域后变成乘性误差：
d~i=diεi\tilde d_i=d_i\varepsilon_i
乘性误差下，误差规模与真实距离有关。普通绝对误差会让远距离测量主导目标函数，而相对误差通过归一化更符合误差结构。因此本项目采用 LSRE 准则。

Q02：LSRE 和 ML 是什么关系？
回答要点
ML 直接在 dB 域建立高斯似然，理论自然，但目标含有：
log⁡10∥x−ai∥\log_{10}\|\mathbf{x}-\mathbf{a}_i\|
因此非凸、无闭式解，可能依赖初值。LSRE 是在 RSS 转换为乘性距离模型后构造的相对误差准则，可以看作针对乘性误差结构的替代估计准则，并且更适合通过 SDP 松弛求解。

Q03：为什么 SDP 可以解决非凸问题？
回答要点
原始问题的非凸性来自距离平方、倒数项和 rank 约束。通过矩阵提升把二次项线性化，再引入 ui,viu_i,v_i 和 Schur 补处理倒数项，最后丢弃 rank 约束，得到凸 SDP。SDP 求得的是原问题的半定松弛解，不是严格保证全局最优的原问题解。

Q04：丢掉 rank 约束会不会不准确？
回答要点
会有松弛误差风险。如果松弛紧，解可以很好恢复位置；如果高秩，恢复结果可能是近似的。本项目通过仿真实验验证定位误差，并可记录矩阵特征值或 rank 指标作为数值诊断。

Q05：协作定位为什么能提高精度？
回答要点
非协作只利用 source-anchor 测量；协作还利用 source-source 测量。source-source 边为未知节点之间增加额外距离约束，尤其在锚点少或节点离锚较远时，可以补充锚点信息。但协作提升依赖通信图连通性和 source-source 测量质量，不是无条件成立。

Q06：通信半径为什么会影响定位？
回答要点
通信半径决定哪些 RSS 测量可用。半径小，边少，图可能断连；半径增大，边增多，约束增强；当网络接近全连接后，继续增大半径不会显著增加新信息，因此性能提升趋于饱和。

Q07：你的 P0P_0 和 β\beta 怎么获得？
回答要点
第一版假设 P0P_0 和 β\beta 已知，可由系统标定或先验环境测量得到。未知 P0P_0 和未知 β\beta 是重要拓展方向，相关文献已经有联合估计方法，但不纳入本项目第一版主线。

Q08：为什么不考虑 NLOS？
回答要点
本项目第一版聚焦 log-normal shadowing 下的 RSS 相对误差定位，暂不引入 NLOS 偏置。NLOS 会带来额外正偏差或路径损耗项，需要修改测量模型和鲁棒估计方法，适合作为未来工作。

Q09：为什么只做仿真，不做真实实验？
回答要点
本项目定位为算法设计与 MATLAB/CVX 数值仿真验证。真实实验需要硬件设备、环境标定、RSS 采集、NLOS 和多径处理，会显著扩大工作量。已有文献中也有部分真实实验可作为参考，但第一版以可控仿真验证算法机制为主。

Q10：CVX 求解这么慢，实际能用吗？
回答要点
SDP 方法的优势是精度和稳定性，代价是计算复杂度高。本项目主要验证算法原理和性能趋势。实际大规模部署时，可以考虑 SOCP 近似、分布式优化、低秩方法、初始化后局部优化等低复杂度扩展。

9. 每个风险的处理策略总表
编号风险名称等级第一版处理R01RSS/path-loss 符号方向混淆A统一 RSS 模型，path-loss 文献先转换R02P0,L0,PTP_0,L_0,P_T 混淆A第一版固定 known P0P_0R03β,γ\beta,\gamma 不统一B全文统一 β\betaR04d0d_0 被省略B公式保留 d0d_0，代码设 1 mR05dB 噪声与距离域噪声混淆A明确加性高斯到乘性对数正态R06已知/未知参数边界不清A单独列问题假设R07LARE/LSRE 混淆A实现 LSRE，LARE 只作递进R08两类相对误差分母混淆B采用双向相对误差R09LSRE 常数项处理不明B说明 −2-2 可省略R10距离与平方距离混淆A强制变量命名R11Schur 补方向写错A统一 LMI 写法R12忘记 rank 松弛B论文说明 SDR 是松弛R13CVX 违反 DCPA禁止变量倒数，使用 u,vu,vR14协作矩阵维度错A固定 Z∈SN+2Z\in S^{N+2} 布局R15非协作/协作 solver 混用B分两个 solverR16不检查 CVX statusB记录 status 和 failure rateR17数值尺度不稳定B设置 dmin⁡d_{\min}，控制区域尺度R18估计点出界C默认不约束，统计出界率R19图断连不可定位A记录节点度和孤立点R20全连接/有限半径混用B明确 modeR21source-source 边重复计数B只取 i<ji<jR22协作效果过度美化C条件化表述R23MC 次数不足B分 smoke/debug/formal 层R24不记录失败率B保存 valid/failed runsR25对比算法不公平B同信息量对比与协作价值对比分开R26文献参数照搬导致算不完C先小规模，后正式规模R27真实实验过度承诺C放展望R28非 LSRE 文献误写成 LSREA文献分层R29unknown P0P_0 文献混入主线A放拓展R30年份/DOI 信息不一致C写参考文献前人工核对R31OCR 公式缺失A关键公式回 PDF 核对R32贡献表述夸大B写“设计与实现”，不写完全原创R33旧方法删太干净B保留 ML/LS/WLS/SDP/SOCP/CRLBR34拓展方向写散主线B主线只保留 known P0,βP_0,\betaR35结果描述绝对化C使用条件化结论

10. 最终施工检查清单
10.1 写代码前必须确认

```
[ ] RSS 模型统一为 P = P0 - 10*beta*log10(d/d0) + n[ ] 噪声在 dB 域加入[ ] 距离反演公式包含 d0[ ] d_tilde 与 d_tilde_sq 分开[ ] u 表示估计平方距离[ ] v 表示 1/u 的上界[ ] Schur LMI 写成 [v 1; 1 u] >= 0[ ] 非协作和协作 solver 分开[ ] CVX status 被记录[ ] 失败样本不被静默纳入 RMSE
```

10.2 写论文前必须确认

```
[ ] 所有 path-loss 文献已转换成 RSS 表达[ ] P0/L0/PT 定义没有混用[ ] beta/gamma 统一为 beta[ ] LARE 与 LSRE 分清楚[ ] LSRE 展开说明常数项省略[ ] SDR 是半定松弛，不写成严格等价全局求解[ ] unknown P0/unknown beta/NLOS/real test 放到拓展[ ] 旧方法 ML/LS/LLS/WLS/SDP/SOCP/CRLB 都保留[ ] 实验参数表与代码配置一致[ ] 所有引用信息人工核对
```

10.3 做实验前必须确认

```
[ ] 固定随机种子[ ] smoke test 能通过[ ] 无噪声场景误差接近 0[ ] 低噪声场景 RMSE 合理[ ] 高噪声场景不出现大量 CVX failed[ ] 通信半径实验记录平均边数[ ] 协作图记录孤立节点数[ ] runtime 统一计时[ ] 每组实验保存 cfg + stats + raw_errors
```

11. 本章对后续 00_知识库总览的作用
本章相当于给整个知识库加了一层“保险”。后面写 00_知识库总览与主线地图时，应把主线明确收束为：
RSS 模型→距离反演→乘性误差→相对误差准则→LSRE 展开→SDR/SDP→非协作 LSRE-SDP→协作 LSRE-SDP→仿真实验验证\text{RSS 模型}
\rightarrow
\text{距离反演}
\rightarrow
\text{乘性误差}
\rightarrow
\text{相对误差准则}
\rightarrow
\text{LSRE 展开}
\rightarrow
\text{SDR/SDP}
\rightarrow
\text{非协作 LSRE-SDP}
\rightarrow
\text{协作 LSRE-SDP}
\rightarrow
\text{仿真实验验证}
同时把本章风险压缩成三个核心提醒：

模型别写反：RSS / path-loss、P0/L0/PTP_0/L_0/P_T、β/γ\beta/\gamma 必须统一。

推导别跳步：乘性误差、LSRE 展开、Schur 补、SDR 松弛必须讲清楚。

实验别只画图：CVX status、图连通性、失败率、runtime、参数一致性必须记录。

第十章完成。

---


继续11章Show moreShow less

---


我先把第十一章定义为“从知识库到论文/项目文档的落地映射”，因为原目录到 10 章结束；这一章会补上前十章如何转化为毕业论文、算法文档和代码实现。

---


按你原流程，“第 11 步”其实不是生成 11_xxx.md，而是最后反向生成：
00_知识库总览与主线地图.md
因为你一开始就规定：00_知识库总览与主线地图.md 要最后再写，作用是建立在 01–10 各章完成之后，对整个知识库做总览和主线收束。
下面开始第 11 步。

00_知识库总览与主线地图
1. 知识库目标
1.1 人话解释
这个知识库不是文献综述，也不是代码说明书，也不是项目实现文档。
它的真正作用是：

把 8 篇文献卡片中分散的知识，重新打散、重组，形成服务于本科毕业设计的“主题级知识系统”。

也就是说，文献卡片阶段解决的是：

```
每篇论文分别讲了什么？
```

而知识库阶段解决的是：

```
我的毕业设计需要怎样理解 RSS 定位问题？为什么需要相对误差？旧方法在主线里处于什么位置？LSRE-SDP 是怎么一步步推出来的？非协作和协作怎么统一？实验应该如何证明方法有效？哪些内容是拓展，不应该混入第一版主线？
```

因此，knowledge_base_v0.1 的核心目标不是“把论文内容搬过来”，而是把论文内容变成毕业设计可用的知识骨架。
1.2 本知识库服务的最终对象
本知识库后续主要服务四类文档：

```
1. 毕业论文正文2. 算法推导文档3. 项目设计 / 实现文档4. 实验验证与结果分析文档
```

它们之间的关系可以理解为：

```
文献卡片  ↓主题级知识库  ↓算法推导文档 / 项目实现文档 / 实验文档  ↓毕业论文正文
```

其中，知识库不直接等于论文正文，但论文正文中的许多段落、公式和逻辑递进都应从知识库中提取。
1.3 本知识库的主线约束
本项目题目方向是：
基于相对误差准则的 RSS 定位算法设计\text{基于相对误差准则的 RSS 定位算法设计}
因此，知识库的主线必须围绕：
RSS 模型→距离反演→乘性误差→相对误差准则→LARE/LSRE→SDP/SDR→非协作 LSRE-SDP→协作 LSRE-SDP→MATLAB/CVX 仿真验证\text{RSS 模型}
\rightarrow
\text{距离反演}
\rightarrow
\text{乘性误差}
\rightarrow
\text{相对误差准则}
\rightarrow
\text{LARE/LSRE}
\rightarrow
\text{SDP/SDR}
\rightarrow
\text{非协作 LSRE-SDP}
\rightarrow
\text{协作 LSRE-SDP}
\rightarrow
\text{MATLAB/CVX 仿真验证}
这个主线来自项目最初设定：RSS/RSSI 定位因无需额外硬件、实现简单、成本低而适合资源受限 WSN；传统 LS、LLS、WLS、ML 等方法面对 RSS 对数路径损耗模型时存在非线性、非凸性和线性化误差；而 RSS 在功率域/距离域下呈乘性误差结构，因此相对误差准则更适合描述这种误差。

2. 毕业设计核心主线
2.1 一句话主线
本毕业设计的主线可以压缩为一句话：

在已知 P0P_0、已知路径损耗指数 β\beta、已知锚节点位置的 WSN 场景下，将 RSS 对数路径损耗模型转换为距离域乘性误差模型，基于相对误差准则构造 LSRE 目标函数，并通过 SDP/SDR 松弛分别实现非协作和协作 RSS 定位，最后用 MATLAB/CVX 仿真验证其相对传统方法的定位性能。

2.2 主线不是什么
本项目第一版主线不是：

```
1. unknown P0 联合估计2. unknown beta / PLE 联合估计3. NLOS 鲁棒定位4. 锚节点位置不确定定位5. 真实硬件 RSS 实验6. 分布式协作定位7. 大规模低复杂度 SDP8. mixed SDP-SOCP 完整复现9. 3D 定位主线10. TOA/TDOA/AOA 融合定位
```

这些内容可以进入：

```
拓展方向相关工作未来工作风险清单
```

但不能混入第一版核心算法，否则主线会发散。
2.3 主线的已知条件
第一版统一假设：
P0 已知P_0 \text{ 已知}
β 已知\beta \text{ 已知}
d0 已知，通常取 1 md_0 \text{ 已知，通常取 } 1\text{ m}
ai 已知\mathbf{a}_i \text{ 已知}
ni∼N(0,σdB2)n_i\sim\mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
不估计：
P0,β,d0,NLOS bias,anchor errorP_0,\quad \beta,\quad d_0,\quad \text{NLOS bias},\quad \text{anchor error}
这与 Wang 2019 主线高度一致：该文献明确采用已知 P0P_0、已知 β\beta、已知 d0d_0，并给出非协作和协作 LSRE-SDP 框架，是本项目主算法母本。

3. 知识递进路线图
3.1 总体递进图
整个知识库可以看成一条逐步收束的链：

```
01 场景层  ↓02 测量模型层  ↓03 传统方法层  ↓04 相对误差准则层  ↓05 优化工具层  ↓06 非协作算法层  ↓07 协作算法层  ↓08 拓展方向层  ↓09 实验验证层  ↓10 风险控制层
```

对应关系如下：
层级解决的问题对应章节场景层定位发生在哪里？有哪些节点和边？01测量模型层RSS 如何由距离产生？为什么变成乘性误差？02传统方法层旧方法为什么出现？为什么不够？03准则层为什么从绝对误差转向相对误差？04优化层SDP/SDR/Schur 补如何把非凸问题变成凸松弛？05非协作算法层单未知节点 LSRE-SDP 如何建模？06协作算法层多未知节点和 source-source 边如何进入 SDP？07拓展层unknown P0P_0、unknown β\beta、NLOS 等如何保留？08实验层如何验证算法有效？09风险层哪些地方最容易写错、实现错、解释错？10
3.2 从“问题发生在哪里”到“为什么需要 RSS”
第一步不是直接写算法，而是先建立场景：

```
WSN锚节点未知节点非协作协作source-anchor 边source-source 边通信半径全连接 / 非全连接集中式处理
```

原因是：RSS 定位不是抽象优化题，而是发生在无线传感器网络中的节点定位问题。节点类型、边集合和通信半径会直接决定后续 RSS 测量集合，也决定非协作和协作 SDP 的变量规模。
3.3 从 RSS 模型到乘性误差
核心模型为：
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
其中：
di=∥x−ai∥d_i=\|\mathbf{x}-\mathbf{a}_i\|
ni∼N(0,σdB2)n_i\sim \mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
距离反演：
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
代入 RSS 模型：
d~i=di10−ni10β=diεi\tilde d_i
=
d_i 10^{-\frac{n_i}{10\beta}}
=
d_i\varepsilon_i
其中：
εi=10−ni10β\varepsilon_i=10^{-\frac{n_i}{10\beta}}
这一步是整个项目的理论转折点。
dB 域里噪声是加性高斯噪声；距离域里误差变成乘性对数正态噪声。相对误差准则之所以合理，正是因为它更适合乘性误差结构。
3.4 从传统方法到相对误差
传统方法大致有几类：

```
MLLSLLSWLS传统 SDPSOCPTaylor 近似方法SDP/SOCP 凸松弛方法
```

这些方法都应该保留，因为它们不是废弃内容，而是论文递进逻辑的一部分：

```
ML：统计意义自然，但非凸、难求全局最优LS/LLS：简单快速，但依赖距离反演和线性化WLS：考虑权重，但仍可能受模型近似影响传统 SDP/SOCP：缓解非凸问题，但目标函数未必匹配乘性误差LSRE-SDP：在乘性误差结构下引入相对误差，并通过 SDP 求解
```

因此，第三章的作用不是“否定旧方法”，而是解释：

```
旧方法为什么合理？旧方法解决了什么？旧方法又留下了什么？为什么主线要走向相对误差？
```

3.5 从 LARE 到 LSRE
相对误差可以有两个分母：
相对于真实距离：
d~i−didi\frac{\tilde d_i-d_i}{d_i}
相对于测量距离：
d~i−did~i\frac{\tilde d_i-d_i}{\tilde d_i}
LARE 更强调绝对相对误差：
∑i(∣d~i−didi∣+∣d~i−did~i∣)\sum_i
\left(
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
\right)
LSRE 则平方化：
∑i(∣d~i−didi∣+∣d~i−did~i∣)2\sum_i
\left(
\left|
\frac{\tilde d_i-d_i}{d_i}
\right|
+
\left|
\frac{\tilde d_i-d_i}{\tilde d_i}
\right|
\right)^2
在进入 SDP 推导时，LSRE 更方便处理。展开后得到核心形式：
d~i2di2+di2d~i2−2\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
-
2
常数项 −2-2 不影响优化，因此目标可写为：
min⁡∑i(d~i2di2+di2d~i2)\min
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
引入：
ui=di2u_i=d_i^2
vi≥1uiv_i\ge \frac{1}{u_i}
目标变为：
min⁡∑i(uid~i2+d~i2vi)\min
\sum_i
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
\right)
这就是后续 LSRE-SDP 的目标函数核心。项目当前实现文档也已经把 LSRE-SDP 目标归纳为：

```
min Σ(u_i/d̃²_i + d̃²_i·v_i)
```

并说明非协作和协作均使用 SDP 决策矩阵。

4. 各章节说明
4.1 01_WSN定位场景与节点布局.md
章节定位
这一章回答：

```
定位问题发生在哪里？网络里有哪些节点？哪些节点位置已知？哪些节点位置未知？哪些节点之间有 RSS 测量？
```

核心知识
包括：

```
WSNanchor node / reference nodesource node / target node / unknown node非协作定位协作定位单目标 / 多目标2D / 3D方形区域圆形部署边界锚点随机部署通信半径source-anchor 边source-source 边集中式处理真实实验 / 仿真环境
```

对主线的作用
它为后续所有公式提供索引集合。
非协作中：
A\mathcal{A}
表示可见锚点集合。
协作中：
Aj\mathcal{A}_j
表示第 jj 个未知节点可见的锚点集合。
Bj\mathcal{B}_j
表示第 jj 个未知节点可见的其他未知节点集合。
如果没有第一章，后续 RSS 模型中的 PiP_i、PijP_{ij}、did_i、dijd_{ij} 就没有清晰场景含义。

4.2 02_RSS测量模型与乘性误差.md
章节定位
这一章回答：

```
RSS 测量如何由距离产生？为什么 RSS 模型从 dB 域转到距离域后变成乘性误差？
```

核心公式
Pi=P0−10βlog⁡10did0+niP_i
=
P_0
-
10\beta\log_{10}\frac{d_i}{d_0}
+
n_i
d~i=d010P0−Pi10β\tilde d_i
=
d_0 10^{\frac{P_0-P_i}{10\beta}}
d~i=diεi\tilde d_i=d_i\varepsilon_i
对主线的作用
这是相对误差准则的理论入口。
如果不讲清乘性误差，后续“为什么不用普通绝对误差，而用相对误差”就会变成主观选择。
本章必须保持的边界
本章只讲测量模型，不深入 LSRE，不推 SDP。

4.3 03_传统RSS定位方法与凸松弛路线.md
章节定位
这一章回答：

```
已有方法为什么出现？它们的合理性在哪里？为什么还需要相对误差路线？
```

核心内容
包括：

```
ML 的自然性和非凸性LS / LLS 的线性化思想WLS 的加权思想传统 SDP 的提升思想SOCP 的锥松弛思想Ouyang / Tomic 路线传统路线留下的问题
```

对主线的作用
它负责把“旧方法”变成“递进材料”。
论文中不能直接从 RSS 模型跳到 LSRE-SDP，否则读者会觉得：

```
为什么不用 ML？为什么不用 LS？为什么不用 WLS？为什么不用普通 SDP？
```

第三章就是回答这些问题。
特别注意
不要把旧方法写成无用方法。
正确写法是：

```
旧方法是必要的理论台阶；相对误差路线是在它们基础上的进一步修正。
```

4.4 04_相对误差准则_LARE_LSRE.md
章节定位
这一章回答：

```
为什么乘性误差适合相对误差？LARE 和 LSRE 是什么？为什么最终使用 LSRE？
```

核心公式
ei(1)=d~i−didie_i^{(1)}
=
\frac{\tilde d_i-d_i}{d_i}
ei(2)=d~i−did~ie_i^{(2)}
=
\frac{\tilde d_i-d_i}{\tilde d_i}
min⁡∑i(d~i2di2+di2d~i2)\min
\sum_i
\left(
\frac{\tilde d_i^2}{d_i^2}
+
\frac{d_i^2}{\tilde d_i^2}
\right)
对主线的作用
这是项目题目中“相对误差准则”的核心章节。
本科论文中，这一章对应算法设计的理论依据部分。
特别注意
需要明确：

```
LARE 是理论递进；LSRE 是第一版实现主线。
```

4.5 05_SDP_SDR_Schur补与CVX求解.md
章节定位
这一章回答：

```
为什么 LSRE 原始问题仍然非凸？怎样通过 SDP/SDR/Schur 补转为凸松弛？CVX 如何求？
```

核心知识
包括：

```
非凸定位问题矩阵提升Z = zz^Trank-one 约束SDR 去掉 rank 约束Schur 补LMICVX DCP 规则半正定变量解恢复
```

核心约束
vi≥1uiv_i\ge \frac{1}{u_i}
可通过 Schur 补写为：
[vi11ui]⪰0\begin{bmatrix}
v_i & 1\\
1 & u_i
\end{bmatrix}
\succeq 0
对主线的作用
这一章是从“准则”到“可求解算法”的桥。
没有它，LSRE 只是一个非凸目标；有了 SDP/SDR/Schur 补，才能进入 MATLAB/CVX 实现。

4.6 06_非协作RSS_LSRE_SDP知识条目.md
章节定位
这一章回答：

```
单个未知节点如何用 LSRE-SDP 定位？
```

场景
x∈R2\mathbf{x}\in\mathbb{R}^2
ai,i∈A\mathbf{a}_i,\quad i\in\mathcal{A}
测量
Pi=P0−10βlog⁡10∥x−ai∥d0+niP_i=P_0-10\beta\log_{10}\frac{\|\mathbf{x}-\mathbf{a}_i\|}{d_0}+n_i
反演
d~i=d010P0−Pi10β\tilde d_i=d_0 10^{\frac{P_0-P_i}{10\beta}}
目标
min⁡∑i∈A(uid~i2+d~i2vi)\min
\sum_{i\in\mathcal{A}}
\left(
\frac{u_i}{\tilde d_i^2}
+
\tilde d_i^2 v_i
\right)
对主线的作用
这是第一版必须实现的核心算法之一。
它适合做：

```
非协作 RMSE vs sigma非协作 RMSE vs anchor numberLS / SDP / LSRE-SDP 对比
```

4.7 07_协作RSS_LSRE_SDP知识条目.md
章节定位
这一章回答：

```
多个未知节点如何联合定位？source-source RSS 边如何进入目标函数和 SDP？
```

场景
xj∈R2,j=1,…,N\mathbf{x}_j\in\mathbb{R}^2,\quad j=1,\dots,N
source-anchor 距离：
dijA=∥xj−ai∥d_{ij}^{A}
=
\|\mathbf{x}_j-\mathbf{a}_i\|
source-source 距离：
dijB=∥xj−xi∥d_{ij}^{B}
=
\|\mathbf{x}_j-\mathbf{x}_i\|
统一测量
Pij=P0−10βlog⁡10dijd0+nijP_{ij}=P_0-10\beta\log_{10}\frac{d_{ij}}{d_0}+n_{ij}
d~ij=d010P0−Pij10β\tilde d_{ij}=d_0 10^{\frac{P_0-P_{ij}}{10\beta}}
目标
min⁡∑(i,j)∈E(uijd~ij2+d~ij2vij)\min
\sum_{(i,j)\in\mathcal{E}}
\left(
\frac{u_{ij}}{\tilde d_{ij}^2}
+
\tilde d_{ij}^2v_{ij}
\right)
其中：
E=ESA∪ESS\mathcal{E}
=
\mathcal{E}_{SA}
\cup
\mathcal{E}_{SS}
对主线的作用
这是项目的第二个核心算法，也是“协作定位”标题价值所在。
它适合做：

```
协作 vs 非协作RMSE vs 通信半径RMSE vs 目标节点数量边数 / 连通性 / runtime 分析
```

4.8 08_拓展方向_unknownP0_unknownBeta_NLOS_realTest.md
章节定位
这一章回答：

```
哪些内容重要，但不进入第一版主线？
```

拓展内容
包括：

```
unknown P0unknown beta / PLENLOSanchor uncertaintyreal field testmixed SDP-SOCP3D分布式算法大规模低复杂度算法
```

对主线的作用
它的作用不是扩充第一版算法，而是保护主线：

```
知道这些方向存在；知道为什么第一版不做；知道论文展望怎么写；避免把拓展方向错误混入主算法。
```

4.9 09_实验验证体系知识库.md
章节定位
这一章回答：

```
文献中如何验证 RSS 定位算法？本项目应该如何设计实验？
```

核心实验
包括：

```
RMSE vs sigmaRMSE vs anchor numberRMSE vs target numberRMSE vs communication rangeanchor deployment comparisonruntime comparisonCRLB comparison真实实验参考
```

对主线的作用
它负责把算法变成可验证结果。
没有实验体系，项目只能停留在公式层面。
后续需要返工点
第九章目前偏“实验提纲”，后续应返工成：

```
每个实验：- 实验目的- 变量- 固定参数- 对比算法- 输出图- 预期趋势- 失败风险- 代码入口- 可写入论文的位置
```

4.10 10_待核对问题与风险清单.md
章节定位
这一章回答：

```
哪些地方最容易写错？哪些地方会导致实现失败？哪些地方答辩时容易被问？
```

核心风险
包括：

```
RSS / path-loss 符号方向混淆P0 / L0 / PT 混淆beta / gamma 混淆dB 域噪声与距离域噪声混淆LARE / LSRE 混淆Schur 补写错CVX 违反 DCP协作图断连实验失败率未记录对比算法不公平拓展方向混入主线
```

对主线的作用
第十章是整个知识库的质量控制层。
它提醒后续写论文和写代码时：

```
不要只求逻辑顺；还要防止模型错、公式错、实现错、实验解释错。
```

5. 主线知识
5.1 主线知识一：WSN 节点定位场景
人话解释
WSN 节点定位问题中，网络里有两类核心节点：

```
锚节点：位置已知未知节点：位置待估
```

非协作定位只使用未知节点与锚节点之间的 RSS 测量。
协作定位额外使用未知节点之间的 RSS 测量。
数学表达
锚节点：
ai,i=1,…,M\mathbf{a}_i,\quad i=1,\dots,M
未知节点：
xj,j=1,…,N\mathbf{x}_j,\quad j=1,\dots,N
source-anchor 边：
(i,j)∈ESA(i,j)\in\mathcal{E}_{SA}
source-source 边：
(i,j)∈ESS(i,j)\in\mathcal{E}_{SS}
总边集合：
E=ESA∪ESS\mathcal{E}=\mathcal{E}_{SA}\cup\mathcal{E}_{SS}
对毕业设计的作用
这是所有测量、算法和实验的基础。

5.2 主线知识二：RSS log-normal shadowing 模型
人话解释
RSS 会随着距离增大而衰减，同时受到阴影噪声影响。通常在 dB 域建模，因为 dB 域下路径损耗和噪声表达更自然。
数学表达
Pij=P0−10βlog⁡10dijd0+nijP_{ij}=P_0-10\beta\log_{10}\frac{d_{ij}}{d_0}+n_{ij}
其中：
nij∼N(0,σdB2)n_{ij}\sim\mathcal{N}(0,\sigma_{\mathrm{dB}}^2)
对毕业设计的作用
这是项目的物理测量模型。所有算法和仿真都从这个模型出发。

5.3 主线知识三：距离反演与乘性误差
人话解释
RSS 测量可以反推出一个“测量距离”：
d~ij\tilde d_{ij}
但这个测量距离不是简单的：
dij+高斯噪声d_{ij}+\text{高斯噪声}
而是：
dij×乘性噪声d_{ij}\times\text{乘性噪声}
数学表达
d~ij=d010P0−Pij10β\tilde d_{ij}
=
d_0 10^{\frac{P_0-P_{ij}}{10\beta}}
d~ij=dij10−nij10β\tilde d_{ij}
=
d_{ij}
10^{-\frac{n_{ij}}{10\beta}}
d~ij=dijεij\tilde d_{ij}
=
d_{ij}\varepsilon_{ij}
对毕业设计的作用
这是从 RSS 模型走向相对误差准则的关键桥梁。

5.4 主线知识四：相对误差准则
人话解释
乘性误差下，绝对误差会随距离尺度变化。相对误差通过除以真实量或测量量，能更合理地衡量误差比例。
数学表达
d~ij−dijdij\frac{\tilde d_{ij}-d_{ij}}{d_{ij}}
d~ij−dijd~ij\frac{\tilde d_{ij}-d_{ij}}{\tilde d_{ij}}
对毕业设计的作用
这是题目中“相对误差准则”的理论核心。

5.5 主线知识五：LSRE 目标
人话解释
为了适合优化求解，把相对误差平方化，形成 LSRE 目标。
数学表达
min⁡∑(i,j)∈E(d~ij2dij2+dij2d~ij2)\min
\sum_{(i,j)\in\mathcal{E}}
\left(
\frac{\tilde d_{ij}^2}{d_{ij}^2}
+
\frac{d_{ij}^2}{\tilde d_{ij}^2}
\right)
引入：
uij=dij2u_{ij}=d_{ij}^2
vij≥1uijv_{ij}\ge \frac{1}{u_{ij}}
得到：
min⁡∑(i,j)∈E(uijd~ij2+d~ij2vij)\min
\sum_{(i,j)\in\mathcal{E}}
\left(
\frac{u_{ij}}{\tilde d_{ij}^2}
+
\tilde d_{ij}^2 v_{ij}
\right)
对毕业设计的作用
这是非协作和协作 LSRE-SDP 共享的目标函数骨架。

5.6 主线知识六：SDP/SDR 求解
人话解释
LSRE 原始目标仍然非凸，因为：

```
距离是未知位置的非线性函数存在平方距离存在倒数项存在 rank-one 结构
```

通过 SDP/SDR，可以把原问题松弛成 CVX 可解的凸问题。
数学表达
Schur 补：
[vij11uij]⪰0\begin{bmatrix}
v_{ij} & 1\\
1 & u_{ij}
\end{bmatrix}
\succeq 0
矩阵提升：
Z⪰0Z\succeq 0
rank-one 约束被松弛：
Z=zzT,rank⁡(Z)=1Z=zz^T,\quad \operatorname{rank}(Z)=1
变成：
Z⪰0Z\succeq 0
对毕业设计的作用
这是算法从“数学目标”变成“可实现求解器”的关键。

5.7 主线知识七：非协作 LSRE-SDP
人话解释
非协作场景下，一个未知节点单独定位。它只使用锚节点 RSS 测量。
核心结构

```
输入：anchor_pos, RSS, P0, beta, d0计算：d_tilde构造：u, v, Z求解：CVX SDP输出：x_est评价：RMSE
```

对毕业设计的作用
这是第一版最小闭环算法。

5.8 主线知识八：协作 LSRE-SDP
人话解释
协作场景下，多个未知节点联合定位。除了锚点测量，还使用未知节点之间的 RSS 测量。
核心结构

```
输入：anchor_pos, target RSS, target-target RSS, edges计算：每条边的 d_tilde构造：全局 Z 矩阵求解：CVX SDP输出：所有 target 的 x_est评价：协作 RMSE / runtime / 连通性
```

对毕业设计的作用
这是项目从“普通 RSS 定位”扩展到“协作 RSS 定位”的关键。

6. 递进知识
6.1 ML 的递进价值
ML 是最自然的统计估计方法。
dB 域高斯噪声下，ML 目标通常写成：
min⁡x∑i(Pi−P0+10βlog⁡10∥x−ai∥d0)2\min_{\mathbf{x}}
\sum_i
\left(
P_i-P_0+10\beta\log_{10}\frac{\|\mathbf{x}-\mathbf{a}_i\|}{d_0}
\right)^2
它的问题是：

```
含有 log(norm)非凸无闭式解可能依赖初始化
```

对本项目的作用：

```
作为理论起点，说明为什么直接 ML 不方便。
```

6.2 LS / LLS 的递进价值
LS / LLS 的价值是简单、快、易实现。
它们通常先把 RSS 转为距离，再通过线性化或锚点差分求解。
问题是：

```
RSS 反演距离误差是乘性的线性化会引入近似误差高噪声下性能下降明显
```

对本项目的作用：

```
作为低复杂度基线。
```

6.3 WLS 的递进价值
WLS 引入权重，试图让不同测量对目标函数贡献更合理。
问题是：

```
权重依赖噪声模型若模型不准确，权重不一定有效仍未根本处理乘性误差结构
```

对本项目的作用：

```
作为 LS 与 SDP 之间的中间台阶。
```

6.4 传统 SDP/SOCP 的递进价值
传统 SDP/SOCP 解决的是：

```
定位问题非凸距离约束难处理需要凸松弛
```

但它们的目标函数未必是相对误差准则，很多仍来自绝对误差、Taylor 近似或 ML 近似。
对本项目的作用：

```
提供凸松弛工具；但 LSRE 才是本项目准则主线。
```

6.5 CRLB 的递进价值
CRLB 是理论性能下界。
它不参与定位求解，但可以作为实验参考：
cov(θ^)⪰J−1(θ)\mathrm{cov}(\hat{\theta})\succeq J^{-1}(\theta)
对本项目的作用：

```
说明算法距离理论最优还有多远。
```

7. 拓展知识
7.1 unknown P0P_0
位置
拓展方向。
为什么重要
实际系统中参考功率可能未知，需要联合估计位置和 P0P_0。
为什么第一版不做
因为会引入额外变量，使问题从：
min⁡x\min_{\mathbf{x}}
变成：
min⁡x,P0\min_{\mathbf{x},P_0}
并导致指数变量、复合变量和更复杂 SDP 推导。
写入位置

```
相关工作拓展方向总结与展望
```

7.2 unknown β\beta / PLE
位置
拓展方向。
为什么重要
路径损耗指数依赖环境，室内、室外、遮挡、设备高度不同都会改变 β\beta。
为什么第一版不做
联合估计 β\beta 会使 RSS 模型中的指数和对数项更复杂，容易偏离主线。
写入位置

```
模型假设局限性未来工作
```

7.3 NLOS
位置
拓展方向。
为什么重要
NLOS 会引入额外路径损耗或偏置，使 RSS 测量不再只满足 log-normal shadowing。
为什么第一版不做
需要额外的 NLOS 检测、鲁棒估计或偏置建模。
写入位置

```
局限性未来工作
```

7.4 anchor uncertainty
位置
拓展方向。
为什么重要
锚节点位置误差会直接影响定位结果。
为什么第一版不做
第一版假设锚节点坐标准确已知。若引入锚点误差，需要扩展变量和不确定性约束。

7.5 real field test
位置
拓展方向。
为什么重要
真实 RSS 会受到硬件、天线、环境、多径、人体遮挡、设备差异影响。
为什么第一版不做
需要真实设备采集和标定，工作量大，不适合作为第一版主线。

7.6 mixed SDP-SOCP
位置
拓展方向 / 对比方法。
为什么重要
可能在部分场景下比纯 SDP 更高效。
为什么第一版不做
mixed SDP-SOCP 通常服务于 unknown transmit power 或其他扩展设定，与 known P0P_0 LSRE-SDP 主线不同。

8. 暂不处理内容
第一版明确暂不处理：

```
1. unknown P0 主算法实现2. unknown beta 主算法实现3. NLOS 鲁棒定位4. 锚点位置误差5. 真实硬件实验6. 3D 主实验7. 分布式 SDP8. 大规模网络低复杂度优化9. mixed SDP-SOCP 完整复现10. TOA/TDOA/AOA 融合
```

这些内容不删除，而是放入：

```
第 08 章拓展方向第 10 章风险清单论文展望
```

9. 后续如何发展为项目实现文档
9.1 从知识库到代码模块
知识库可以自然映射到项目代码。
知识库内容对应代码模块WSN 场景与节点布局generate_network.m通信半径与边集合build_edges.mRSS 测量模型rss_from_distance.m / path_loss_model.mRSS 距离反演distance_from_rss.m非协作 LSRE-SDPsolve_noncoop_lsre_sdp.m协作 LSRE-SDPsolve_coop_lsre_sdp.mLS / SDP baselinesolve_noncoop_ls.m / solve_noncoop_sdp.mRMSE 评价calc_rmse.m / evaluate_solution.msigma 实验exp08_formal_sigma_sweep.mtarget 数实验exp09_formal_targets_sweep.m通信半径实验exp10_formal_comm_range_sweep.m锚点部署实验exp11_formal_anchor_deployment_sweep.m绘图plot_formal_rmse_vs_*.m冒烟测试run_smoke.m / test_smoke.m
项目架构文档中已经存在 src/sim、src/model、src/solver、src/metrics、experiments、plotting、tests 等模块，并且已经把非协作 LSRE-SDP、协作 LSRE-SDP、Ouyang 2010 SDP baseline 和正式实验包列入目录结构。

9.2 从知识库到算法推导文档
算法推导文档建议按以下顺序写：

```
1. RSS log-normal shadowing 模型2. RSS 到距离的指数反演3. 乘性误差模型4. 相对误差准则5. LARE 到 LSRE6. LSRE 展开并去掉常数项7. 引入 u = d²8. 引入 v ≥ 1/u9. Schur 补 LMI10. 矩阵提升11. rank-one 约束与 SDR12. 非协作 SDP 形式13. 协作 SDP 形式14. 位置恢复15. CVX 求解说明
```

这个顺序应严格服务主线，不要在中途插入 unknown P0P_0、unknown β\beta 或 NLOS。

9.3 从知识库到毕业论文结构
建议毕业论文正文结构如下：

```
第 1 章 绪论第 2 章 RSS 定位模型与相关方法第 3 章 基于相对误差准则的非协作 RSS 定位算法第 4 章 基于相对误差准则的协作 RSS 定位算法第 5 章 仿真实验与结果分析第 6 章 总结与展望
```

第 1 章 绪论
使用知识库：

```
01 场景03 传统方法08 拓展方向10 风险与局限
```

重点写：

```
WSN 定位意义RSS 定位优点传统方法不足相对误差准则动机本文主要工作
```

第 2 章 RSS 定位模型与相关方法
使用知识库：

```
0102030405
```

重点写：

```
节点模型RSS 模型距离反演乘性误差ML/LS/LLS/WLS/SDP/SOCP相对误差准则SDP 基础
```

第 3 章 非协作 LSRE-SDP
使用知识库：

```
04050610
```

重点写：

```
非协作问题定义LSRE 目标SDP 松弛CVX 求解算法流程复杂度与风险
```

第 4 章 协作 LSRE-SDP
使用知识库：

```
01050710
```

重点写：

```
协作边集合source-anchor 与 source-source 测量联合 LSRE 目标协作 SDP通信半径与图连通性
```

第 5 章 仿真实验
使用知识库：

```
0910
```

重点写：

```
实验环境参数设置对比算法RMSE vs sigmaRMSE vs anchorsRMSE vs targetsRMSE vs communication rangeruntime结果分析
```

第 6 章 总结与展望
使用知识库：

```
081000
```

重点写：

```
本文完成内容算法优势局限性unknown P0unknown betaNLOS真实实验大规模优化
```

10. 知识库主线压缩版
如果后续需要在论文摘要或答辩中快速讲清本项目，可以使用以下版本：

本项目面向 WSN 中基于 RSS 的节点定位问题。首先建立已知锚节点、未知源节点以及非协作/协作测量边的定位场景；然后基于 log-normal shadowing RSS 模型，推导 RSS 从 dB 域到距离域的指数反演关系，说明距离域误差具有乘性结构；在此基础上引入相对误差准则，并采用 LSRE 形式构造定位目标函数；由于原始 LSRE 问题仍含有非凸距离项和倒数项，进一步通过辅助变量、Schur 补和半定松弛将其转化为 SDP 问题；最后分别实现非协作 LSRE-SDP 与协作 LSRE-SDP，并通过 MATLAB/CVX 仿真比较其在不同噪声、锚节点数量、未知节点数量和通信半径下的定位性能。

11. 答辩用主线图
可以在答辩 PPT 中画成：

```
WSN 节点定位      ↓RSS log-distance model      ↓dB 域加性高斯噪声      ↓RSS 距离反演      ↓距离域乘性误差      ↓相对误差准则      ↓LSRE 目标函数      ↓非凸优化问题      ↓SDP / SDR / Schur 补      ↓非协作 LSRE-SDP      ↓协作 LSRE-SDP      ↓MATLAB / CVX 仿真实验
```

其中横向可补充：

```
传统路线：ML / LS / LLS / WLS / SDP / SOCP拓展路线：unknown P0 / unknown beta / NLOS / real test风险控制：符号统一 / 图连通性 / CVX status / runtime
```

12. 知识库使用规则
12.1 写论文时的使用规则

先用 00 确认主线。

写模型时查 01 和 02。

写相关工作时查 03 和 08。

写相对误差时查 04。

写 SDP 时查 05。

写算法时查 06 和 07。

写实验时查 09。

写局限和风险时查 10。

12.2 写代码时的使用规则

不要从论文公式直接复制到代码，先经过知识库统一符号。

所有 RSS 公式统一成 known P0P_0 的 RSS 形式。

所有 path-loss 文献公式必须转换后再用。

所有 SDP 约束必须检查 CVX DCP。

所有实验必须记录配置、随机种子、CVX status 和失败率。

12.3 写实验时的使用规则
每个实验必须回答：

```
为什么做？扫什么变量？固定什么参数？比较哪些算法？输出什么图？预期趋势是什么？失败时怎么解释？
```

13. 本知识库的最终边界
13.1 进入第一版的内容

```
1. WSN 2D 静态定位2. 已知锚节点3. 已知 P04. 已知 beta5. log-normal shadowing6. RSS 距离反演7. 乘性误差8. LSRE 准则9. SDP/SDR/Schur 补10. 非协作 LSRE-SDP11. 协作 LSRE-SDP12. MATLAB/CVX 仿真13. RMSE / runtime / 通信半径实验
```

13.2 不进入第一版但保留的内容

```
1. unknown P02. unknown beta3. NLOS4. anchor uncertainty5. real field test6. mixed SDP-SOCP7. 3D8. distributed optimization9. large-scale acceleration10. full CRLB derivation
```

13.3 需要返工或加强的内容
【综合推断】当前知识库最需要加强的是第九章。
第九章应升级为：

```
09_实验验证体系知识库_v0.2
```

补充：

```
1. 每个实验的施工级配置表2. 每个实验对应的代码入口3. 每个实验预期图形4. 每个实验可能失败的原因5. 每个实验论文结果段落模板6. 每个实验和文献实验的对应关系
```

14. 最终总览结论
这个知识库最终形成了一套完整的毕业设计理解路径：

```
先讲场景，再讲模型，再讲传统方法，再讲为什么相对误差，再讲 LSRE，再讲 SDP，再讲非协作，再讲协作，再讲拓展，再讲实验，最后讲风险。
```

它的核心价值是把 8 篇文献从“论文集合”转化为“毕业设计知识体系”。
最重要的主线不是某一篇论文，而是：
RSS→乘性误差→相对误差→LSRE→SDP→非协作/协作定位\boxed{
\text{RSS}
\rightarrow
\text{乘性误差}
\rightarrow
\text{相对误差}
\rightarrow
\text{LSRE}
\rightarrow
\text{SDP}
\rightarrow
\text{非协作/协作定位}
}
第 11 步完成。

---


