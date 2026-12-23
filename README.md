# ABS Studio v0.98

> **Azur Promilia Body Study / 蓝色星原身形工作台**  
> By DouerGan

这是一个独立的玩家制作身形编辑 MOD，建议通过 [AzurFrameToolbox](https://github.com/modulus-dot/azurpromilia-toolbox) 的“功能 MOD”安装和管理。

This is an independent player-made body-shape editing MOD. Install and manage it as a Function Mod through [AzurFrameToolbox](https://github.com/modulus-dot/azurpromilia-toolbox).

## 1. 功能 / Features

ABS Studio v0.98 provides 120 stable slider keys, 12 categories and a range of -450% to +450%. It covers chest, waist/back, pelvis, hips, legs, arms, hands, fingers, feet, head, ears and neck.

本版本包括：

- 上下左右长按连续调整；右 Shift + 左右键按 10% 调整；
- Backspace 将当前滑块归零；[ / ] 切换分类并进入预设页；
- 预设页完全支持键盘：上下选择，左右选操作，反斜杠确认；
- 标准 JSON 格式的 .abson 预设；
- 应用、新建、新建全 0、覆盖、删除、刷新和打开目录；
- 应用预设前从全 0 开始，避免旧身形残留；
- 角色实时存档与预设文件分离，.abson 不强制绑定角色。

Features include continuous keyboard adjustment, Right Shift 10% steps, Backspace reset, keyboard-only preset management, standard JSON .abson presets, zero presets, safe overwrite/delete confirmation, and refresh/open-folder actions. Applying a preset starts from zero.

## 2. 使用前提 / Requirements

- Windows 10/11 64-bit；日服《蓝色星原》；AzurFrameToolbox；
- 安装或替换前关闭游戏和启动器；
- 建议备份重要文件；ABS Studio 不需要 Cloth Studio；
- 不要同时启用 Beauty 或另一个修改相同身形骨骼的功能 MOD。

Third-party MODs may conflict with updates, cause crashes, or violate game rules. Use them at your own risk. 第三方 MOD 风险由使用者自行承担。

## 3. 傻瓜式安装 / Foolproof installation

### 中文

1. 下载 Release 中的 ABS-Studio-0.98.zip。
2. 关闭游戏和启动器。
3. 打开 AzurFrameToolbox.exe，进入 Mods / 模组。
4. 选择 Import Mod / 导入 MOD，选择完整 ZIP。
5. 进入 Function Mods / 功能 MOD，启用 ABS 身形工作台 0.98。
6. 启动游戏，进入角色模型已经加载的场景。
7. 按工具箱配置的面板快捷键打开编辑器。
8. 第一次先用 +10% 等小幅度值测试。

### English

1. Download ABS-Studio-0.98.zip from Releases.
2. Close the game and launcher.
3. Open AzurFrameToolbox.exe, then Mods and Import Mod.
4. Select the complete ZIP and wait for import to finish.
5. Open Function Mods and enable ABS 身形工作台 0.98.
6. Start the game, wait for a character model, and press the configured panel hotkey.
7. Test a small value before making large changes.

更新旧版本时先停用旧 ABS，再导入新版。不要删除 ABS Studio 数据目录。

## 4. 快捷键 / Controls

| Key | 中文 | English |
|---|---|---|
| Panel hotkey | 打开/关闭编辑器 | Open/close editor |
| ↑ / ↓ | 选择滑块；预设页选择文件 | Select slider or preset file |
| ← / → | 调整滑块；预设页选择操作 | Adjust slider or select action |
| Hold | 长按连续调整 | Continuous adjustment |
| Right Shift + ← / → | 按 10% 调整 | Adjust by 10% |
| [ / ] | 切换分类或预设页 | Switch category or preset page |
| \ | 预设页确认 | Confirm preset action |
| Backspace | 当前滑块归零 | Reset selected slider to 0 |

关闭编辑器后快捷键不会继续修改角色。 After closing the editor, body hotkeys no longer modify the character.

## 5. 预设 / Presets

“新建”保存当前身形；“全0”创建所有已知参数均为 0 的 .abson，不复制当前身形，也不会自动应用。

Zero preset filename:

~~~text
ABS_预设_<角色ID>_<YYYYMMDD>_<HHmmss>.abson
~~~

Applying a preset starts from zero, so missing parameters do not keep stale values. Overwrite and delete both require a second confirmation.

## 6. 存储位置 / Storage

~~~text
%USERPROFILE%\AppData\LocalLow\YostarJP\AzurPromiliaJP\ABS Studio\
├─ abs_studio_v07.ini   # 角色实时身形存档 / live character save
├─ backups\             # 备份 / backups
└─ presets\             # .abson 预设 / presets
~~~

预设不保存角色 ID、账号、UID、服区或游戏路径。升级 MOD 时不要删除此目录。
Presets do not contain character IDs, accounts, UIDs, region or game paths. Do not delete this directory when upgrading.

## 7. 分享 .abson / Sharing presets

.abson 是标准 JSON，可以直接复制、查看和分享。Keys are stable and unique; display-name changes do not rewrite data; unknown keys are ignored.

~~~json
{
  "format": "abson",
  "version": 1,
  "parameters": {
    "abs.body.001": 25,
    "abs.body.011": -15
  }
}
~~~

## 8. 故障排查 / Troubleshooting

**面板打不开 / Panel does not open**

1. 确认 ABS 已启用且只启用一个版本；
2. 检查工具箱快捷键；
3. 确认角色模型已经加载；
4. 关闭游戏后重启工具箱和游戏。

**导入失败 / Import fails**

选择完整 ZIP，不要选择内部单个 Lua 文件；关闭游戏和启动器；检查火绒或杀毒软件是否拦截工具箱或 MOD。

**角色没有变化 / No visible change**

确认滑块不是“未匹配”，先测试 +10%；不要和 Beauty、Cloth Studio 或其他身形修改器同时启用。部分角色/皮肤可能没有对应辅助骨骼。

**预设结果不对 / Preset looks wrong**

先应用全 0 预设，再应用目标预设；检查是否选错文件；游戏更新后模型骨骼可能发生变化。

## 9. 版本和许可证 / Version and license

当前版本 / Current release: **v0.98**  
安装包 / Package: **ABS-Studio-0.98.zip**

SHA-256: 78c7e747dfa12568b5bbfbb9110638cfb11fa8e642969c26f5abe6bb8fd3df2f

本项目采用 MIT 许可证发布。 This project is released under the MIT License.
