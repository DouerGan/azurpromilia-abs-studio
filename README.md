# 《蓝色星原》ABS Studio v0.98 图文教程

> 第一次安装也能照着做。本教程按视频步骤整理，截图时间可用于回看。工具箱不同版本的文字可能略有不同，请以你实际界面为准。

**最快路线：下载完整 ZIP（不要解压）→ 导入工具箱 → 启用 ABS → 从工具箱启动游戏 → 按已绑定的面板键。**

[English quick start](#english-quick-start) · [ABS Studio v0.98 下载](https://github.com/DouerGan/azurpromilia-abs-studio/releases/tag/v0.98)

ABS Studio 基于 AzurLua，提供 120 个身形滑块，范围为 −450% 至 +450%。日服不是安装前置要求；不同服区、游戏版本和其他 MOD 的兼容性可能不同。

## 1. 下载（00:06）

1. 打开 [v0.98 发布页](https://github.com/DouerGan/azurpromilia-abs-studio/releases/tag/v0.98)，在 Assets 下载 **ABS-Studio-0.98.zip**。不要下载 Source code (zip)，那不是安装包。
2. 如果还没有工具箱，从 [蓝色星原画面工具箱 GitHub](https://github.com/modulus-dot/azurpromilia-toolbox) 下载。已安装的跳过。
3. 不要解压 ZIP。先关闭游戏和启动器，再打开工具箱。

![00:06 工具箱和安装包](docs/images/6.jpg)

## 2. 导入 ZIP（00:34–00:43）

1. 在工具箱左侧打开 **Mod 管理 → 功能 Mod**。
2. 把下载的 ZIP 拖进工具箱；也可以点击 **导入 Mod** 并选择该 ZIP。
3. 等待导入完成，在列表找到并点选 **ABS 身形工作台 0.98**。

![00:34 进入功能 MOD 页面](docs/images/34.jpg)

![00:43 拖入安装包或使用导入按钮](docs/images/43.jpg)

## 3. 启用并检查按键（00:50–01:01）

1. 在 ABS 详情右上角打开启用开关，确认状态为 **开**。只导入但没启用，游戏里不会运行。
2. 检查第一项「调用 / 显示或隐藏面板」的按键。视频截图中显示 Backspace；**实际使用请以你工具箱当前显示的绑定为准**。
3. 要改键就点绑定框、按新键，然后点击 **保存设置**。如果面板键和归零键冲突，先在这里换一个不冲突的按键。
4. 从工具箱启动游戏，进入角色已经加载、可以正常操作的场景。

![00:50 ABS 开关与快捷键设置](docs/images/50.jpg)

![01:01 面板打不开时检查绑定](docs/images/61.jpg)

## 4. 游戏内调整身形（01:45–01:56）

1. 退出聊天或文字输入框，按已绑定的面板键打开 ABS。
2. 按 [ 或 ] 切换部位分类；按 ↑ / ↓ 选择滑块。
3. 按 ← / → 调小或调大。先小幅试调并观察角色；滑块范围很大，不必一次拉满。
4. 长按方向键可连续调整。按住右 Shift 再按 ← / →，每步调整 10%。Backspace 把当前滑块归零（若改过绑定，以工具箱设置为准）。
5. 再按面板键只会隐藏编辑器，不会撤销调整。

![01:45 游戏内编辑器和部位分类](docs/images/105.jpg)

![01:56 用左右方向键调整滑块](docs/images/116.jpg)

## 5. 保存和应用预设（02:14–02:43）

1. 按 [ 或 ] 切到 **身形预设 / 插槽** 页面。
2. **↑ / ↓ 选择文件，← / → 选择操作，按反斜杠键 \ 确认**。这是反斜杠，不是斜杠 /，也不是 Enter。
3. 第一次保存当前身形，选 **新建** 并确认。它会另存一份 .abson，不覆盖已有文件。
4. 要加载预设，先上下选中目标文件，再左右选 **应用** 并确认。应用时从全 0 开始，避免其他旧数值残留。

![02:14 预设文件列表和操作](docs/images/134.jpg)

![02:31 选择预设操作与确认键](docs/images/151.jpg)

![02:43 保存预设后的游戏画面](docs/images/163.jpg)

| 操作 | 作用 |
|---|---|
| 新建 | 将当前身形另存为新预设 |
| 全0 | 新建全零预设；不会自动应用 |
| 覆盖 | 用当前身形替换选中文件；需要二次确认 |
| 删除 | 删除选中文件；需要二次确认 |
| 刷新 | 重新读取预设目录中的文件 |
| 打开目录 | 在资源管理器中打开预设文件夹 |

## 6. 导入和分享预设（02:43–02:55）

**导入朋友的预设：**选 **打开目录** 并确认 → 把收到的 .abson 复制进 presets 文件夹 → 回游戏选 **刷新** 并确认 → 选中它，再选 **应用** 并确认。

**分享自己的预设：**先用 **新建** 保存 → 打开目录 → 找到对应 .abson → 只分享这个文件。它是标准 JSON，不需要转换。预设不强制绑定角色；不同角色或皮肤上的效果可能不同。

![02:55 资源管理器中的 .abson 预设文件](docs/images/175.jpg)

## 7. 常见问题

| 问题 | 处理方法 |
|---|---|
| 导入失败 | 确认下载的是 Release 里的 ABS-Studio-0.98.zip，而不是 Source code (zip)；关闭游戏和启动器后重试。 |
| 面板打不开 | 确认 ABS 状态为开，检查第一项面板键，确保游戏窗口有焦点且角色已加载；然后从工具箱重新启动游戏。 |
| 面板能开但没有效果 | 先小幅调整其他滑块；暂时停用 Beauty 或其他会改相同骨骼的 MOD，再单独测试。 |
| 新预设没出现 | 确认文件放进打开目录里的 presets 文件夹，扩展名为 .abson，然后执行刷新。 |
| 调整没有写进预设 | 当前身形和预设文件分开保存。想更新已有文件请用覆盖并确认；想保留旧版请用新建。 |

## 8. 更新与备份

升级前退出游戏，在工具箱停用旧版，再导入并启用新版。不要删除 ABS Studio 数据目录。建议用预设页的 **打开目录** 备份 presets 文件夹和其中的 .abson 文件。

## English quick start

1. On the [v0.98 release page](https://github.com/DouerGan/azurpromilia-abs-studio/releases/tag/v0.98), download **ABS-Studio-0.98.zip** from Assets, not Source code (zip). Do not extract it.
2. Close the game and launcher. In [AzurFrameToolbox](https://github.com/modulus-dot/azurpromilia-toolbox), open **Mod Management → Function Mods** and drag in the ZIP, or use **Import Mod**.
3. Select **ABS 身形工作台 0.98**, turn its switch on, check/save the panel hotkey, then launch the game from the toolbox.
4. After the character loads, open the panel. Use [ / ] for categories, ↑ / ↓ for sliders, and ← / → to adjust. Hold an arrow to repeat; Right Shift + ← / → changes by 10%; Backspace resets the selected slider. Closing the panel does not undo edits.
5. On the Presets page, use ↑ / ↓ to select a file, ← / → to select an action, and the backslash key to confirm. New saves the current shape; Apply loads a preset from zero. Zero creates but does not apply an all-zero preset. Overwrite and Delete require a second confirmation.
6. To import a shared .abson, use Open folder, copy it into presets, return to the game, choose Refresh, then Apply. Share only the .abson file. Back up presets before upgrading.

The Japanese server is not an installation requirement. Compatibility may vary by game region/build and other enabled mods.

## 版本与许可证 / Version and license

- Current release: **v0.98** · Package: **ABS-Studio-0.98.zip**
- SHA-256: 78c7e747dfa12568b5bbfbb9110638cfb11fa8e642969c26f5abe6bb8fd3df2f
- By DouerGan · MIT License (see LICENSE)
