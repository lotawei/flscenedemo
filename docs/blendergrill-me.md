# Blender Grill Me · JiangniAlley 商业资产改进需求

> 给美术 / Blender Agent 的任务输入文档。  
> 目标：把现有静态 Showcase 巷子，改成可巡游、可互动、可换商业贴、可上架变现的场景包。  
> 运行时引擎：**Flutter Scene**（glTF 2.0 / `.glb`，PBR + `KHR_materials_emissive_strength`）。
>
> 交付与已知限制见 [ASSET_NOTES.md](ASSET_NOTES.md)。本文保持为原始需求，不在这里改写验收结论。

---

## 0. 当前资产现状（必须先读）

| 项 | 现状 |
|---|---|
| 文件 | `assets/JiangniAlley_Showcase.glb`（约 24MB） |
| 来源 | Blender glTF I/O 导出 |
| 规模 | ~204 nodes / 50 meshes / 24 materials / 71 textures |
| 动画 | **0**（无 Animation Clip） |
| 骨骼 | **0**（无 Skin） |
| 扩展 | 已用 `KHR_materials_emissive_strength` |
| 已知问题 | 引擎检测大量 **共面重叠（z-fighting）**，屋顶/墙角/招牌易闪烁 |

节点里已有可互动倾向命名（但无动画）：`S_Door_00`、`N_Door_00`、`ArchGate_Entry`、`Lantern_*`、`Lights_*` 等。

---

## 1. 一句话总目标

把「静态 Showcase 巷子」做成「可巡游、可互动、可换商业贴、分档导出」的商业场景包：  
**先修重叠与规范 → 再补氛围循环动画与门窗交互 → 最后预留广告位与 POI → 交付 Hero / Runtime 两档 glb。**

---

## 2. 交付物清单

### 2.1 必须交付

1. **源工程**：`.blend`（或约定 DCC）+ 未烘焙贴图原件  
2. **`alley_hero.glb`**：完整展示版（宣传 / 高配）  
3. **`alley_runtime.glb`**：运行时优化版（App 默认加载）  
4. **`ASSET_NOTES.md`**：命名表、动画表、广告位尺寸、已知限制  
5. **环境图**：至少 1 张夜景 HDR/EXR（可选再加日景）

### 2.2 可选交付

- `alley_preview.glb`：极简预览（列表 / 启动页）  
- `collision_only.glb`：仅碰撞 / 可行走简化体  
- LOD1 / LOD2 变体或同文件内 LOD 组

### 2.3 导出硬性规范

- glTF 2.0，**Y-up**，单位 **米**，场景包围盒中心靠近世界原点  
- 朝向约定：巷子主前进方向对齐 **-Z**（或在文档写明并保持一致）  
- 节点 / 材质 / 动画 clip：**英文 + 下划线**，稳定不改名  
- 禁止：中文名、`Cube.001`、随机后缀、导出时丢失 pivot

---

## 3. P0 · 必须先改（质量债）

### 3.1 消灭 z-fighting / 共面重叠

- [ ] 屋顶瓦片、墙板、地砖、招牌底板：**禁止双层共面**  
- [ ] 模块拼接用 **贴合（abut）**，不要 1cm 内叠两层薄片  
- [ ] 近距离相机扫巷：无大面积闪烁  
- [ ] 自检通过后再交 Runtime 版

> 程序侧日志曾报：`Corner_SW` / `N_Shop_Wine`、多组 `*_Roof_*` 等重叠。优先修这些区域。

### 3.2 拓扑 / 法线 / 比例

- [ ] 无法线翻转、破面、漏黑缝  
- [ ] 人体约 1.7m 可站立对照；门高、巷宽合理  
- [ ] 门、灯笼、可转招牌：**pivot 在正确铰链 / 悬挂点**

### 3.3 命名清理

- [ ] 统一前缀风格，例如：  
  - `Door_N_01` / `Door_S_01`  
  - `Lantern_01` …  
  - `Shop_Wine` / `Sign_Neon_Red`  
  - `POI_*` / `Ad_Slot_*` / `Spawn_*`  
- [ ] 在 `ASSET_NOTES.md` 列出：**仅装饰** vs **可交互** 节点表

---

## 4. P0 · 材质与视觉（商业观感）

### 4.1 PBR

- [ ] BaseColor / Metallic-Roughness / Normal；（建议）AO、Emissive  
- [ ] 材质区分清晰：湿沥青、金属招牌、木材、玻璃、灯笼纸、霓虹  
- [ ] 少用「一张脏图糊全场景」

### 4.2 发光（本场景卖点）

- [ ] 霓虹 / 灯笼走 Emissive + `KHR_materials_emissive_strength`  
- [ ] 强度分层：主招牌 > 氛围灯 > 点缀  
- [ ] 避免整墙过曝；在 Flutter Scene + IBL 下验收夜景

### 4.3 贴图预算（Runtime）

- [ ] 主贴图 1K–2K；次要 512–1K  
- [ ] 尽量提供可压源；目标 Runtime 可用 KTX2/Basis 或程序侧再压  
- [ ] 图集按功能分区：建筑 / 道具 / 招牌文字  
- [ ] **Runtime glb 体积目标：< 15–25MB**（含贴图策略后）

### 4.4 透明

- [ ] 能 cutout 不用半透明  
- [ ] 少叠无序透明（玻璃 + 布幔 + 灯笼纸）

---

## 5. P0 · 动画与交互资产（让场景「活」）

> 说明：相机环绕 / 手势缩放由 **Flutter 代码**负责，**不要**做进模型。  
> 模型负责：**物体自身动画** + **正确节点/枢轴** 供程序驱动。

### 5.1 氛围循环（至少 3 个）

