# terraform-castai-omni-edge-location-aws

Terraform module for creating CAST AI edge locations on AWS.

## Breaking changes in v2

v2 is not backwards compatible with v1. Upgrading requires destroying the v1 edge location and creating a new one with v2.

Both versions can run simultaneously. During migration, create counterpart v2 edge locations first, then remove v1 once they are no longer in use.

**Note: creating new v1 edge locations will no longer be supported.**

### Running v1 and v2 simultaneously

Pin existing edge locations to v1 while creating new ones with v2:

```hcl
# Keep existing edge location on v1
module "castai_aws_edge_location_existing" {
  source  = "castai/omni-edge-location-aws/castai"
  version = "~> 1.0"

  cluster_id      = var.cluster_id
  organization_id = var.organization_id
  region          = "us-east-1"
  zones           = data.aws_availability_zones.available.names
}

# New edge location on v2
module "castai_aws_edge_location_new" {
  source  = "castai/omni-edge-location-aws/castai"
  version = "~> 2.0"

  cluster_id      = var.cluster_id
  organization_id = var.organization_id
  region          = "eu-west-1"
  zones           = data.aws_availability_zones.eu_west.names
}
```

## Usage

> **Warning**
> This module expects the cluster to be onboarded to CAST AI with OMNI enabled.

If `zones` is omitted, all available zones are used when creating a new VPC. When existing `subnet_ids` are provided, their zones are inferred automatically. Set `zones` explicitly to restrict the Edge Location to specific zones.

```hcl
module "castai_aws_edge_location" {
  source  = "castai/omni-edge-location-aws/castai"
  version = "~> 2.0"

  cluster_id      = var.cluster_id
  organization_id = var.organization_id
  region          = "us-east-1"

  tags = {
    ManagedBy = "terraform"
  }
}
```


## NATIVE mode

`control_plane_mode` accepts `SHARED` (the default), `DEDICATED`, or `NATIVE`. Use `NATIVE` only on a cluster where `omni-connect`, rather than `omni-agent`, is installed and the cluster is registered as NATIVE.

With NATIVE, omni-connect handles joining external machines through `OmninetJoinRequests`. The `control_plane`, `networking`, `liqo`, and `addons` settings are not used for an EdgeCluster: omit them instead of configuring k0s or Liqo for this mode. Zones are discovered automatically by CAST AI. AWS IAM, VPC/subnet, security-group, and optional instance-profile settings remain provider-specific inputs.

