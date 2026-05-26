locals {
  execution_role_arn = var.create_iam_roles ? aws_iam_role.execution[0].arn : "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.existing_role_name}"
  task_role_arn      = var.create_iam_roles ? aws_iam_role.task[0].arn : "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.existing_role_name}"
  image_uri          = "${aws_ecr_repository.minecraft.repository_url}:${var.image_tag}"
}

resource "aws_ecs_cluster" "minecraft" {
  name = var.project_name
}

resource "aws_cloudwatch_log_group" "minecraft" {
  name              = "/ecs/${var.project_name}"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "minecraft" {
  family                   = var.project_name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = local.execution_role_arn
  task_role_arn            = local.task_role_arn

  volume {
    name = "world"
    efs_volume_configuration {
      file_system_id     = aws_efs_file_system.world.id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = aws_efs_access_point.world.id
        iam             = "DISABLED"
      }
    }
  }

  container_definitions = jsonencode([
    {
      name        = "minecraft"
      image       = local.image_uri
      essential   = true
      stopTimeout = var.stop_timeout_seconds
      portMappings = [
        {
          containerPort = var.server_port
          hostPort      = var.server_port
          protocol      = "tcp"
        }
      ]
      environment = [
        { name = "EULA", value = "true" },
        { name = "JVM_OPTS", value = "-Xms1G -Xmx4G" }
      ]
      mountPoints = [
        {
          sourceVolume  = "world"
          containerPath = "/data"
          readOnly      = false
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.minecraft.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "minecraft"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "minecraft" {
  name            = var.project_name
  cluster         = aws_ecs_cluster.minecraft.id
  task_definition = aws_ecs_task_definition.minecraft.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    security_groups  = [aws_security_group.minecraft.id]
    assign_public_ip = true
  }

  depends_on = [aws_efs_mount_target.world]
}
