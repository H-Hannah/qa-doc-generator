import React from 'react';
import { ChatAnswerChartBlock } from '../ChatAnswerChartBlock';
import { TEST_IDS } from '../../../constants/testIds';

export interface LineChartProps {
  title?: string;
  points: { label: string; value: number }[];
  loading?: boolean;
}

/** @bdd @line-trend — Figma 84798:11181 / 11269 */
export function LineChart({ title, points, loading }: LineChartProps) {
  return (
    <ChatAnswerChartBlock chartType="line" title={title} loading={loading}>
      <svg data-testid={TEST_IDS.lineSeries} role="img" aria-label="line chart">
        {points.map((p, i) => (
          <circle
            key={p.label}
            data-testid={TEST_IDS.linePoint}
            data-index={i}
            cx={20 + i * 40}
            cy={100 - p.value}
            r={4}
          />
        ))}
      </svg>
    </ChatAnswerChartBlock>
  );
}
