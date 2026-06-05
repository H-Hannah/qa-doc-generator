# Desk TAB — Figma 区段刷新记录 (87763:40559)

| 项 | 值 |
|---|---|
| Figma URL | https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87763-40559 |
| 刷新日期 | 2026-05-29 |
| 提取方式 | Figma MCP `get_metadata` + REST `fetch_figma.py`（区段文本） |

## 相对上次 MCP 的主要变化

| 模块 | 变化 |
|------|------|
| 列表 `/desk/list` | 新增 **Search & sort** 条：`87676:36629`（Search Bar `36630` + Sort `36631`）；独立 **Sort by · drawer** `87676:38043` |
| No Signal 空态 | 「See what's moving」副文案改为 **Catch up on the latest moves in Invest.** (`87959:37823`) |
| 列表任务卡 | 双行结构：任务名 + **最新 Signal 标题摘录**（样例 `88198:37128` / `87957:37961`） |
| Catch-up | 仍用 `88215:37163`；Layer2 样例文案 **Ed handled 5 items in your absence.** |
| Desktop 主屏 | Frame `87715:35539`；Eyebrow 文案 **What Ed Watched for You** (`87715:35623`)，与 mobile **What I've Watched for You** 并存 |
| Manage (desktop) | 合集 `88328:5664` Manage note + History sheet `88328:6237` |
| 骨架屏 | `88929:37949` / `88929:44524`（主屏/列表加载占位） |
| Delete 弹窗 | `87676:38564` Popup Alert，标题 **Delete this note?** |

## 仍为 TBD（区段内仍无 Frame）

Sign-in wall、Push 教育/通知样式、Summary/Catch-up 错误 Retry、Tab/App 角标、Deleted archived 详情、History drawer 内 Ask Ed。

## Sort drawer 选项（`87676:38043`）

| 选项 | 副文案 | node_id (行) |
|------|--------|----------------|
| Credit | Higher impact first | `87676:38056` |
| Newest (默认勾选) | Most recently set up | `87676:38061` |
| Number of trackers | Goals with more sub-trackers first | `87676:38067` |
| Goal expiry time | Closest deadline first | `87676:38072` |
| Goal created time | Oldest goal first | `87676:38077` |
| Confirm | — | `87676:38082` |
