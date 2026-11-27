# 素材来源与署名

环境、体素敌人、太刀与界面由本项目制作。第二版音频中已核实的配乐作者、来源和许可见 [配乐鸣谢](assets/audio/music_20261128/CREDITS.txt)。
第二版交付新增的录制音效位于 `assets/audio/sfx_20261128/`。音乐和录制音效各自沿用原有权利与许可。
Godot 引擎不属于本仓库原创内容，其许可和署名见 [Godot License](https://godotengine.org/license/)。

添加素材时填写下表，并将要求保留的许可证放入素材对应目录。

| 文件 / 目录 | 作者 | 来源链接 | 许可 | 是否修改 / 署名要求 |
| --- | --- | --- | --- | --- |
| `assets/icon.svg` | 本项目 | 本仓库 | MIT | 原创公路与斩痕标识（杀路 UI 初版） |
| `assets/adaptive_slash_kanji.png` | 本项目 | 本仓库 | MIT | 参考笔刷写法绘制的「斬」字提示 |
| `scripts/main.gd` | 本项目 | 本仓库 | MIT | 原创程序化工业跑道、炼钢厂平台 / 管线 / 炉光 / 远景框架、距离驱动钢板材质与弹体 |
| `scripts/voxel_enemy.gd`、`scripts/voxel_debris.gd` | 本项目 | 本仓库 | MIT | 原创可切体素敌人、普通怪轮廓与共享材料、真实装甲逐层切割、可再切残骸与炽热体素火花 |
| `scripts/katana_view.gd` | 本项目 | 本仓库 | MIT | 原创程序化太刀 / 刀鞘、拉丝钢 / 石墨 / 象牙 / 铜材质与十二式轻击，无手部模型 |
| `scripts/prototype_hud.gd` | 本项目 | 本仓库 | MIT | 原创界面绘制 |
| `scripts/prototype_audio.gd` | 本项目 | 本仓库 | MIT | 原创程序合成战斗音效、分层奔跑风声及金属脚步，无外部采样 |
| `scripts/projectile_view.gd`、`scripts/projectile_geometry.gd`、`scripts/voxel_blast.gd` | 本项目 | 本仓库 | MIT | 原创程序化实体弹壳 / 尾翼、方块爆炸和反射识别，无参考作品资产 |
| `scripts/enemy_motion.gd`、`scripts/route_sections.gd` | 本项目 | 本仓库 | MIT | 原创脚掌支撑 / 双段腿 IK 与四章工业跑道构件，未引入外部动作或场景资产 |
| `scripts/series_*.gd`、`scripts/campaign_*.gd` | 本项目 | 本仓库 | MIT | 原创系列体素构造、动作、场景、有限特效与四关编排；无参考游戏模型、动画、音效或贴图资产 |
| `docs/concepts/v0100/*.png` | 本项目使用内置图像生成工具制作 | 本仓库概念目录 | 随项目提供 | 原创制作参考板，不是游戏截图；未作为贴图或不可切模型外壳加入运行包 |

原型使用 Codex 协助编写程序化模型、界面和音效逻辑。参考作品用于设计研究；未引入其模型、贴图、音频或代码资产。

v0.7.2 Armor Cut 的装甲修正、方块 / 短长方体火花、硬面热色和断续方块尾点由本项目程序生成，没有新增第三方素材。在该版阶段，正式渲染 / 怪物概念草图仍属研究，没有用其替代当时的真实体素模型。

v0.7.3 Voxel Blast 仅调校本项目炽热体素屑的发射数量、冲量、扩散、寿命、阻尼及有限池，沿用原创方块形状与热色材质，没有新增第三方素材。新旧实际 PCK 对照片段和私有量化报告属于本项目验证记录，范围见设计草案第 22 节。

v0.8.0 Stage 1 依据本项目概念稿制作普通怪真实体素样品、共享材料家族、太刀材质与炼钢厂环境，仍由本项目程序建模和生成材质；内置噪声仅用于浅拉丝法线等表面细节，没有新增第三方模型、贴图或音效资产。其余三类敌人新轮廓与完整场景仍属后续步骤，不将概念图直接作为已完成的模型或实机画面发布。

v0.8.1 在用户否定上一稿观感后，重建普通怪的细分真实体素、比例与姿态，并改进共面网格合并 / 邻接缓存；修订分段路面、非周期湿痕、炉口阴影照明及场景构件变化。以上仍由本项目程序建模和生成材质，没有新增第三方模型、贴图、音效或参考作品资产；概念图是本项目的方向依据，不用作三维完成度证明。

v0.8.2 在上述本项目程序化资源基础上修订环境合批、模型缓存和切割重建开销，继续使用 Godot 4.7.2 标准版 / GDScript / Compatibility。没有新增第三方游戏素材，也没有改变已有素材的许可；性能对照与诊断工具仅属于验证记录，不作为外来美术资产打包。

v0.7.0 研究使用 PlatinumGames、EA / DICE、Epic Games 开发者采访及发行商提供的 Steam 官方预告；来源及实际观看范围见 [设计草案第 17 节](docs/DESIGN.md#17-v070-大幅挥斩奔跑流动与金属火花2026-11-04)。参考视频与取帧仅留作本机内部研究，不打包进游戏、不作为本项目原创或 MIT 素材发布。动作、热色粒子和 PCM 音效均为本项目重新实现，未从参考作品提取资产。

使用 AI 辅助制作的素材时，记录工具、用途和人工修改情况，便于之后整理游戏介绍。

2026-11-05：内置 `image_gen` 用本项目截图制作场景目标和四类敌人概念草图，属于方向研究，未导入游戏运行资源，也不作为实际渲染或完成模型的证明。文件、完整提示词及来源关系记录于 `builds/render-study-20261105/study.json` 和设计草案第 20 节；未使用商业参考作品的模型、贴图或音频。

v0.9.6《Slay the highway / 杀路》的极简界面、斩切按钮分裂、标题标识和公路图标均由本项目代码绘制。菜单划切交互参考《水果忍者》的操作思路，未引入其图像、音频、字体或代码资产；界面反馈音沿用本项目原创合成音效。

v0.9.7 的双深置反应堆 Boss、盾护机、截击机、布雷机、实体雷弹与动作 / 编队逻辑均由本项目程序生成。`scripts/enemy_archetypes.gd` 为原创真实体素建模辅助，沿用本仓库 MIT；没有引入第三方模型、贴图、字体、音效、代码或游戏资产。

本轮仅以 [CAVE《虫姫さまふたり》官方第五关敌人与 Boss 资料](https://www.cave.co.jp/gameonline/mushihime2/stage/stage_5/index.html) 研究独立炮塔 / 本体、部件分工和 Boss 分阶段编排。该网页及参考图文的权利属于原权利人，没有下载、打包或将其素材改为 MIT；本项目的工业飞行器外观、真实材料与动作是自行实现。

v0.9.8 的确定性波次计划 `scripts/encounter_director.gd`、Boss 安全清场 / 双护卫编排、盾叶开放窗口与两发后坐均为本项目原创程序逻辑；复用原有体素、爆炸和合成音效，没有引入第三方游戏资产或变更原有许可。

v0.14.14 的 `assets/fonts/SlayUI-Japanese.otf` 与 `assets/fonts/SlayUI-Korean.otf` 由 [Noto Sans CJK 2.004](https://github.com/notofonts/noto-cjk/releases/tag/Sans2.004) 的日文与韩文 Regular 版重命名并裁剪字形。© 2014–2021 Adobe，按 [SIL Open Font License 1.1](assets/fonts/OFL-Noto.txt) 分发。

Web 版的 `assets/fonts/SlayUI-Chinese.otf` 同样使用 Noto Sans CJK 2.004 的简体中文 Regular 版，并按同一字体许可证分发。


v0.14.17 的 `assets/audio/sfx_20261126/` 为用户提供的定制音效，来源为 `SlayTheHighway_SFXs_Assets_112526.zip`。21 个 WAV 由音效合作者制作，作者署名待补充，音频权利归原作者。素材未改动原始音频内容，文件名按用途整理。

v0.14.18 的标题 Logo 与应用图标使用用户提供的原稿「组 29.png」。标题底图及 itch 宣传图取自本项目既有 Godot 实机截图。宣发图中的黑白红排版与 Logo 位于截图之外。

v0.14.19 的标题分层沿用用户提供的白色「斬」及红色英文原稿。毛笔风格界面字使用 [Knewave](https://github.com/google/fonts/tree/main/ofl/knewave) 和 [Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) 的简体中文字形子集。两款字体均按 SIL Open Font License 1.1 分发，许可文件随包提供。

本地像素界面使用 [Fusion Pixel 12px 比例版 2026.11.10](https://github.com/TakWolf/fusion-pixel-font/releases/tag/2026.11.10) 的拉丁、简中、日语和韩语字形子集，重命名为 Slay Pixel。上游 OFL 1.1 许可及所用字体的许可副本随资源提供。
