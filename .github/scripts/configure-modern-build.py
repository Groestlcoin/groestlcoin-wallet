#!/usr/bin/env python3
"""Adapt the build files for newer Android Gradle Plugin / Gradle versions.

Usage: python3 .github/scripts/configure-modern-build.py <agp-version>

The main build files target AGP 7.4.1 / Gradle 7.5.1. Newer Gradle test
workflows patch them in the runner checkout before building.
"""
import pathlib
import sys

agp = sys.argv[1]
root = pathlib.Path('.')

p = root / 'build.gradle'
t = p.read_text(encoding='utf-8')
assert '7.4.1' in t
p.write_text(t.replace('7.4.1', agp), encoding='utf-8')

p = root / 'wallet/build.gradle'
t = p.read_text(encoding='utf-8')
assert 'android {\n' in t
t = t.replace(
    'android {\n',
    "android {\n"
    "    namespace 'de.schildbach.wallet'\n"
    "    ndkVersion '23.1.7779620'\n"
    "    buildFeatures { buildConfig true }\n",
    1,
)
if agp.startswith('9'):
    assert "archivesBaseName = 'groestlcoin-wallet'" in t
    t = t.replace(
        "archivesBaseName = 'groestlcoin-wallet'",
        "base { archivesName = 'groestlcoin-wallet' }",
        1,
    )
    t = t.replace("compileSdkVersion 'android-34'", "compileSdk = 34", 1)
    t = t.replace("minSdkVersion 26", "minSdk = 26", 1)
    t = t.replace("targetSdkVersion 34", "targetSdk = 34", 1)
p.write_text(t, encoding='utf-8')

p = root / 'wallet/AndroidManifest.xml'
lines = p.read_text(encoding='utf-8').splitlines(keepends=True)
lines = [line for line in lines if 'package="de.schildbach.wallet"' not in line]
p.write_text(''.join(lines), encoding='utf-8')
print('Configured build for AGP', agp)
