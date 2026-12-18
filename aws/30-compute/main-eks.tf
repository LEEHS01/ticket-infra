resource "aws_eks_cluster" "this" {
  name = "${local.namespace}-eks-${local.eks.name}"

  version  = local.eks.version
  role_arn = local.eks.role_arn

  vpc_config {
    subnet_ids              = local.app_subnet_ids
    endpoint_private_access = local.eks.endpoint_private_access
    endpoint_public_access  = local.eks.endpoint_public_access
  }

  access_config {
    authentication_mode                         = local.eks.authentication_mode
    bootstrap_cluster_creator_admin_permissions = local.eks.bootstrap_cluster_creator_admin_permissions
  }

  kubernetes_network_config {
    service_ipv4_cidr = local.eks.service_ipv4_cidr
  }

  tags = {
    Name = "${local.namespace}-eks-${local.eks.name}"
  }
}

resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "${local.namespace}-nodegroup-${local.node_group.name}"

  ami_type       = local.node_group.ami_type
  instance_types = local.node_group.instance_types
  capacity_type  = local.node_group.capacity_type
  disk_size      = local.node_group.disk_size

  scaling_config {
    desired_size = local.node_group.scaling_config.desired_size
    min_size     = local.node_group.scaling_config.min_size
    max_size     = local.node_group.scaling_config.max_size
  }

  node_role_arn = local.node_group.role_arn
  subnet_ids    = local.app_subnet_ids

  # vpc-cni가 먼저 있어야 노드가 Ready가 된다
  depends_on = [aws_eks_addon.vpc_cni, aws_eks_addon.kube_proxy, aws_eks_addon.pod_identity_agent]

  tags = {
    Name = "${local.namespace}-nodegroup-${local.node_group.name}"
  }
}
