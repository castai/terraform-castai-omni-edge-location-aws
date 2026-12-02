module "castai_aws_edge_location_native" {
  source = "../.."

  name               = "native-aws-example"
  description        = "NATIVE EdgeLocation example. CI validates configuration only."
  cluster_id         = "00000000-0000-0000-0000-000000000001"
  organization_id    = "00000000-0000-0000-0000-000000000002"
  region             = "eu-central-1"
  zones              = ["eu-central-1a"]
  control_plane_mode = "NATIVE"
}
