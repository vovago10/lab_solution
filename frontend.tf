# 1. Бакет для статичних файлів (HTML, JS, CSS)
resource "aws_s3_bucket" "frontend" {
  # Додав випадкові цифри в кінець, наприклад "-2026-v1" або щось своє
  bucket        = "${module.base_label.id}-frontend-assets-2026-v1" 
  force_destroy = true
}

# 2. Налаштування доступу (OAC) — щоб тільки CloudFront міг читати з бакета
resource "aws_cloudfront_origin_access_control" "default" {
  name                              = "${module.base_label.id}-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# 3. CloudFront Distribution
resource "aws_cloudfront_distribution" "s3_distribution" {
  origin {
    domain_name              = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.default.id
    origin_id                = "S3Origin"
  }

  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"

  # Налаштування кешування та протоколів
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3Origin"

    forwarded_values {
      query_string = false
      cookies { forward = "none" }
    }

    viewer_protocol_policy = "redirect-to-https"
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  # Для React-роутингу: щоб при оновленні сторінки не було 403 помилки
  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
  }
}

# Політика бакета, яка дозволяє CloudFront читати файли
resource "aws_s3_bucket_policy" "frontend_policy" {
  bucket = aws_s3_bucket.frontend.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "s3:GetObject"
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.s3_distribution.arn
          }
        }
      }
    ]
  })
}

output "frontend_url" {
  value = aws_cloudfront_distribution.s3_distribution.domain_name
}