| Clip 名（示例） | 内容 | 循环 |
|---|---|---|
| `Lantern_Sway_Loop` | 灯笼轻晃 | loop |
| `Cloth_Awning_Loop` | 帘布 / 条纹棚微动 | loop |
| `Neon_Pulse_Loop` | 霓虹呼吸闪烁（可用 emissive 相关动画或程序可替代，优先资产） | loop |

### 5.2 可交互机关（至少 2 组）

| Clip / 节点 | 内容 |
|---|---|
| `Door_N_01_Open` / `Close` | 北侧门开合，pivot 在铰链 |
| `Door_S_01_Open` / `Close` | 南侧门开合 |
| （加分）`Window_*_Open` | 木窗 / 铺面窗 |

### 5.3 动画导出规则

- [ ] 烘焙为 glTF Animation；**clip 名称稳定英文**  
- [ ] 文档标明：loop / one-shot、时长、作用节点  
- [ ] 无骨骼的用节点 TRS；有角色再上 Skin  
- [ ] 交互物体保持独立节点，勿与整墙合并到无法单开

---

## 6. P1 · 商业变现内容层

### 6.1 广告 / 换皮插槽

- [ ] 标准化空物体或面板：  
  - `Ad_Slot_Wall_2x1m`  
  - `Ad_Slot_Banner_01`  
  - `Ad_Slot_Shop_Window_01`  
- [ ] 默认假品牌占位贴图；**无未授权真商标**  
- [ ] 文档写清尺寸（米）与朝向

### 6.2 POI 打卡点（3–5 个）

- [ ] `POI_WineShop`  
- [ ] `POI_ArchGate`  
- [ ] `POI_LanternStreet`  
- [ ] （可选）`POI_WindowGlow`  
- [ ] 每个 POI：目标空物体 + 建议机位说明（或相机空物体）

### 6.3 程序对接隐藏物体

- [ ] `Spawn_Camera_Start`  
- [ ] `Bounds_Scene`（整体包围，便于 framing）  
- [ ] `Spawn_Player`（预留）  
- [ ] `Nav_Walkable` 或简化地面碰撞（预留）  
- [ ] `Trigger_Door_N_01` 等触发空物体（预留）

### 6.4 主题变体（可选加分）

- `Theme_RainNight` / `Theme_Spring`：换灯色与部分铺装，尽量材质/节点切换，非整包重做

---

## 7. 性能预算（Runtime 版）

| 项 | 建议目标（手机优先） |
|---|---|
| 三角面 | 整场景约 15万–30万（可按机型浮动） |
| 材质变体 | 尽量 ≤ 30–50 |
| 重复件 | 灯笼、盆栽、瓦片等同源复用 / 实例友好 |
| 远景 | 合并网格；近景保留细节 |
| LOD | 主体至少 LOD0 + LOD1 |

---

## 8. 与程序分工（避免美术做错活）

| 需求 | 谁做 |
|---|---|
| 旋转 / 缩放 / 平移看模型 | Flutter（已有 Orbit 手势） |
| 门开、灯笼晃、霓虹呼吸 | **资产 Animation**（优先）或程序驱动节点 |
| 点选高亮、广告换图、商业逻辑 | Flutter |
| IBL / 后处理 / 加载与分档 | Flutter |
| z-fighting、pivot、命名、贴图 | **美术必须改** |

---

## 9. 验收 Checklist（完成定义）

- [ ] 近距离移动无明显 z-fighting  
- [ ] 法线 / 破面 / 黑缝通过  
- [ ] 命名表 + 可交互节点表齐  
- [ ] Runtime 体积与面数达标  
- [ ] ≥3 个 loop 氛围动画可在 glTF 查看器播放  
- [ ] ≥2 个门窗类交互动画可播放，pivot 正确  
- [ ] `Ad_Slot_*` / `POI_*` / `Spawn_*` / `Bounds_Scene` 齐全  
- [ ] Hero + Runtime 两档 glb + 源文件 + `ASSET_NOTES.md` + HDR 齐套  
- [ ] 无未授权商标；占位品牌可替换  

---

## 10. 给 Blender Agent 的执行顺序

1. 打开现有巷子源文件 / 从当前 glb 回 inher 整理  
2. **先修重叠与命名、pivot**（不通过不进入动画）  
3. 材质分层与发光收光，压 Runtime 贴图  
4. 做灯笼 / 布幔 / 霓虹 loop  
5. 做门开合 one-shot  
6. 加广告位、POI、Spawn、Bounds  
7. 导出 `alley_hero.glb` 与 `alley_runtime.glb`  
8. 写 `ASSET_NOTES.md`，按第 9 节自检勾选  

---

## 11. 参考路径

- 当前 Demo 资产：`assets/JiangniAlley_Showcase.glb`  
- Flutter 工程：`flscenedemo`（Flutter Scene 0.24.x，手势巡检已通）  
- 引擎能力：播放 glTF Animation Clip；手势相机不依赖资产动画  

---

## 12. Agent Prompt（可直接复制）

```text
你是 Blender / 三维资产生成 Agent。请严格按仓库文档
docs/blendergrill-me.md 改进 JiangniAlley 巷子场景。

优先级：
1) 消除共面重叠与规范命名/pivot
2) PBR+发光收光，产出 alley_runtime.glb（体积与面数达标）
3) 至少 3 个 loop 氛围动画 + 2 个门交互动画
4) 预留 Ad_Slot_* / POI_* / Spawn_* / Bounds_Scene
5) 交付 hero+runtime 两档 glb、源文件与 ASSET_NOTES.md

不要把相机环绕动画做进模型。相机交互由 Flutter 负责。
完成后按文档第 9 节 Checklist 逐项自检并列出结果。
```
