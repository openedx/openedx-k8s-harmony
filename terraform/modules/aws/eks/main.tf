terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.62"
    }
  }
}

locals {
  cluster_autoscaler_tags = var.enable_cluster_autoscaler ? {
    "k8s.io/cluster-autoscaler/${var.cluster_name}" = "owned"
    "k8s.io/cluster-autoscaler/enabled"             = "true"
  } : {}

  post_bootstrap_user_data = var.post_bootstrap_user_data != null ? var.post_bootstrap_user_data : templatefile(
    "${path.module}/templates/post_bootstrap_user_data.tpl",
    {
      registry_credentials = var.registry_credentials
    }
  )

  control_plane_subnet_ids = var.control_plane_subnet_ids != null ? var.control_plane_subnet_ids : var.subnet_ids

  # Freezing only makes sense when the AMI is not pinned explicitly via `ami_id`.
  freeze_worker_node_ami = var.freeze_worker_node_ami && var.ami_id == ""

  # The node group is created with a name prefix, so its full name is not known upfront.
  current_worker_node_group_names = local.freeze_worker_node_ami ? [
    for name in data.aws_eks_node_groups.current[0].names : name
    if startswith(name, "${var.worker_node_group_name}-")
  ] : []

  worker_node_ami_id = (
    var.ami_id != "" ? var.ami_id :
    local.freeze_worker_node_ami ? data.aws_launch_template.current_worker[0].image_id :
    data.aws_ami.latest_ubuntu_eks[0].id
  )
}

data "aws_ami" "latest_ubuntu_eks" {
  # If a custom AMI is provided or the current one is frozen, do not fetch the latest Ubuntu EKS AMI
  count = var.ami_id == "" && !local.freeze_worker_node_ami ? 1 : 0

  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu-eks/k8s_${var.kubernetes_version}/images/hvm-ssd-gp3/ubuntu-${var.ubuntu_version}-${var.worker_node_architecture}-server-*"]
  }
}

# When the AMI is frozen, read the AMI from the launch template currently used by the worker node group
# to avoid rolling out new nodes when a newer AMI is released.
data "aws_eks_node_groups" "current" {
  count = local.freeze_worker_node_ami ? 1 : 0

  cluster_name = var.cluster_name
}

data "aws_eks_node_group" "current_worker" {
  count = local.freeze_worker_node_ami ? 1 : 0

  cluster_name    = var.cluster_name
  node_group_name = one(local.current_worker_node_group_names)

  lifecycle {
    precondition {
      condition     = length(local.current_worker_node_group_names) == 1
      error_message = "Cannot freeze the worker node AMI: expected exactly one node group named \"${var.worker_node_group_name}-*\" in the \"${var.cluster_name}\" cluster, found ${length(local.current_worker_node_group_names)}. Disable `freeze_worker_node_ami` (e.g., when creating the cluster)."
    }
  }
}

data "aws_launch_template" "current_worker" {
  count = local.freeze_worker_node_ami ? 1 : 0

  # The module updates the default version of the launch template, so the latest version is the one in use.
  id = data.aws_eks_node_group.current_worker[0].launch_template[0].id
}

data "aws_vpc" "main" {
  id = var.vpc_id
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.25"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version
  vpc_id             = data.aws_vpc.main.id
  subnet_ids         = var.subnet_ids

  control_plane_subnet_ids                 = local.control_plane_subnet_ids
  endpoint_public_access                   = true
  enable_irsa                              = true
  enable_cluster_creator_admin_permissions = true
  access_entries                           = var.access_entries
  cluster_tags                             = var.cluster_tags
  tags                                     = var.tags

  create_cloudwatch_log_group = false
  enabled_log_types           = []

  addons = {
    coredns = {
      name = "coredns"
    }
    kube-proxy = {
      name           = "kube-proxy"
      before_compute = true
    }
    vpc-cni = {
      name           = "vpc-cni"
      before_compute = true
    }
    aws-ebs-csi-driver = {
      name                     = "aws-ebs-csi-driver"
      service_account_role_arn = module.ebs_csi_irsa_role.arn
    }
  }

  # The security group rules below should not conflict with the recommended rules defined
  # here: https://github.com/terraform-aws-modules/terraform-aws-eks/blob/v21.25.0/node_groups.tf
  node_security_group_additional_rules = {
    ssh_access = {
      description = "Grant access ssh access to the nodes"
      protocol    = "tcp"
      from_port   = 22
      to_port     = 22
      type        = "ingress"
      cidr_blocks = concat([data.aws_vpc.main.cidr_block], var.worker_node_extra_ssh_cidrs)
    }

    ingress_self_all = {
      description = "Node to node all ports/protocols"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      self        = true
    }
  }

  # Keep the previous "no custom KMS key" behavior; in v21 setting `{}` enables a module-managed key.
  encryption_config = null

  iam_role_use_name_prefix = var.iam_role_use_name_prefix
  iam_role_name            = var.iam_role_name

  # for security group
  security_group_description     = var.cluster_security_group_description
  security_group_use_name_prefix = var.cluster_security_group_use_name_prefix
  security_group_name            = var.cluster_security_group_name

  eks_managed_node_groups = {
    ubuntu_worker = {
      ami_id                         = local.worker_node_ami_id
      ami_type                       = "AL2_x86_64"
      key_name                       = var.worker_node_ssh_key_name == "" ? null : var.worker_node_ssh_key_name
      name                           = var.worker_node_group_name
      subnet_ids                     = var.worker_node_subnet_ids != null ? var.worker_node_subnet_ids : var.subnet_ids
      use_latest_ami_release_version = false

      # This will ensure the bootstrap user data is used to join the node
      # By default, EKS managed node groups will not append bootstrap script;
      # this adds it back in using the default template provided by the module
      # Note: this assumes the AMI provided is an EKS optimized AMI derivative
      enable_bootstrap_user_data = true

      instance_types = var.worker_node_instance_types
      max_size       = var.max_worker_node_count
      min_size       = var.min_worker_node_count
      desired_size   = var.worker_node_count
      capacity_type  = var.worker_node_capacity_type

      create_security_group = false

      post_bootstrap_user_data = local.post_bootstrap_user_data

      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = var.worker_node_http_put_response_hop_limit
      }

      block_device_mappings = {
        sda1 = {
          device_name = "/dev/sda1"
          ebs = {
            volume_size = var.worker_node_disk_size
          }
        }
      }

      tags = merge(var.worker_node_groups_tags, local.cluster_autoscaler_tags)
    }
  }
}

module "ebs_csi_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "~> 6.8"

  name                  = "ebs-csi-controller-${var.cluster_name}"
  use_name_prefix       = false
  policy_name           = "ebs-csi-controller-${var.cluster_name}"
  attach_ebs_csi_policy = true
  tags                  = var.tags

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:ebs-csi-controller-sa"]
    }
  }
}

# Role required by cluster_autoscaler
module "cluster_autoscaler_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "~> 6.8"

  count = var.enable_cluster_autoscaler ? 1 : 0

  name                             = "cluster-autoscaler-${module.eks.cluster_name}"
  use_name_prefix                  = false
  policy_name                      = "cluster-autoscaler-${module.eks.cluster_name}"
  attach_cluster_autoscaler_policy = true
  cluster_autoscaler_cluster_names = [module.eks.cluster_name]
  tags                             = var.tags

  oidc_providers = {
    ex = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:cluster-autoscaler"]
    }
  }
}
