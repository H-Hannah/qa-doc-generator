# Beta · ProactiveEvent MQ 注入说明

向 **beta** 环境 `ons-proactive-event-topic` 投递测试事件，验证 Tracker 匹配 → Record → 客户端展示 / Push。

> Tracker 创建见：[beta-proactive-inject-pack.json](./beta-proactive-inject-pack.json)  
> 消息契约见：[requirements/v2.7.1/tracker/event-divergence.md](../../../requirements/v2.7.1/tracker/event-divergence.md) §4.1

---

## 1. Topic 与消息体

| 项 | 说明 |
|----|------|
| **配置键** | `opendata.ons-proactive-event-topic` / `mixture.ons-proactive-event-topic` |
| **物理 Topic** | 以 beta Nacos 为准，向研发确认控制台中的 Topic 名 |
| **消息格式** | JSON，`ProactiveEvent v1`（snake_case） |
| **Payload 文件** | [beta-proactive-event-inject.json](./beta-proactive-event-inject.json) |

消费链路：`ons-proactive-event-topic` → edgen-tracker `TrackerEventConsumer` → 策略匹配 → MatchEngine → 投递 → `createTrackerRecord`。

---

## 2. 投递前检查

1. **Tracker 已创建且 ACTIVE**（`owner_id=2025052603243608703005`，维度与下表 `dimensions` 一致）
2. **`{TS}` 已替换**：每条消息的 `event_id`、`timestamp` 使用**不同**的当前毫秒时间戳（避免幂等去重）
3. **`delivery_strategies.yml`** 中对应 `event_type` 为 ACTIVE
4. **Push 测试**：用户时区 09:00–22:00；24h P1 Push 配额未满 6 条

---

## 3. 13 条事件一览

| id | event_type | source_system | event_category | 匹配维度 |
|----|------------|---------------|----------------|----------|
| 01 | price_breakout | opendata | price_milestone | ticker: NVDA |
| 02 | price_volume_resonance | opendata | price_volume_combo | ticker: BTC |
| 03 | ta_macd_cross | opendata | ta_signal | ticker: 0700.HK |
| 04 | theme_change | opendata | theme | theme: AI |
| 05 | sector_rotation | opendata | theme | theme: Semiconductor |
| 06 | sentiment_shift | mixture | news | ticker: 9988.HK |
| 07 | topic_emergence | mixture | news | topic: ai_chip + ticker: NVDA |
| 08 | earnings_preview | mixture | earnings | ticker: TSLA |
| 09 | earnings_call_ready | mixture | earnings | ticker: NVDA |
| 10 | 13f_new_position | mixture | institutional | ticker: AAPL + guru: berkshire_hathaway |
| 11 | 13f_decrease | mixture | institutional | ticker: MSFT + guru: bridgewater_associates |
| 12 | 13f_exit | mixture | institutional | ticker: GOOGL + guru: tiger_global |
| 13 | institutional_concentration | mixture | institutional | ticker: ETH |

完整 JSON 见 [beta-proactive-event-inject.json](./beta-proactive-event-inject.json) 的 `messages` 数组。

---

## 4. 投递步骤

1. 打开 ONS / RocketMQ 控制台，选择 **beta** 环境的 proactive 出站 Topic
2. 从 `beta-proactive-event-inject.json` 复制单条 `payload`（或整段替换 `{TS}` 后发送）
3. 发送消息体为 **纯 JSON 字符串**（即 `payload` 对象本身，不要外包一层 `messages`）
4. 客户端验收：My Trackers → 对应任务 `total signals` +1 → 详情 Latest Findings 出现 Signal

---

## 5. 替换 `{TS}` 示例

```bash
# macOS：生成基准时间戳
TS=$(python3 -c "import time; print(int(time.time()*1000))")
# 第 1 条 timestamp / event_id 末尾用 ${TS}001，第 2 条 ${TS}002 …
```

---

## 6. 排错

| 现象 | 可能原因 |
|------|----------|
| 无任何 Record | 策略未命中 / MatchEngine 维度不一致 / event_id 重复 |
| 有 Record 无 Push | P1 静默或配额 / Push 未授权 |
| 主屏无任务卡 | 任务 Paused / Signal 已读 / 无未读 |

日志关键字：`event_id`、`trackerMatched`、`reject_reason`、`createTrackerRecord`。
