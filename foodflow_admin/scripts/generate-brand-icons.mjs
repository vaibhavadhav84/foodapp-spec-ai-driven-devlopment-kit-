// From the repository root run npm --prefix foodflow_admin run icons
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const root = fileURLToPath(new URL('../../', import.meta.url));
const master = sharp(join(root, 'branding/foodflow.png'));
const { width, height, hasAlpha } = await master.metadata();
if (width !== height || width < 1024 || hasAlpha) {
  throw new Error('Use a square RGB logo at least 1024 pixels wide with no alpha channel.');
}

const sizes = new Map();
function png(size) {
  if (!sizes.has(size)) {
    sizes.set(size, master.clone().resize(size).png({ compressionLevel: 9 }).toBuffer());
  }
  return sizes.get(size);
}

async function save(path, data) {
  const file = join(root, path);
  if (process.argv.includes('--check')) {
    if (!(await readFile(file)).equals(data)) {
      throw new Error('Outdated logo asset in ' + path);
    }
    return;
  }
  await mkdir(dirname(file), { recursive: true });
  await writeFile(file, data);
}

// Extend the solid corner color underneath Android's adaptive icon mask.
const corner = await master.clone()
  .extract({ left: 0, top: 0, width: 16, height: 16 })
  .resize(1, 1).raw().toBuffer();
const colors = Buffer.from(`<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="foodflow_icon_background">#${corner.toString('hex')}</color>
</resources>
`);

for (const app of ['foodflow_customer', 'foodflow_business']) {
  await save(app + '/assets/images/foodflow.png', await png(384));
  const res = app + '/android/app/src/main/res';
  await save(res + '/values/brand.xml', colors);
  await save(res + '/drawable-xxxhdpi/foodflow_logo.png', await png(384));
  for (const [density, pixels] of Object.entries({
    mdpi: 48, hdpi: 72, xhdpi: 96, xxhdpi: 144, xxxhdpi: 192,
  })) {
    await save(res + '/mipmap-' + density + '/ic_launcher.png', await png(pixels));
  }

  for (const catalog of ['AppIcon.appiconset', 'LaunchImage.imageset']) {
    const path = app + '/ios/Runner/Assets.xcassets/' + catalog;
    const { images } = JSON.parse(await readFile(join(root, path, 'Contents.json'), 'utf8'));
    for (const { filename, size, scale } of images) {
      const pixels = (size ? parseFloat(size) : 96) * parseFloat(scale);
      await save(path + '/' + filename, await png(pixels));
    }
  }
}

await save('foodflow_admin/public/foodflow.png', await png(192));
await save('foodflow_admin/src/app/apple-icon.png', await png(180));

// ICO directory followed by one PNG per browser display size.
const dimensions = [16, 32, 48];
const images = await Promise.all(dimensions.map(png));
const header = Buffer.alloc(6 + 16 * images.length);
header.writeUInt16LE(1, 2);
header.writeUInt16LE(images.length, 4);
let offset = header.length;
images.forEach((image, i) => {
  const entry = 6 + 16 * i;
  header[entry] = header[entry + 1] = dimensions[i];
  header.writeUInt16LE(1, entry + 4);
  header.writeUInt16LE(24, entry + 6);
  header.writeUInt32LE(image.length, entry + 8);
  header.writeUInt32LE(offset, entry + 12);
  offset += image.length;
});
await save('foodflow_admin/src/app/favicon.ico', Buffer.concat([header, ...images]));
