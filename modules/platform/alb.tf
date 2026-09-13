locals {
  name_prefix = "${var.service_name}-${var.env}"

  # 実体リソースを持つ環境の名前。xl 系はここが自分と違う。
  platform_prefix = "${var.service_name}-${var.platform_env}"
}

resource "aws_lb" "main" {
  name               = "${local.name_prefix}-alb"
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [var.alb_security_group_id]

  tags = {
    Name = "${local.name_prefix}-alb"
  }
}

resource "aws_lb_target_group" "backend_blue" {
  name        = "${local.name_prefix}-backend-blue"
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
    matcher             = "200"
  }
}

# Blue/Green デプロイ用に、待機側のターゲットグループも先に作っておく
resource "aws_lb_target_group" "backend_green" {
  name        = "${local.name_prefix}-backend-green"
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    interval            = 30
    matcher             = "200"
  }
}

resource "aws_lb_listener" "backend" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend_blue.arn
  }

  # NOTE: デプロイのたびに CodeDeploy が転送先を blue/green で入れ替えるため、
  #       Terraform 側では転送先の差分を見ない。
  lifecycle {
    ignore_changes = [default_action]
  }
}
