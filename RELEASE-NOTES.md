# Unreleased - 0.4.0

## Object Storage

1. Added the [Object Storage module](./object-storage/) for buckets with compartment and Vault key references, tags, storage tiers, versioning, object events, and lifecycle rules. Buckets are private by default. Set `is_public = true` on an individual bucket to allow anonymous object reads without listing. See [Orchestrator issue #64](https://github.com/oci-landing-zones/terraform-oci-modules-orchestrator/issues/64).

# December 21, 2026 Release Notes - 0.3.1

## OCI provider compatibility

- The OKE module now allows OCI provider 9.x and later. The minimum remains `8.19.0`. Terraform keeps a compatible version recorded in the root lock file during normal initialization. Without a lock file or with `terraform init -upgrade`, Terraform can select a newer major version even when no OKE clusters are configured.

## OKE

- Upgrade the official upstream OKE module from `v5.5.2` to `v5.5.4`. This includes the disabled-subnet planning fix and preserves explicit network security group creation modes when NSG IDs are unknown until apply, so Landing Zone networking and OKE can be planned together.

## Compute and Storage

- [Issue 51](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/51): set `instances_configuration.instances.<key>.enable_backup_policy` or `storage_configuration.block_volumes.<key>.enable_backup_policy` to false to skip the individual backup-policy assignment. Both switches default to true, including when omitted or null. Removing an existing assignment preserves the volume and its backups. Policy names, bronze defaults and volume resource addresses retain their existing behavior; computed policy values can still resolve during apply.
- Volume groups resolve `backup_policy` from `custom_backup_policies`. OCI requires user-defined policies for volume groups; Oracle-managed policy names are rejected during planning instead of failing during apply. Existing members managed by this module can switch to a group policy in one apply: disable their individual assignments and select the group's custom policy. The module removes its managed individual assignments before creating the group assignment.

# October 27, 2026 Release Notes - 0.3.0 

## Updates in [OKE Module](./cis-oke/)

1. Refactored cluster and worker provisioning around official OKE module v5.5.2, including its one-hour eviction-duration drift fix.
2. **Breaking change:** each invocation now uses one `cluster_configuration`, shared worker defaults and keyed `worker_pools`; cluster output is singular. Only enhanced clusters with private API endpoints are supported. Managed nodes enforce IMDSv2; GVA is IPv4-only with public IP assignment disabled.
3. Added configurable cloud-init, managed-pool GVA, collection overrides and input validation. Version 0.3.0 targets new deployments; existing deployments should retain their tested legacy Git tag. No migration tooling is supplied.
4. Require a plan-known tenancy OCID for availability-domain discovery, allowing OKE and its workload compartment to be planned together.
4. Added current examples for cluster-only, managed and virtual pools, CIS level 2, GVA and multiple-cluster callers. Restored historical examples under `cis-oke/examples/legacy/`, with OKE sources pinned to `v0.2.9`.
5. The module remains at `cis-oke/`. Legacy implementations and examples remain available through pre-0.3.0 Git tags, including `v0.2.9`; there is no separate v2 directory.

## Breaking changes

1. OKE module is replaced with a new implementation without backward compatibility. Previuos implementations and examples remain available through pre-0.3.0 Git tags

# October 13, 2026 Release Notes - 0.2.9
## Updates in [Storage Module](./cis-compute-storage/)
1. [Issue 46](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/46): block volumes can now be restored from a Block Volume backup or cloned from a Block Volume or replica by setting *source.type* and *source.id*.
## Updates in [Compute Module](./cis-compute-storage/)
1. Added `primary_private_ip_targets`, a separate output of canonical private-IP OCIDs for Compute VNICs. Primary VNICs use `<instance-key>` and secondary VNICs use `<instance-key>.<vnic-key>`; a future third segment is reserved for selecting an explicit secondary IP. Existing `instances` and `secondary_vnics` output shapes are unchanged.

# July 06, 2026 Release Notes - 0.2.8
## Updates in [Compute Module](./cis-compute-storage/)
1. [Issue 38](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/38): instances can now be launched or updated from an existing or restored boot volume by setting *boot_volume.source_type* to *bootVolume* and providing *boot_volume.id*. Changing the source of an existing instance replaces its attached boot volume; schedule downtime and keep *preserve_on_source_change* enabled unless the replaced volume can safely be deleted.
2. The Compute and Storage module now requires OCI Terraform Provider 6.29.0 or later.

## Updates in [Storage Module](./cis-compute-storage/)
1. [Issue 16](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/16): custom Block Volume backup policies can now be created with *custom_backup_policies* and assigned to block volumes by policy key.
2. [Issue 34](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/34): File Storage quota enforcement and quota rules are now supported. OCI Terraform Provider 8.21.0 and earlier cannot toggle quota enforcement on an existing file system due to a provider bug; use the OCI CLI workaround documented in the [File Storage known issue](./cis-compute-storage/README.md#file-storage-known-issue).

## Updates in [OKE Module](./cis-oke/)
1. [Issue 37](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/37): managed node pools now accept *node_metadata*, including base64-encoded cloud-init scripts in the *user_data* key.

# May 11, 2026 Release Notes - 0.2.7
## Updates in [Compute Module](./cis-compute-storage/)
1. [Issue 32](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/32) fixed.
2. Ability to deploy Compute instances using the OCI Marketplace image listing resource ocid, in addition to name/version. Marketplace image information can be obtained by running [markeplace-images example](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/tree/main/marketplace-images/examples/marketplace-images). **NOTE THAT BY DEPLOYING A MARKETPLACE IMAGE USING THIS TERRAFORM MODULE YOU ARE IMPLICITLY AGREEING WITH ALL OCI MARKETPLACE TERMS, INCLUDING THE PRICING MODEL TERMS THAT APPLY TO THE SELECTED IMAGE.**
3. Replaced Hashicorp's template_file data source by templatefile() function, addressing Hashicorp's template provider deprecation in darwin_arm64 architecture.
4. [marketplace.tf](./cis-compute-storage/marketplace.tf) updated to avoid unsolicited updates on marketplace resources. Module clients that have dependencies on other resources can pass in newly added *marketplace_images_configuration* map keyed with the same instances keys used in *instance_configuration*. Check the new variable in [variables.tf](./cis-compute-storage/variables.tf).

# May 04, 2026 Release Notes - 0.2.6
## Updates in [Compute Module](./cis-compute-storage/)
1. [Issue 30](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/30): ability to specify licensing options added.
2. The code now properly handles non-provided (null) *storage_configuration*.

## Updates in [OKE module](./cis-oke/)
1. [Issue 31](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/issues/31): module now conveniently exposes node information as a map of nodes indexed by the node name per node pool, under newly added *nodes* output. 

Note, however, that node information is also available in the *node_pools* output, and can be retrieved as:
```
output "nodes" {
  value = { for k,v in module.oke.node_pools : k => v.nodes }
}
```
See [outputs.tf](https://github.com/oci-landing-zones/terraform-oci-modules-workloads/blob/v0.2.9/cis-oke/examples/flannel/basic/outputs.tf) for an example.

# March 5, 2026 Release Notes - 0.2.5
## Updates in [OKE module](./cis-oke/)
1. Fixed OpenID Connect bug causing drift and long runtimes when updating Terraform configurations unrelated to OpenID Connect variables.

# February 24, 2026 Release Notes - 0.2.4
## Updates in [Compute module](./cis-compute-storage/)
1. Volume Groups are now optional variables.
2. *backup_policy_id* has been replaced by *backup_policy*. Users can now choose to provide the display name of the Oracle managed backup policy they wish to use.
3. Users can now pass key names of Block Volumes in addition to OCIDs when creating Volume Groups.

# December 16, 2025 Release Notes - 0.2.3
## Updates in [OKE module](./cis-oke/)
1. Add support for OpenID Discovery and Authentication for third-party services to access non-OCI resources. Only available for enhanced clusters. 
2. Add precondition validation to ensure virtual node pools can only be deployed with VCN-native pod clusters.
3. Fixed preemptible node bug preventing deployment of non-preemptible nodes. Users can now choose between preemptible or on-demand nodes in their node pool placement. 
4. Restructured boot volume-related variables in *variables.tf*. Changed *boot_volume* object variable to *boot_volume_size* number variable, and moved *boot_volume.preserve_boot_volume* to *placement.preserve_boot_volume_on_preempting*

# October 10, 2025 Release Notes - 0.2.2
# Updates
1. Format the code to adhere to Terraform standards. 
## Updates in [Compute module](./cis-compute-storage/)
1. File Storage: Add support for Volume Group and Backup creation
2. Compute: *vpus_per_gb* variable added as an optional input variable. Default is 10. 

# July 15, 2025 Release Notes - 0.2.1
## Updates in [Compute module](./cis-compute-storage/)
1. Oracle back up policies now have dynamic look up, allowing the code to work for all OCI regions. 
2. *disable_legacy_imds_endpoints* is now an optional input variable. Set to true to disable legacy service endpoints.


# May 02, 2025 Release Notes - 0.2.0
## Updates in [Compute module](./cis-compute-storage/)
1. Marketplace listing check disabled for marketplace images.


# December 18, 2024 Release Notes - 0.1.9
## Updates in [Compute module](./cis-compute-storage/)
1. Compute: logic updated for platform images lookup by name.
2. Block Volumes: precondition check for cross region replication and encryption with customer managed key removed.
3. File Storage: following attributes were added to *mount_targets* attribute: *network_security_groups*, *hostname_label*, *defined_tags*, *freeform_tags*.


# December 04, 2024 Release Notes - 0.1.8
## Updates in [Compute module](./cis-compute-storage/)
1. Support for ZPR (Zero Trust Packet Routing) attributes on Compute instances and secondary VNICs. See *zpr_attributes* attribute in [Compute module documentation](./cis-compute-storage/README.md#compute-1) for details.
2. Disabled precondition check on platform images supported shapes when the platform image OCID is provided as the Compute image source.


# October 14, 2024 Release Notes - 0.1.7
## Updates in [Compute module](./cis-compute-storage/)
1. Marketplace images, platform images and custom images split for clarity in module interface. 
2. Marketplace image's *publisher_name* attribute has been removed and *version* attribute has been introduced. See [Compute section](./README.md#compute) for usage guidance.
3. Marketplace images configured with automatic Marketplace agreements.
4. Module now validates whether provided shape is compatible with provided marketplace or platform image. 


# August 28, 2024 Release Notes - 0.1.6
## Updates
1. All modules now require Terraform binary equal or greater than 1.3.0.
2. *cislz-terraform-module* tag renamed to *ocilz-terraform-module*.


# July 25, 2024 Release Notes - 0.1.5
## Updates    
1. Aligned README.md structure to Oracle's GitHub organizations requirements.

# May 15, 2024 Release Notes - 0.1.4

## New
1. OKE module added, supporting basic and enhanced clusters, with managed node pools and virtual node pools. See [OKE module](./cis-oke/README.md) for details.

## Updates
1. Compute module can now manage cluster networks and compute clusters. See [Clusters](./cis-compute-storage/README.md#clusters-1) for details.
2. Compute module now supports cloud-init scripts passed in as a file or as a string in [Terraform heredoc style](https://developer.hashicorp.com/terraform/language/expressions/strings#heredoc-strings). See [Compute](./cis-compute-storage/README.md#compute-1) for details.
3. Compute module now supports SSH public keys passed in as a file or as a string.

# February 29, 2024 Release Notes - 0.1.3

## Updates
### CIS Compute & Storage Module
1. Compute aligns with CIS Benchmark 2.0.0: in additional to encryption at rest, CIS profile level now drives in-transit encryption, secure Boot (Shielded instances), and the availability of legacy Metadata service endpoint.
    - CIS profile level 1 enables in-transit encryption.
    - CIS profile level 2 enables secure boot and disables legacy Metadata service endpoint.
    
2. [Cloud Agent Requirements](./cis-compute-storage/README.md#cloud-agent-requirements) documented.

# October 30, 2023 Release Notes - 0.1.2

## Updates
1. [How to Mount Block Volumes](#0-1-2-bv-mount-doc)
2. [Network dependency aligned with CIS Landing Zone Networking Module Output](#0-1-2-net-dep)

### <a name="0-1-2-bv-mount-doc">How to Mount Block Volumes</a>
Instructions are provided in [README.md](./README.md) for mounting block volumes. The modules does not mount volumes automatically.

### <a name="0-1-2-net-dep">Network dependency aligned with CIS Landing Zone Networking Module Output</a>
*network_dependency* input variable aligns with [CIS Landing Zone Networking](https://github.com/oracle-quickstart/terraform-oci-cis-landing-zone-networking) module output. The Networking module outputs resources grouped by resource type ("vcns", "subnets", "network_security_groups", etc.). All modules in this repository have been updated accordingly. This impacts the contents of *network_dependency* variable. See [external-dependencies](./cis-compute-storage/examples/external-dependencies/) for an example.

# October 05, 2023 Release Notes - 0.1.1

## Updates
1. [Secondary VNICs](#0-1-1-compute-secondary-vnics)

### <a name="0-1-1-compute-secondary-vnics">Secondary VNICs</a>
Compute module can configure instances with secondary VNICs and secondary IPs per VNIC.

# September 22, 2023 Release Notes - 0.1.0

## Added
1. [Initial Release](#0-1-0-initial)

### <a name="0-1-0-initial">Initial Release</a>
Modules for Compute, Storage, Platform Images and Marketplace Images

#### [Compute](./cis-compute-storage/)
- CIS profile level drives data at rest encryption configuration.
- Boot volumes encryption with customer managed keys from OCI Vault service.
- In-transit encryption for boot volumes and attached block volumes.
- Data in-use encryption for platform images ([Confidential computing](https://docs.oracle.com/en-us/iaas/Content/Compute/References/confidential_compute.htm)).
- [Shielded instances](https://docs.oracle.com/en-us/iaas/Content/Compute/References/shielded-instances.htm).
- Boot volumes backup with Oracle managed policies.
- [Cloud Agent Plugins](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins.htm).

#### [Block Volumes](./cis-compute-storage/)
- CIS profile level drives data at rest encryption configuration.
- Data at rest encryption with customer managed keys from OCI Vault service.
- In-transit encryption for attached Compute instances.
- Cross-region replication for strong cyber resilience posture.
- Backups with Oracle managed policies.
- [Shareable block volume attachments](https://docs.oracle.com/en-us/iaas/Content/Block/Tasks/attachingvolumetomultipleinstances.htm).

#### [File Storage](./cis-compute-storage/)
- CIS profile level drives data at rest encryption configuration.
- Data at rest encryption with customer managed keys from OCI Vault service.
- Cross-region replication for strong cyber resilience posture.
- Backups with custom snapshot policies.

#### [Platform Images](./platform-images/)
- Aids in finding OCI Platform images.

#### [Marketplace Images](./marketplace-images/)
- Aids in finding OCI Marketplace images.
