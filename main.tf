resource "aws_s3_bucket" "mybucket" {
  bucket = var.bucket-name
  tags = {
    Name        = var.bucket-name
    Environment = var.Environment
  }
}
resource "aws_s3_bucket_public_access_block" "mybucket" {
  bucket = aws_s3_bucket.mybucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets   = true
}
resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "my-oac"
  description                       = "Example Policy"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}


resource "aws_s3_bucket_policy" "allow_access_from_cloudfront" {
  bucket = aws_s3_bucket.mybucket.id
  policy = data.aws_iam_policy_document.allow_cloudfront_access.json
   
}

data "aws_iam_policy_document" "allow_cloudfront_access" {
 
  statement {
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = [
      "s3:GetObject",
     
    ]

    resources = [
   
      "${aws_s3_bucket.mybucket.arn}/*",
    ]
    
  }
}
resource "aws_s3_object" "object" {
  bucket = aws_s3_bucket.mybucket.id
  key    = "index.html"
  source = "${path.module}/website/index.html"
  etag = filemd5("${path.module}/website/index.html")
}

resource "aws_cloudfront_distribution" "s3_distribution" {
  depends_on = [ aws_s3_bucket_policy.allow_access_from_cloudfront ]
  origin {
    domain_name              = aws_s3_bucket.mybucket.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
    origin_id                = local.origin_id
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "Some comment"
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = [ "GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = local.origin_id

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }
  price_class = "PriceClass_200"

  restrictions {
    geo_restriction {
      restriction_type = "none"
      
    }
  }
  viewer_certificate {
    cloudfront_default_certificate = true
  }
}




