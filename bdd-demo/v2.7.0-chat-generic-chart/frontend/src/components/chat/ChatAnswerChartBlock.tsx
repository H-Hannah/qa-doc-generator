import React from 'react';
import { TEST_IDS, type ChartType } from '../../constants/testIds';

export interface ChartBlockProps {
  chartType: ChartType;
  title?: string;
  loading?: boolean;
  failed?: boolean;
  children?: React.ReactNode;
}

/**
 * 通用图表外壳 — 对应 BDD @stream-text-first / 各 chart-type 场景
 */
export function ChatAnswerChartBlock({
  chartType,
  title,
  loading = false,
  failed = false,
  children,
}: ChartBlockProps) {
  if (failed) {
    // PRD：静默降级，不展示大块错误 UI
    return null;
  }

  return (
    <section
      data-testid={TEST_IDS.chartBlock}
      data-chart-type={chartType}
      aria-label={`chart-${chartType}`}
    >
      {loading && (
        <div data-testid={TEST_IDS.chartLoading} role="status">
          Loading chart…
        </div>
      )}
      {title && <h4 data-testid={TEST_IDS.chartTitle}>{title}</h4>}
      <div data-testid={TEST_IDS.chartCanvas}>{children}</div>
    </section>
  );
}
