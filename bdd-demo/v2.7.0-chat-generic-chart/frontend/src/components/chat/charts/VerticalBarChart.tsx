import React from 'react';
import { ChatAnswerChartBlock } from '../ChatAnswerChartBlock';
import { TEST_IDS } from '../../../constants/testIds';

export interface VerticalBarChartProps {
  title?: string;
  bars: { label: string; value: number }[];
  loading?: boolean;
}

/** @bdd @vertical-bar-quarters — Figma 84798:11397 */
export function VerticalBarChart({ title, bars, loading }: VerticalBarChartProps) {
  return (
    <ChatAnswerChartBlock chartType="vertical-bar" title={title} loading={loading}>
      {bars.map((b, i) => (
        <div key={b.label} style={{ display: 'inline-block', margin: 4 }}>
          <div
            data-testid={TEST_IDS.vbarBar}
            data-index={i}
            style={{ height: b.value, width: 24, background: '#3b82f6' }}
          />
          <span data-testid={TEST_IDS.vbarValueLabel}>{b.value}</span>
        </div>
      ))}
    </ChatAnswerChartBlock>
  );
}
