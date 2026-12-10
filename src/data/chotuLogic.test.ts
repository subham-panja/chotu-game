import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import {
  computeTensionIndex,
  computeAdaptiveStemMix,
  computeFolderStats,
  filterPromptCatalog,
  worldToSchematicX,
  type PromptCatalogItem,
} from './chotuLogic.ts';

describe('GullyChaosDirector Tension Math', () => {
  it('computes exact weighted tension T = 0.35*N + 0.25*E + 0.15*H + 0.25*P', () => {
    const t = computeTensionIndex({
      noise: 0.6,
      enemyProximity: 0.4,
      exposure: 0.8,
      pacingPressure: 0.2,
    });
    // 0.21 + 0.10 + 0.12 + 0.05 = 0.48
    assert.equal(t, 0.48);
  });

  it('dampens noise by 65% during thunder roll acoustic masking', () => {
    const normal = computeTensionIndex({
      noise: 1.0,
      enemyProximity: 0.0,
      exposure: 0.0,
      pacingPressure: 0.0,
    });
    const masked = computeTensionIndex({
      noise: 1.0,
      enemyProximity: 0.0,
      exposure: 0.0,
      pacingPressure: 0.0,
      thunderMaskActive: true,
    });
    assert.equal(normal, 0.35);
    assert.equal(masked, 0.123);
  });

  it('spikes exposure by +0.45 during lightning flash while clamping to 1.0', () => {
    const flashed = computeTensionIndex({
      noise: 0,
      enemyProximity: 0,
      exposure: 0.3,
      pacingPressure: 0,
      lightningFlashActive: true,
    });
    // effective H = 0.75 -> 0.15 * 0.75 = 0.1125 -> 0.113
    assert.equal(flashed, 0.113);
  });

  it('clamps extreme out-of-range inputs cleanly', () => {
    assert.equal(
      computeTensionIndex({
        noise: 5,
        enemyProximity: 5,
        exposure: 5,
        pacingPressure: 5,
      }),
      1,
    );
    assert.equal(
      computeTensionIndex({
        noise: -2,
        enemyProximity: -1,
        exposure: -1,
        pacingPressure: -1,
      }),
      0,
    );
  });
});

describe('Adaptive Music Stems & Camera Rig', () => {
  it('transitions across Calm -> Stalking -> Alert -> Chase regimes', () => {
    assert.equal(computeAdaptiveStemMix(0.1).regime, 'Calm');
    assert.equal(computeAdaptiveStemMix(0.3).regime, 'Stalking');
    assert.equal(computeAdaptiveStemMix(0.55).regime, 'Alert');
    assert.equal(computeAdaptiveStemMix(0.9).regime, 'Chase');
  });

  it('tightens camera FOV from 46 deg to 39 deg at maximum tension', () => {
    assert.equal(computeAdaptiveStemMix(0).fovDegrees, 46);
    assert.equal(computeAdaptiveStemMix(1).fovDegrees, 39);
    assert.equal(computeAdaptiveStemMix(1).chasePercussion, 1);
  });
});

describe('Asset Catalog Filtering & Schematic Projection', () => {
  const sample: PromptCatalogItem[] = [
    {
      id: '1',
      filename: 'chotu_front.png',
      title: 'Chotu Hero',
      category: 'Character',
      stage: 1,
      viewAngle: 'Front View',
      status: 'Generated PNG',
      prompt: 'Saffron hooded raincoat boy front view',
    },
    {
      id: '2',
      filename: 's02_rickshaw_34.png',
      title: 'Delhi Auto-Rickshaw',
      category: 'Prop',
      stage: 2,
      viewAngle: '3/4 Side View',
      status: 'Generated PNG',
      prompt: 'Green and yellow Old Delhi auto rickshaw',
    },
  ];

  it('filters by category, stage, and search text', () => {
    assert.equal(filterPromptCatalog(sample, '', 'Prop', 'All').length, 1);
    assert.equal(filterPromptCatalog(sample, 'saffron', 'All', 1).length, 1);
    assert.equal(filterPromptCatalog(sample, 'samovar', 'All', 'All').length, 0);
  });

  it('maps world X coordinates accurately to schematic viewport space', () => {
    assert.equal(worldToSchematicX(0, 0, 110, 900, 50), 50);
    assert.equal(worldToSchematicX(110, 0, 110, 900, 50), 850);
    assert.equal(worldToSchematicX(55, 0, 110, 900, 50), 450);
  });

  it('computes accurate per-folder generated and total asset counts', () => {
    const folderItems: PromptCatalogItem[] = [
      { ...sample[0], folder: 'characters', status: 'Generated PNG' },
      { ...sample[1], folder: 'stage02', status: 'Generated PNG' },
      { ...sample[1], id: '3', folder: 'stage02', status: 'Prompt Ready' },
    ];
    const stats = computeFolderStats(folderItems, ['characters', 'stage02', 'stage03']);
    assert.deepEqual(stats, [
      { folder: 'characters', total: 1, generated: 1 },
      { folder: 'stage02', total: 2, generated: 1 },
      { folder: 'stage03', total: 0, generated: 0 },
    ]);
    assert.equal(filterPromptCatalog(folderItems, '', 'All', 'All', 'stage02', 'Prompt Ready').length, 1);
  });
});
