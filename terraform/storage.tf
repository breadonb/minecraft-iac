resource "aws_ecr_repository" "minecraft" {
  name                 = "${var.project_name}-server"
  image_tag_mutability = "MUTABLE"
  force_delete         = true
}

resource "aws_efs_file_system" "world" {
  creation_token = "${var.project_name}-world"
  encrypted      = true
}

resource "aws_efs_mount_target" "world" {
  for_each        = toset(data.aws_subnets.default.ids)
  file_system_id  = aws_efs_file_system.world.id
  subnet_id       = each.value
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_access_point" "world" {
  file_system_id = aws_efs_file_system.world.id

  root_directory {
    path = "/minecraft"
    creation_info {
      owner_uid   = 0
      owner_gid   = 0
      permissions = "0777"
    }
  }
}
