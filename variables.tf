variable "name" {
  type        = string
  description = "Name for the edge location. If not provided, will be auto-generated"
  default     = null
}

variable "cluster_id" {
  type        = string
  description = "CAST AI cluster ID"
}

variable "organization_id" {
  type        = string
  description = "CAST AI organization ID"
}

variable "description" {
  type        = string
  description = "Description of the edge location"
  default     = null
}

variable "region" {
  description = "AWS region (must match AWS provider configuration)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC (only used when creating a new VPC)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "zones" {
  description = "List of availability zones. When creating a new VPC, subnets will be created in these zones; if omitted, all available zones are used. When using an existing VPC, must match the zones of the provided subnet_ids (in the same order); if omitted, zones are inferred from the subnets."
  type        = list(string)
  default     = null
}

variable "vpc_id" {
  description = "ID of existing VPC to use. If not provided, a new VPC will be created."
  type        = string
  default     = null
}

variable "vpc_peered" {
  description = "Whether existing VPC is peered with main cluster's VPC. Field is ignored if vpc_id is not provided or main cluster is not EKS"
  type        = bool
  default     = false
}

variable "subnet_ids" {
  description = "List of subnet IDs from the existing VPC. Required when vpc_id is provided. Example: [\"subnet-xxx\", \"subnet-yyy\"]"
  type        = list(string)
  default     = null
}

variable "instance_profile" {
  description = "AWS IAM instance profile ARN to be attached to edge instances. It can be used to grant permissions to access other AWS resources such as ECR."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to AWS resources"
  type        = map(string)
  default     = {}
}

variable "control_plane_mode" {
  description = "Control plane mode for the edge location: SHARED, DEDICATED, or NATIVE. NATIVE uses omni-connect installed on an existing cluster instead of EdgeCluster/k0s/Liqo."
  type        = string
  default     = "SHARED"
  nullable    = false

  validation {
    condition     = contains(["SHARED", "DEDICATED", "NATIVE"], var.control_plane_mode)
    error_message = "control_plane_mode must be SHARED, DEDICATED, or NATIVE."
  }
}

variable "control_plane" {
  description = <<-EOT
    Edge location control plane configuration.
    - ha (bool): enable high availability mode for the Edge location control plane (default: true)
    - external_address (string, optional): the IP address or hostname used to reach the API server from outside the cluster, if in-cluster LoadBalancer services are not reachable (e.g. cluster is hidden behind an external LoadBalancer).
    - api_server_port (number, optional): the port used for the API server. Defaults to the system value when unset.
    - konnectivity_port (number, optional): the port used for the konnectivity server. Defaults to the system value when unset.
    - service_annotations (map(string), optional): custom annotations to apply to the control plane service.
  EOT
  type = object({
    ha                  = optional(bool, true)
    external_address    = optional(string)
    api_server_port     = optional(number)
    konnectivity_port   = optional(number)
    service_annotations = optional(map(string))
  })
  default = {}
}

variable "liqo" {
  description = <<-EOT
    Liqo configuration for the edge cluster.
    - gateway_replicas (number, optional): number of active replicas for the Liqo gateway servers and clients. Defaults to 1 when unset.
    - gateway_server (object, optional): configuration overrides for the Liqo gateway server:
      - service_labels (map(string), optional): custom labels to apply to the Liqo gateway service.
      - service_annotations (map(string), optional): custom annotations to apply to the Liqo gateway service.
      - external_address (string, optional): the IP address or hostname used to reach the Liqo gateway server from outside the cluster, if in-cluster LoadBalancer services are not reachable (e.g. cluster is hidden behind an external LoadBalancer).
      - external_port (number, optional): the port used for the Liqo gateway server. Defaults to the system value when unset.
  EOT
  type = object({
    gateway_replicas = optional(number)
    gateway_server = optional(object({
      service_labels      = optional(map(string))
      service_annotations = optional(map(string))
      external_address    = optional(string)
      external_port       = optional(number)
    }))
  })
  default = null
}

variable "networking" {
  description = <<-EOT
    Edge cluster networking configuration.
    - tunneled_cidrs (list(string)): list of destination CIDR blocks whose traffic should be routed through the main cluster instead of directly from the edge cluster.
    - pod_cidr (string): pod network range of the edge cluster. Defaults to the k0s default (10.244.0.0/16) when omitted. Immutable after creation.
    - service_cidr (string): service network range of the edge cluster. Defaults to the k0s default (10.96.0.0/12) when omitted. Immutable after creation.
    - external_cidr (string): external CIDR used by Liqo on the edge cluster. Defaults to 10.70.0.0/16 when omitted. Immutable after creation.
  EOT
  type = object({
    tunneled_cidrs = optional(list(string))
    pod_cidr       = optional(string)
    service_cidr   = optional(string)
    external_cidr  = optional(string)
  })
  default = null
}

variable "edge_configurations" {
  description = <<-EOT
    Map of AWS edge configurations to create for this edge location.

    Each configuration supports the following attributes:
    - name (string, required): Name of the edge configuration.
    - image_id (string, optional): AMI ID or name filter for edge instances (e.g., "ami-0abcdef1234567890" or "al2023-ami-ecs-hvm-*").
    - boot_disk_size_gib (number, optional): Boot disk size in GiB.
    - user_data_base64 (string, optional): Base64 encoded user data to run on the edge as part of bootstrap. The payload must start with either `#cloud-config` (cloud-init YAML) or `#!` (shell script with a shebang).
    - tags (map(string), optional): Tags to apply to edge instances created with this configuration.
    - cri

    Example:
    edge_configurations = {
      "default" = {
        image_id = "ami-0abcdef1234567890"
        tags = {
          Environment = "production"
        }
      }
      "gpu" = {
        image_id           = "ami-0gpu1234567890"
        boot_disk_size_gib = 200
        tags = {
          Workload = "gpu"
        }
      }
    }
  EOT
  type = map(object({
    name               = string
    image_id           = optional(string)
    boot_disk_size_gib = optional(number)
    user_data_base64   = optional(string)
    cri                = optional(map(string), {})
    tags               = optional(map(string), {})
  }))
  default = {}
}

variable "addons" {
  description = <<-EOT
    Optional addons to install on the edge cluster. Defaults to null (provider installs nvidia-gpu-operator by default).
    Set to an empty list to install no addons.

    Each addon supports:
    - name (string, required): Addon identifier. One of: nvidia-gpu-operator, nvidia-dra, nvidia-network-operator, oci-csi.
    - values (string, optional): Helm values for the addon, encoded as a JSON object.
  EOT
  type = list(object({
    name   = string
    values = optional(string)
  }))
  default = null
}

variable "default_edge_configuration_name" {
  type        = string
  description = "Name of the default edge configuration"
  default     = ""

  validation {
    condition     = var.default_edge_configuration_name == "" || can(var.edge_configurations[var.default_edge_configuration_name])
    error_message = "The specified default_edge_configuration_name does not match any key in var.edge_configurations."
  }
}
