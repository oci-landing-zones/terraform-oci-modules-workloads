# OCI Landing Zones Object Storage Module - Basic Example

## Introduction

This example shows how to deploy a bucket and its lifecycle policy in OCI using the [OCI Landing Zones Object Storage module](../../README.md).

The example defines one bucket, *APP-BUCKET*, with the following characteristics.

- The bucket is private because *is_public* defaults to false. It uses the Standard storage tier and an Oracle-managed encryption key (OCI defaults).
- The bucket inherits its compartment and freeform tags from the *default_compartment_id* and *default_freeform_tags* attributes.
- The *versioning* attribute enables object versioning.
- The *clean-incomplete-uploads* rule aborts multipart uploads that remain incomplete for seven days. Completed objects remain in the bucket.

See [input.auto.tfvars.template](./input.auto.tfvars.template) for the variables configuration.

## Using this example

Configure your OCI provider credentials and grant the [IAM permissions](../../README.md#iam-permissions) for buckets and lifecycle policies.

1. Rename *input.auto.tfvars.template* to *\<project-name\>.auto.tfvars*, where *\<project-name\>* is any name of your choice.

2. Within *\<project-name\>.auto.tfvars*, replace the \<REPLACE-BY-\*\> placeholders.
   - Set *tenancy_ocid* and *region* to your tenancy OCID and deployment region.
   - Set *default_compartment_id* to the OCID of the compartment where you want to create the bucket.
   - Set *name* to a bucket name unique within your Object Storage namespace and region.

   If you already deployed this example, keep your existing bucket name and identifying key. For example, if you used *application*, replace *APP-BUCKET* with *application* in the template. Terraform uses the key in both the bucket and lifecycle policy addresses.

   Refer to the [Object Storage module README.md](../../README.md#storage) for details on the configuration attributes.

3. In this folder, run the typical Terraform workflow.

   ```
   terraform init
   terraform plan -out plan.out
   terraform apply plan.out
   ```

The *buckets* output includes the OCID, name, namespace and compartment OCID of *APP-BUCKET*.

**Note** &ndash; Before running `terraform destroy`, empty the bucket, including previous object versions and delete markers.
