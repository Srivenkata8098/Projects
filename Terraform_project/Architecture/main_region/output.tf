output "global_cluster_identifier" {
  value = aws_rds_global_cluster.aurora.global_cluster_identifier
}
output "instance_id_1" {
  value = module.private_1.instance_id
}
output "instance_id_2" {
  value = module.private_2.instance_id
}