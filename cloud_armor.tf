# Cloud Armor WAF security policy attached to the load balancer backend
# Provides DDoS protection and OWASP rule enforcement for PHI-handling endpoints
resource "google_compute_security_policy" "app" {
  name        = "medical-imaging-security-policy"
  description = "WAF policy for the medical imaging portal — enforces OWASP Top 10 rules and rate limits"

  # OWASP Top 10 — SQL injection protection
  rule {
    action   = "deny(403)"
    priority = 1000
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('sqli-v33-stable')"
      }
    }
    description = "Block SQL injection attempts"
  }

  # OWASP Top 10 — XSS protection
  rule {
    action   = "deny(403)"
    priority = 1001
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('xss-v33-stable')"
      }
    }
    description = "Block cross-site scripting attempts"
  }

  # Rate limiting — prevent brute-force and credential stuffing against auth endpoints
  # Threshold: 100 requests per minute per IP before throttling
  rule {
    action   = "throttle"
    priority = 2000
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Rate limit all inbound traffic to 100 req/min per IP"

    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      rate_limit_threshold {
        count        = 100
        interval_sec = 60
      }
    }
  }

  # Default allow rule (lowest priority — everything not matched above is permitted)
  rule {
    action   = "allow"
    priority = 2147483647
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Default allow"
  }
}
