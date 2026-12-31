import assert from 'node:assert/strict';
import { test } from 'node:test';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ADDON_NAME, TOC_FILE, readText, repositoryRoot } from '../checks/lib.mjs';

// The game says nothing of an icon that it cannot read: it shows none.
test('the icon that the TOC names is there, as the game reads it and as small as it is drawn', () => {
    const icon = readText(TOC_FILE).match(/^## IconTexture: Interface\\AddOns\\([^\\]+)\\(\S+)\s*$/m);
    assert.ok(icon, `${TOC_FILE} names no icon of the addon`);
    const [, folder, name] = icon;
    assert.equal(folder, ADDON_NAME);
    const file = readFileSync(join(repositoryRoot, `${name.replaceAll('\\', '/')}.tga`));
    const [uncompressed, bitsOfAPixel, side] = [2, 32, 32];
    assert.deepEqual([file[2], file[16]], [uncompressed, bitsOfAPixel]);
    assert.deepEqual([file.readUInt16LE(12), file.readUInt16LE(14)], [side, side]);
});
