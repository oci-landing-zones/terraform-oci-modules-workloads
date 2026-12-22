# CIS OKE specification

The authoritative typed input schema is [variables.tf](variables.tf). See the
[README](README.md) for behavior, [outputs.tf](outputs.tf) for outputs, and the
[configuration module](modules/configuration/) for normalization. Upgrade guidance
is included in the README.

Requires Terraform 1.4 or later and OCI provider 8.19.0 or later.
The upstream OKE module version is pinned in [oke.tf](oke.tf).

The legacy API remains documented in [the v0.2.9 specification](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/blob/v0.2.9/cis-oke/SPEC.MD).
