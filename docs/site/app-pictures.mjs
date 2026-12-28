// Turns the mobile app's pictures (shots/<language>/phone-*.png and tablet-*.png) into the ones the site
// shows, in WebP: phones are 780 by 1688, tablets 1600 wide. Then removes the originals.
import { readdir, readFile, rm, writeFile } from 'node:fs/promises';
import { chromium } from 'playwright';

const shots = new URL('shots/', import.meta.url);
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH });
const page = await browser.newPage();
for (const file of await readdir(shots, { recursive: true })) {
  if (!file.endsWith('.png')) continue;
  const source = new URL(file, shots);
  const data = await page.evaluate(
    async ([png, tablet]) => {
      const image = new Image();
      image.src = `data:image/png;base64,${png}`;
      await image.decode();
      if (tablet) {
        const size = { width: 1600, height: Math.round((1600 * image.height) / image.width) };
        const canvas = Object.assign(document.createElement('canvas'), size);
        const context = canvas.getContext('2d');
        context.imageSmoothingQuality = 'high';
        context.drawImage(image, 0, 0, size.width, size.height);
        return canvas.toDataURL('image/webp', 0.82).split(',')[1];
      }
      const canvas = Object.assign(document.createElement('canvas'), { width: 780, height: 1688 });
      const context = canvas.getContext('2d');
      context.imageSmoothingQuality = 'high';
      // Phones differ a little in height: keep the width, and the bottom of the screen in view.
      const height = (780 * image.height) / image.width;
      context.drawImage(image, 0, 1688 - height, 780, height);
      return canvas.toDataURL('image/webp', 0.82).split(',')[1];
    },
    [await readFile(source, 'base64'), file.includes('tablet-')],
  );
  await writeFile(new URL(file.replace(/png$/, 'webp'), shots), data, 'base64');
  await rm(source);
  console.info(file);
}
await browser.close();
