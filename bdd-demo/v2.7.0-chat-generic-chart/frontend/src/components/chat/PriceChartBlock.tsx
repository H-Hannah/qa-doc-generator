import React, { useState } from 'react';
import { TEST_IDS } from '../../constants/testIds';

type Range = '1d' | '7d' | '30d';

export interface PriceChartBlockProps {
  symbol: string;
  mainPrice: string;
  changePercent: string;
}

/** @bdd @single-asset-price — Figma 84798:11774，非通用五类图表 */
export function PriceChartBlock({
  symbol,
  mainPrice,
  changePercent,
}: PriceChartBlockProps) {
  const [range, setRange] = useState<Range>('1d');
  const [candle, setCandle] = useState(false);
  const [showCrosshair, setShowCrosshair] = useState(false);

  return (
    <section data-testid={TEST_IDS.priceBlock} data-symbol={symbol}>
      <div data-testid={TEST_IDS.priceMain}>{mainPrice}</div>
      <div data-testid={TEST_IDS.priceChange}>{changePercent}</div>

      <div role="group" aria-label="price range">
        <button
          type="button"
          data-testid={TEST_IDS.priceRange1d}
          aria-pressed={range === '1d'}
          onClick={() => setRange('1d')}
        >
          1D
        </button>
        <button
          type="button"
          data-testid={TEST_IDS.priceRange7d}
          aria-pressed={range === '7d'}
          onClick={() => setRange('7d')}
        >
          7D
        </button>
        <button
          type="button"
          data-testid={TEST_IDS.priceRange30d}
          aria-pressed={range === '30d'}
          onClick={() => setRange('30d')}
        >
          30D
        </button>
      </div>

      <button
        type="button"
        data-testid={TEST_IDS.priceCandleToggle}
        onClick={() => setCandle((v) => !v)}
      >
        Candle View
      </button>

      <div
        data-testid={TEST_IDS.priceCanvas}
        data-range={range}
        data-candle={candle}
        onClick={() => setShowCrosshair(true)}
        role="img"
        aria-label="price chart"
      >
        {/* 示意：真实项目接入 chart 库 */}
        <span>Chart placeholder ({range})</span>
      </div>

      {showCrosshair && (
        <div data-testid={TEST_IDS.priceCrosshair} aria-hidden={false} />
      )}

      <a data-testid={TEST_IDS.priceViewDetails} href={`/asset/${symbol}`}>
        View Details
      </a>
    </section>
  );
}
