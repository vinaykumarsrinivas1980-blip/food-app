import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(__dirname, '../..');
const webAssetsRoot = path.join(projectRoot, 'build', 'web', 'assets');

const fontCopies = [
  {
    src: 'C:/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    dest: path.join(webAssetsRoot, 'fonts', 'MaterialIcons-Regular.otf'),
  },
  {
    src: path.join(
      process.env.LOCALAPPDATA ?? 'C:/Users/vinay/AppData/Local',
      'Pub/Cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf',
    ),
    dest: path.join(webAssetsRoot, 'packages', 'cupertino_icons', 'assets', 'CupertinoIcons.ttf'),
  },
];

for (const { src, dest } of fontCopies) {
  if (!fs.existsSync(src)) {
    console.warn(`Font source not found: ${src}`);
    continue;
  }
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.copyFileSync(src, dest);
  console.log(`Copied ${path.basename(dest)} -> ${path.relative(projectRoot, dest)}`);
}
