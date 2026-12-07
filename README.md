# AERA recovery for OnePlus 9R (lemonades)

## Reproducible device checkout

The device-specific local manifest is
[`manifest/lemonades.xml`](manifest/lemonades.xml). It pins the device tree,
kernel, vendor blobs, QTI boot-control implementation, Qualcomm decrypt
support, and the QTI-wired `hardware/interfaces` fork to immutable commits.
The device-tree revision is the `lemonades-aera-v1` tag.

From an initialized AERA Android source checkout, install the manifest and sync:

```sh
mkdir -p .repo/local_manifests
curl -fL \
  https://raw.githubusercontent.com/spidey-t/android_device_oneplus_lemonades/lemonades-aera-v1/manifest/lemonades.xml \
  -o .repo/local_manifests/lemonades.xml
repo sync
```

The local manifest is workspace-wide, but this manifest is intended for a
lemonades-only checkout. It replaces the shared `hardware/interfaces` project
with the QTI boot-control variant. The AERA base manifest still supplies the
common Android/AERA source projects; this file locks the lemonades-specific
inputs.

`twrp.dependencies` mirrors the roomservice dependencies for environments that
use roomservice instead of the local manifest. `device/oneplus/sm8250-common`
and `hardware/oplus` are intentionally omitted: this recovery-only product
does not inherit or reference them. Qualcomm's `gpt-utils` is built from
`hardware/qcom/bootctrl`, so `device/qcom/common` is not required.

## Follow-up differences from instantnoodlep

These are optional parity features, not prerequisites for building the
recovery or sideloading:

- **Fingerprint authentication:** instantnoodlep bundles and starts its
  Goodix/OPlus HIDL stack. Lemonades does not enable AERA fingerprint auth.
  Port only with the 9R-matched fingerprint HAL, firmware, and dependencies;
  do not copy the 8 Pro binaries blindly.
- **Recovery audio:** instantnoodlep includes an AERA audio bridge, tinyalsa,
  and an audio startup service. Lemonades currently has mixer configuration
  files but no equivalent recovery audio bridge/service.
- **Mobile data:** instantnoodlep enables the AERA cellular provider;
  lemonades explicitly disables it (`AERA_ENABLE_MOBILE_DATA=0`).
- **WLAN maturity:** both trees enable WLAN, but lemonades' init/scripts are
  still a staged SM8250/QCA6390 bring-up and have not been validated on-device.
- **Fake reserve partitions:** instantnoodlep recreates `reserve_a`/`reserve_b`
  links for its own layout. Confirm that the 9R GPT or supported ROMs need
  these before adding an equivalent service.

The boot-control implementations also differ intentionally: instantnoodlep's
tree uses TeamWin's legacy bootctrl layout; lemonades uses the QTI GPT HAL.
Lemonades slot switching still needs on-device validation, including the
known limitation that its recovery UFS boot-LUN setter is a stub.

## Required functional follow-up

Lemonades starts `boot-hal-1-1` but does not currently start
`health-hal-2-1`. The Health HAL service is disabled by default, while
fastbootd waits for it. Add `start health-hal-2-1` to the recovery boot action
and test fastbootd USB before treating fastbootd as supported.
