# 手工视觉回归清单（无 Playwright）

在 **固定环境** 下对比：**Figma 导出帧** vs **部署页同视口截图**。

## 环境固定项（每次执行前勾选）

- [ ] 设备：_______（如 iPhone 15 Pro / Pixel 8）
- [ ] 视口：_______（如 390×844）
- [ ] 主题：浅色 / 深色
- [ ] 语言：_______
- [ ] 账号/Mock：_______
- [ ] 构建版本/commit：_______

## 对比方法

1. 从 Figma 打开对应 Node ID，导出 @2x PNG（或 Dev Mode 截图）。
2. 在部署环境复现 BDD 前置问题，截全屏或仅 `[data-testid=chat-chart-canvas]` 区域。
3. 使用任意 diff 工具（如 macOS Preview 叠图、Figma 对比插件）检查：
   - 标题位置（图表上方）
   - 主色、线宽、圆角
   - 安全区：图表不被刘海/底部遮挡
4. **容差**：允许字体渲染 ±2px；动态数据区可遮罩后只比 chrome。

## 用例级检查表

| TC | Figma Node | 对比区域 testid | 通过 |
|----|------------|-----------------|------|
| TC001 折线图短周期 | 84798:11181 | `chat-chart-canvas` | ☐ |
| TC001 折线图长周期 | 84798:11269 | 同上 | ☐ |
| TC002 纵向柱 | 84798:11397 | `chat-chart-canvas` | ☐ |
| TC003 分组柱 | 84798:11473 | `chat-chart-canvas` | ☐ |
| TC004 横向结构 | 84798:11597 | `chat-chart-canvas` | ☐ |
| TC005 环形图 | 84798:11689 | `chat-chart-canvas` | ☐ |
| TC009 安全区/主题 | 各类型任选 | 全屏 + 深/浅色各 1 张 | ☐ |
| TC011 Crypto 单价格 | 84798:11774 | `chat-price-block` | ☐ |

## 失败处理

| 现象 | 可能原因 | 动作 |
|------|----------|------|
| 整体偏移 | 安全区/CSS | 提缺陷给前端，附双图 |
| 仅数据不同 | Mock 与 Figma 样例不一致 | 标记「数据差异，非 UI 缺陷」 |
| 深色不可读 | 主题 token 未适配 | 关联 TC009 |

## 后续 Playwright 迁移

```ts
// 预留：稳定后可用 toHaveScreenshot
await page.getByTestId('chat-chart-canvas').screenshot();
```

当前阶段以本清单 + 附件归档即可。
