import { cp, mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const projectRoot = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const outputRoot = join(projectRoot, "dist");

await mkdir(outputRoot, { recursive: true });
for (const file of ["index.html", "main.js", "style.css"]) {
  await cp(join(projectRoot, "web", file), join(outputRoot, file));
}
const mainPath = join(outputRoot, "main.js");
const mainSource = await readFile(mainPath, "utf8");
await writeFile(mainPath, mainSource.replaceAll('fetch("../data/', 'fetch("./data/').replaceAll('../assets/art/', './assets/art/'));
const stylePath = join(outputRoot, "style.css");
const styleSource = await readFile(stylePath, "utf8");
await writeFile(stylePath, styleSource.replaceAll('url("../assets/', 'url("./assets/'));
await cp(join(projectRoot, "data"), join(outputRoot, "data"), { recursive: true, force: true });
await cp(join(projectRoot, "assets", "fonts"), join(outputRoot, "assets", "fonts"), { recursive: true, force: true });
await cp(join(projectRoot, "assets", "art"), join(outputRoot, "assets", "art"), { recursive: true, force: true });
await writeFile(join(outputRoot, ".gdignore"), "");

console.log(`Static web build ready: ${outputRoot}`);
