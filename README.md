# GROESTLCOIN WALLET

Welcome to _Groestlcoin Wallet_, a standalone Groestlcoin payment app for your Android device!

This project contains several sub-projects:

 * __wallet__:
     The Android app itself. This is probably what you're searching for.
 * __metadata__:
     App description and promo material for the app stores.
 * __market__:
     Additional Groestlcoin branding and testnet store assets.


### PREREQUISITES FOR BUILDING

You'll need git, a Java 17 SDK and Gradle 7.6.6 for this. We'll assume Ubuntu 24.04 LTS (Noble Numbat)
for the package installs.

    # first time only
    sudo apt install git openjdk-17-jdk

Install Gradle 7.6.6 from https://docs.gradle.org/7.6.6/userguide/installation.html (or via SDKMAN),
as the Gradle package shipped by Ubuntu is too old for the Android Gradle Plugin used here.

Create a directory for the Android SDK (e.g. `android-sdk`) and point the `ANDROID_HOME` variable to it.

Download the [Android SDK Tools](https://developer.android.com/studio/index.html#command-tools)
and unpack it to `$ANDROID_HOME/`.

Finally, the last preparative step is acquiring the source code. Again in your workspace, use:

    # first time only
    git clone -b master https://github.com/Groestlcoin/groestlcoin-wallet.git groestlcoin-wallet
    cd groestlcoin-wallet


### BUILDING

You can build all sub-projects in all flavors at once using Gradle:

    # each time
    gradle clean build

For details about building the wallet see the [specific README](wallet/README.md).


### REPRODUCIBLE BUILD

Alternatively, you can build using buildah:

    # each time
    buildah build --cap-add sys_admin --device /dev/fuse --file build.Containerfile --output build/ .

Access to FUSE and the SYS_ADMIN capability are needed for mounting disorderfs
in order to sort the directory entries of the project folder.

The unsigned APKs are written to the specified output directory. The reproducible-build
GitHub workflow signs them with the release keystore when the signing secrets are configured.

### SIGNING

To sign the release APKs (mainnet `prod` and testnet `dev`) in GitHub Actions, configure
these repository secrets:

 * `KEYSTORE_BASE64`: base64-encoded release keystore (PKCS12 or JKS)
 * `KEYSTORE_PASSWORD`: keystore password
 * `KEY_ALIAS`: key alias
 * `KEY_PASSWORD`: key password

If these secrets are not available (for example for pull requests from forks), the workflows
still build the APKs, but leave them unsigned.

### Stores
 * __Testnet__:
   <a href="https://f-droid.org/app/hashengineering.groestlcoin.wallet_test">F-Droid</a> |
   <a href='https://play.google.com/store/apps/details?id=hashengineering.groestlcoin.wallet_test'>Google Play</a>
 * __Mainnet__:
   <a href="https://f-droid.org/app/hashengineering.groestlcoin.wallet">F-Droid</a> |
   <a href='https://play.google.com/store/apps/details?id=hashengineering.groestlcoin.wallet'>Google Play</a>