See [`examples/native`](./examples/native) for a minimal configuration. The mode requires CAST AI provider `>= 9.24.0`. These examples validate configuration; they do not provision a VM by themselves.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 4.0 |
| <a name="requirement_castai"></a> [castai](#requirement\_castai) | >= 9.24.0 |
| <a name="requirement_null"></a> [null](#requirement\_null) | >= 3.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_iam_policy.castai](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.castai](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.castai](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_internet_gateway.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_nat_gateway.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_security_group.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_subnet.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |
| [castai_edge_configuration.this](https://registry.terraform.io/providers/castai/castai/latest/docs/resources/edge_configuration) | resource |
| [castai_edge_configuration_default.this](https://registry.terraform.io/providers/castai/castai/latest/docs/resources/edge_configuration_default) | resource |
| [castai_edge_location.this](https://registry.terraform.io/providers/castai/castai/latest/docs/resources/edge_location) | resource |
| [null_resource.validate](https://registry.terraform.io/providers/hashicorp/null/latest/docs/resources/resource) | resource |
| [random_id.suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [aws_availability_zone.zones](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/availability_zone) | data source |
| [aws_availability_zones.available](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/availability_zones) | data source |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |
| [aws_subnet.existing](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/subnet) | data source |
| [castai_omni_cluster.this](https://registry.terraform.io/providers/castai/castai/latest/docs/data-sources/omni_cluster) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_addons"></a> [addons](#input\_addons) | Optional addons to install on the edge cluster. Defaults to null (provider installs nvidia-gpu-operator by default).<br/>Set to an empty list to install no addons.<br/><br/>Each addon supports:<br/>- name (string, required): Addon identifier. One of: nvidia-gpu-operator, nvidia-dra, nvidia-network-operator, oci-csi.<br/>- values (string, optional): Helm values for the addon, encoded as a JSON object. | <pre>list(object({<br/>    name   = string<br/>    values = optional(string)<br/>  }))</pre> | `null` | no |
| <a name="input_cluster_id"></a> [cluster\_id](#input\_cluster\_id) | CAST AI cluster ID | `string` | n/a | yes |
| <a name="input_control_plane"></a> [control\_plane](#input\_control\_plane) | Edge location control plane configuration.<br/>- ha (bool): enable high availability mode for the Edge location control plane (default: true)<br/>- external\_address (string, optional): the IP address or hostname used to reach the API server from outside the cluster, if in-cluster LoadBalancer services are not reachable (e.g. cluster is hidden behind an external LoadBalancer).<br/>- api\_server\_port (number, optional): the port used for the API server. Defaults to the system value when unset.<br/>- konnectivity\_port (number, optional): the port used for the konnectivity server. Defaults to the system value when unset.<br/>- service\_annotations (map(string), optional): custom annotations to apply to the control plane service. | <pre>object({<br/>    ha                  = optional(bool, true)<br/>    external_address    = optional(string)<br/>    api_server_port     = optional(number)<br/>    konnectivity_port   = optional(number)<br/>    service_annotations = optional(map(string))<br/>  })</pre> | `{}` | no |
| <a name="input_control_plane_mode"></a> [control\_plane\_mode](#input\_control\_plane\_mode) | Control plane mode for the edge location: SHARED, DEDICATED, or NATIVE. NATIVE uses omni-connect installed on an existing cluster instead of EdgeCluster/k0s/Liqo. | `string` | `"SHARED"` | no |
| <a name="input_default_edge_configuration_name"></a> [default\_edge\_configuration\_name](#input\_default\_edge\_configuration\_name) | Name of the default edge configuration | `string` | `""` | no |
| <a name="input_description"></a> [description](#input\_description) | Description of the edge location | `string` | `null` | no |
| <a name="input_edge_configurations"></a> [edge\_configurations](#input\_edge\_configurations) | Map of AWS edge configurations to create for this edge location.<br/><br/>Each configuration supports the following attributes:<br/>- name (string, required): Name of the edge configuration.<br/>- image\_id (string, optional): AMI ID or name filter for edge instances (e.g., "ami-0abcdef1234567890" or "al2023-ami-ecs-hvm-*").<br/>- boot\_disk\_size\_gib (number, optional): Boot disk size in GiB.<br/>- user\_data\_base64 (string, optional): Base64 encoded user data to run on the edge as part of bootstrap. The payload must start with either `#cloud-config` (cloud-init YAML) or `#!` (shell script with a shebang).<br/>- tags (map(string), optional): Tags to apply to edge instances created with this configuration.<br/>- cri<br/><br/>Example:<br/>edge\_configurations = {<br/>  "default" = {<br/>    image\_id = "ami-0abcdef1234567890"<br/>    tags = {<br/>      Environment = "production"<br/>    }<br/>  }<br/>  "gpu" = {<br/>    image\_id           = "ami-0gpu1234567890"<br/>    boot\_disk\_size\_gib = 200<br/>    tags = {<br/>      Workload = "gpu"<br/>    }<br/>  }<br/>} | <pre>map(object({<br/>    name               = string<br/>    image_id           = optional(string)<br/>    boot_disk_size_gib = optional(number)<br/>    user_data_base64   = optional(string)<br/>    cri                = optional(map(string), {})<br/>    tags               = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_instance_profile"></a> [instance\_profile](#input\_instance\_profile) | AWS IAM instance profile ARN to be attached to edge instances. It can be used to grant permissions to access other AWS resources such as ECR. | `string` | `null` | no |
| <a name="input_liqo"></a> [liqo](#input\_liqo) | Liqo configuration for the edge cluster.<br/>- gateway\_replicas (number, optional): number of active replicas for the Liqo gateway servers and clients. Defaults to 1 when unset.<br/>- gateway\_server (object, optional): configuration overrides for the Liqo gateway server:<br/>  - service\_labels (map(string), optional): custom labels to apply to the Liqo gateway service.<br/>  - service\_annotations (map(string), optional): custom annotations to apply to the Liqo gateway service.<br/>  - external\_address (string, optional): the IP address or hostname used to reach the Liqo gateway server from outside the cluster, if in-cluster LoadBalancer services are not reachable (e.g. cluster is hidden behind an external LoadBalancer).<br/>  - external\_port (number, optional): the port used for the Liqo gateway server. Defaults to the system value when unset. | <pre>object({<br/>    gateway_replicas = optional(number)<br/>    gateway_server = optional(object({<br/>      service_labels      = optional(map(string))<br/>      service_annotations = optional(map(string))<br/>      external_address    = optional(string)<br/>      external_port       = optional(number)<br/>    }))<br/>  })</pre> | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Name for the edge location. If not provided, will be auto-generated | `string` | `null` | no |
| <a name="input_networking"></a> [networking](#input\_networking) | Edge cluster networking configuration.<br/>- tunneled\_cidrs (list(string)): list of destination CIDR blocks whose traffic should be routed through the main cluster instead of directly from the edge cluster.<br/>- pod\_cidr (string): pod network range of the edge cluster. Defaults to the k0s default (10.244.0.0/16) when omitted. Immutable after creation.<br/>- service\_cidr (string): service network range of the edge cluster. Defaults to the k0s default (10.96.0.0/12) when omitted. Immutable after creation.<br/>- external\_cidr (string): external CIDR used by Liqo on the edge cluster. Defaults to 10.70.0.0/16 when omitted. Immutable after creation. | <pre>object({<br/>    tunneled_cidrs = optional(list(string))<br/>    pod_cidr       = optional(string)<br/>    service_cidr   = optional(string)<br/>    external_cidr  = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | CAST AI organization ID | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region (must match AWS provider configuration) | `string` | n/a | yes |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | List of subnet IDs from the existing VPC. Required when vpc\_id is provided. Example: ["subnet-xxx", "subnet-yyy"] | `list(string)` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to AWS resources | `map(string)` | `{}` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | CIDR block for the VPC (only used when creating a new VPC) | `string` | `"10.0.0.0/16"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of existing VPC to use. If not provided, a new VPC will be created. | `string` | `null` | no |
| <a name="input_vpc_peered"></a> [vpc\_peered](#input\_vpc\_peered) | Whether existing VPC is peered with main cluster's VPC. Field is ignored if vpc\_id is not provided or main cluster is not EKS | `bool` | `false` | no |
| <a name="input_zones"></a> [zones](#input\_zones) | List of availability zones. When creating a new VPC, subnets will be created in these zones; if omitted, all available zones are used. When using an existing VPC, must match the zones of the provided subnet\_ids (in the same order); if omitted, zones are inferred from the subnets. | `list(string)` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_aws_resources"></a> [aws\_resources](#output\_aws\_resources) | AWS resources used for the edge location |
| <a name="output_edge_configuration_ids"></a> [edge\_configuration\_ids](#output\_edge\_configuration\_ids) | Map of edge configuration IDs by configuration key |
| <a name="output_edge_location_id"></a> [edge\_location\_id](#output\_edge\_location\_id) | CAST AI edge location ID |
| <a name="output_edge_location_name"></a> [edge\_location\_name](#output\_edge\_location\_name) | CAST AI edge location name |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | IAM role ARN used for CAST AI OIDC federation |
<!-- END_TF_DOCS -->

## License

MIT
