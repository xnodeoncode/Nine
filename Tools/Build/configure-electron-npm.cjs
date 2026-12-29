const fs = require("node:fs");
const path = require("node:path");

const mode = process.argv[2];
const filePath = process.argv[3];

if (!mode || !filePath) {
  console.error(
    "Usage: configure-electron-npm.cjs <package|host> <generated-file>",
  );
  process.exit(1);
}

if (!fs.existsSync(filePath)) {
  console.error(`Generated Electron file not found: ${filePath}`);
  process.exit(1);
}

if (mode === "package") {
  const packageJson = JSON.parse(fs.readFileSync(filePath, "utf8"));
  packageJson.desktopName = "co.nineapp.nine.desktop";
  const splashImage = packageJson.splashscreen?.imageFile;
  if (splashImage) {
    const splashCandidates = [
      path.join(path.dirname(filePath), splashImage),
      path.resolve("wwwroot/assets", splashImage),
      path.resolve("4-Nine/wwwroot/assets", splashImage),
    ];
    const splashPath = splashCandidates.find((candidate) => fs.existsSync(candidate));
    if (!splashPath) {
      throw new Error(`Electron splash image not found: ${splashCandidates.join(", ")}`);
    }

    const dimensions = readPngDimensions(splashPath);
    packageJson.splashscreen.width = dimensions.width;
    packageJson.splashscreen.height = dimensions.height;
  }

  packageJson.dependencies = {
    ...packageJson.dependencies,
    "image-size": "^2.4.0",
  };
  packageJson.devDependencies = {
    ...packageJson.devDependencies,
    eslint: "^10.17.0",
  };
  packageJson.overrides = {
    ...packageJson.overrides,
    semver: "^7.8.6",
  };
  packageJson.allowScripts = {
    ...packageJson.allowScripts,
    electron: true,
    "electron-winstaller": true,
  };
  fs.writeFileSync(filePath, `${JSON.stringify(packageJson, null, 2)}\n`);
  process.exit(0);
}

function readPngDimensions(filePath) {
  const image = fs.readFileSync(filePath);
  const pngSignature = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

  if (image.length < 24 || !image.subarray(0, 8).equals(pngSignature)) {
    throw new Error(`Electron splash image is not a valid PNG: ${filePath}`);
  }

  return {
    width: image.readUInt32BE(16),
    height: image.readUInt32BE(20),
  };
}

if (mode === "host") {
  let source = fs.readFileSync(filePath, "utf8");
  const oldImport = "const { imageSize } = require('image-size');";
  const newImport =
    "const { imageSizeFromFile } = require('image-size/fromFile');";
  const oldCall =
    /imageSize\(imageFile, \(error, dimensions\) => \{\s+if \(error\) \{\s+console\.error\(`load splashscreen error:`, error\);\s+throw new Error\(error\.message\);\s+\}\s+startWindow\(dimensions\.width, dimensions\.height\);\s+\}\);/;
  const newCall = `imageSizeFromFile(imageFile)
        .then((dimensions) => startWindow(dimensions.width, dimensions.height))
        .catch((error) => {
            console.error('load splashscreen error:', error);
            throw error;
        });`;

  if (source.includes(oldImport)) {
    source = source.replace(oldImport, newImport);
  } else if (!source.includes(newImport)) {
    throw new Error("Could not locate ElectronNET image-size import");
  }

  if (oldCall.test(source)) {
    source = source.replace(oldCall, newCall);
  } else if (!source.includes(newCall)) {
    throw new Error("Could not locate ElectronNET image-size callback");
  }

  fs.writeFileSync(filePath, source);
  process.exit(0);
}

console.error(`Unknown mode: ${mode}`);
process.exit(1);
