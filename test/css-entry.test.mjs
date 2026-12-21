import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import test from 'node:test';
import { build } from 'vite';

const repoRoot = path.resolve(import.meta.dirname, '..');
const assetsDir = path.join(repoRoot, 'assets');

function extractCssImports(cssContent) {
  const imports = [];
  const pattern = /@import\s+(?:url\(\s*)?['"]?([^'")\s;]+)['"]?\s*\)?\s*;/g;
  for (const match of cssContent.matchAll(pattern)) {
    imports.push(match[1]);
  }
  return imports;
}

function createCleanConsumerFixture({ entryCss }) {
  const tmpRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'docs-workflow-css-'));
  const cacheAssetsDir = path.join(tmpRoot, 'caps-cache', 'docs-workflow', 'assets');
  const consumerDir = path.join(tmpRoot, 'consumer');
  const modulesDir = path.join(consumerDir, '.calcit', 'modules');

  fs.mkdirSync(cacheAssetsDir, { recursive: true });
  fs.mkdirSync(modulesDir, { recursive: true });

  // Copy only the module assets into a clean cache directory with no node_modules.
  for (const file of ['docs-workflow.css', 'github-gist.css', 'main.css', 'calcit-tile.png']) {
    fs.copyFileSync(path.join(assetsDir, file), path.join(cacheAssetsDir, file));
  }

  // Symlink the clean Caps module cache and the consumer's own node_modules.
  fs.symlinkSync(
    path.join(tmpRoot, 'caps-cache', 'docs-workflow'),
    path.join(modulesDir, 'docs-workflow'),
    'dir',
  );
  fs.symlinkSync(
    path.join(repoRoot, 'node_modules'),
    path.join(consumerDir, 'node_modules'),
    'dir',
  );

  fs.writeFileSync(
    path.join(consumerDir, 'index.html'),
    '<!doctype html><html><head><link rel="stylesheet" href="./entry.css"></head><body><div class="markdown-body calcit-tile"></div></body></html>\n',
  );
  fs.writeFileSync(path.join(consumerDir, 'entry.css'), entryCss);

  return { tmpRoot, consumerDir };
}

function readBuiltCss(distDir) {
  const distAssetsDir = path.join(distDir, 'assets');
  const cssFiles = fs.readdirSync(distAssetsDir).filter((file) => file.endsWith('.css'));
  assert.ok(cssFiles.length > 0, `Expected built CSS files in ${distAssetsDir}`);
  return cssFiles
    .map((file) => fs.readFileSync(path.join(distAssetsDir, file), 'utf8'))
    .join('\n');
}

test('assets/docs-workflow.css contains only relative module-local imports and assets', () => {
  const standaloneCss = fs.readFileSync(path.join(assetsDir, 'docs-workflow.css'), 'utf8');
  const imports = extractCssImports(standaloneCss);

  assert.deepEqual(imports, ['./github-gist.css']);
  for (const specifier of imports) {
    assert.ok(
      specifier.startsWith('./') || specifier.startsWith('../'),
      `Expected relative import in docs-workflow.css, got: ${specifier}`,
    );
    const resolved = path.resolve(assetsDir, specifier);
    assert.ok(fs.existsSync(resolved), `Missing local CSS import target: ${resolved}`);
  }

  assert.match(standaloneCss, /\.calcit-tile\b/);
  assert.match(standaloneCss, /calcit-tile\.png/);
  assert.ok(fs.existsSync(path.join(assetsDir, 'calcit-tile.png')));

  const gistCss = fs.readFileSync(path.join(assetsDir, 'github-gist.css'), 'utf8');
  assert.deepEqual(extractCssImports(gistCss), []);
});

test('assets/main.css stays backward-compatible and delegates module styles to docs-workflow.css', () => {
  const mainCss = fs.readFileSync(path.join(assetsDir, 'main.css'), 'utf8');
  const imports = extractCssImports(mainCss);

  assert.deepEqual(imports, [
    'github-markdown-css/github-markdown.css',
    'cirru-color/assets/cirru.css',
    './docs-workflow.css',
  ]);
});

test('clean Caps consumer builds with assets/docs-workflow.css without preserveSymlinks', async () => {
  const { tmpRoot, consumerDir } = createCleanConsumerFixture({
    entryCss: [
      '@import url("github-markdown-css/github-markdown.css");',
      '@import url("cirru-color/assets/cirru.css");',
      '@import url("./.calcit/modules/docs-workflow/assets/docs-workflow.css");',
      '',
    ].join('\n'),
  });

  try {
    await build({
      root: consumerDir,
      base: './',
      logLevel: 'silent',
      build: {
        outDir: 'dist',
        emptyOutDir: true,
      },
    });

    const css = readBuiltCss(path.join(consumerDir, 'dist'));
    assert.match(css, /\.markdown-body\b/);
    assert.match(css, /\.hljs\b/);
    assert.match(css, /\.calcit-tile\b/);
    assert.match(css, /calcit-tile|data:image\/png/);
  } finally {
    fs.rmSync(tmpRoot, { recursive: true, force: true });
  }
});

test('clean Caps consumer builds with assets/main.css when resolve.preserveSymlinks is enabled', async () => {
  const { tmpRoot, consumerDir } = createCleanConsumerFixture({
    entryCss: '@import url("./.calcit/modules/docs-workflow/assets/main.css");\n',
  });

  try {
    await build({
      root: consumerDir,
      base: './',
      logLevel: 'silent',
      resolve: {
        preserveSymlinks: true,
      },
      build: {
        outDir: 'dist',
        emptyOutDir: true,
      },
    });

    const css = readBuiltCss(path.join(consumerDir, 'dist'));
    assert.match(css, /\.markdown-body\b/);
    assert.match(css, /\.hljs\b/);
    assert.match(css, /\.calcit-tile\b/);
    assert.match(css, /calcit-tile|data:image\/png/);
  } finally {
    fs.rmSync(tmpRoot, { recursive: true, force: true });
  }
});
