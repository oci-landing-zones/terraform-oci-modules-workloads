# OCI Landing Zones Object Storage Module - Basic Example

## Introduction

This example uses the [OCI Landing Zones Object Storage module](../../README.md) to create a private Standard bucket in the compartment defined by *compartment_ocid*.

- The bucket uses Oracle-managed encryption and has versioning enabled.
- The *default_freeform_tags* map assigns the tag `workload = "application"`.
- The *clean-incomplete-uploads* lifecycle rule aborts multipart uploads that remain incomplete for seven days. It leaves completed objects in the bucket.

## Using this example

1. Configure the OCI provider credentials and region. Grant the [IAM permissions](../../README.md#iam-permissions) for bucket management and lifecycle rules in the target compartment.
2. Copy [input.auto.tfvars.template](./input.auto.tfvars.template) to `input.auto.tfvars`. Replace the placeholders with your tenancy OCID, compartment OCID and a bucket name unique in your namespace and region.
3. From this directory, initialize Terraform and review the plan.

   ```shell
   terraform init
   terraform plan -out plan.out
   ```

4. Apply the plan and display the bucket details.

   ```shell
   terraform apply plan.out
   terraform output buckets
   ```

The *application* entry in the **buckets** output contains the bucket OCID, name, namespace and compartment OCID.

To remove the example, empty the bucket, including previous object versions and delete markers, then run `terraform destroy` from this directory.
