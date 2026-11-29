moved {
  from = aws_route53_record.site_ipv4
  to   = aws_route53_record.site_ipv4["tkmm.gg"]
}

moved {
  from = aws_route53_record.site_ipv6
  to   = aws_route53_record.site_ipv6["tkmm.gg"]
}

import {
  to = aws_s3_bucket.legacy
  id = "tkmm-gg-154086025418"
}

import {
  to = aws_s3_bucket_public_access_block.legacy
  id = "tkmm-gg-154086025418"
}

import {
  to = aws_s3_bucket_policy.legacy
  id = "tkmm-gg-154086025418"
}

import {
  to = aws_s3_bucket.site
  id = "tkam-gg-154086025418"
}

import {
  to = aws_s3_bucket_public_access_block.site
  id = "tkam-gg-154086025418"
}

import {
  to = aws_s3_bucket_policy.site
  id = "tkam-gg-154086025418"
}

import {
  to = aws_cloudfront_origin_access_control.site
  id = "E1PML0G1G1BTH7"
}

import {
  to = aws_cloudfront_function.rewrite
  id = "teekay-index-rewrite"
}

import {
  to = aws_cloudfront_distribution.site
  id = "E244AWAINL1WEC"
}

import {
  to = aws_acm_certificate.site
  id = "arn:aws:acm:${data.aws_region.current.name}:154086025418:certificate/c40370b0-d3ec-4a83-97e2-e3b4a2393877"
}

import {
  to = aws_acm_certificate_validation.site
  id = "arn:aws:acm:${data.aws_region.current.name}:154086025418:certificate/c40370b0-d3ec-4a83-97e2-e3b4a2393877"
}

import {
  to = aws_route53_record.cert["tkmm.gg"]
  id = "Z07684061Y1614B6FDOO2__32174bbaba7b9442eaf57ccc04c99715.tkmm.gg_CNAME"
}

import {
  to = aws_route53_record.cert["tkam.gg"]
  id = "Z047262413UX8JP81FAXA__41d97ff389012ce91ba498d92baf4db6.tkam.gg_CNAME"
}

import {
  to = aws_route53_record.site_ipv4["tkmm.gg"]
  id = "Z07684061Y1614B6FDOO2_tkmm.gg_A"
}

import {
  to = aws_route53_record.site_ipv6["tkmm.gg"]
  id = "Z07684061Y1614B6FDOO2_tkmm.gg_AAAA"
}

import {
  to = aws_route53_record.site_ipv4["tkam.gg"]
  id = "Z047262413UX8JP81FAXA_tkam.gg_A"
}

import {
  to = aws_route53_record.site_ipv6["tkam.gg"]
  id = "Z047262413UX8JP81FAXA_tkam.gg_AAAA"
}
