terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
  }
  cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
   }

  required_version = ">= 1.5.0"
}


provider "aws" {
  region = "us-east-1" # N.Virginia
}


provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# 1. Create S3 bucket
resource "aws_s3_bucket" "static_site" {
 
  bucket        = "www.rohitswebapp.store"
  force_destroy = true
}

# 2. Allow bucket to be used as a static website
resource "aws_s3_bucket_website_configuration" "static_site" {
  bucket = aws_s3_bucket.static_site.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# 3. Ownership & public access controls (required by modern S3)
resource "aws_s3_bucket_ownership_controls" "static_site" {
  bucket = aws_s3_bucket.static_site.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "static_site" {
  bucket = aws_s3_bucket.static_site.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 4. Make the bucket content publicly readable (for now)
data "aws_iam_policy_document" "static_site_public_read" {
  statement {
    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.static_site.arn}/*"
    ]
  }
}

resource "aws_s3_bucket_policy" "static_site" {
  bucket = aws_s3_bucket.static_site.id
  policy = data.aws_iam_policy_document.static_site_public_read.json
}

# 5. Upload all website Files Automatically
resource "aws_s3_object" "website_files" {
  for_each = fileset("${path.module}/site", "**")

  bucket = aws_s3_bucket.static_site.id
  key    = each.value
  source = "${path.module}/site/${each.value}"
  

  content_type = (
    endswith(each.value, ".html") || endswith(each.value, ".htm") ? "text/html" :
    endswith(each.value, ".css")                                  ? "text/css" :
    endswith(each.value, ".js")                                   ? "application/javascript" :
    endswith(each.value, ".png")                                  ? "image/png" :
    endswith(each.value, ".jpg") || endswith(each.value, ".jpeg") ? "image/jpeg" :
    endswith(each.value, ".svg")                                  ? "image/svg+xml" :
    endswith(each.value, ".ico")                                  ? "image/x-icon" :
    null
  )
}

# 6. Output the website URL
output "s3_website_endpoint" {
  value       = aws_s3_bucket_website_configuration.static_site.website_endpoint
  description = "Public URL of the S3 static website"
}

resource "cloudflare_record" "www" {
  zone_id = var.cloudflare_zone_id
  name    = "www"
  type    = "CNAME"
  content   = aws_s3_bucket_website_configuration.static_site.website_endpoint
  proxied = true
}

output "site_url" {
  value       = "https://www.${var.cloudflare_domain}"
  description = "Public Cloudflare URL"
}
