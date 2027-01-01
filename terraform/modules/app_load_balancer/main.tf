# Serverless network endpoint group and backend
resource "google_compute_region_network_endpoint_group" "cloudrun_neg" {
  project               = var.project_id
  name                  = "${var.name_prefix}-cloudrun-neg"
  region                = var.region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service = var.cloudrun_name
  }
}

resource "google_compute_backend_service" "cloudrun" {
  project               = var.project_id
  name                  = "${var.name_prefix}-cloudrun-backend-service"
  load_balancing_scheme = "EXTERNAL"
  protocol              = "HTTP"

  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_neg.id
  }
}

# Global address and DNS
resource "google_compute_global_address" "lb_ip" {
  project = var.project_id
  name    = "${var.name_prefix}-lb-ip"
}

data "google_dns_managed_zone" "existing" {
  project = var.project_id
  name    = var.dns_zone_name
}

resource "google_dns_record_set" "load_balancer" {
  project      = var.project_id
  managed_zone = data.google_dns_managed_zone.existing.name
  name         = "${var.domain_name}."
  type         = "A"
  ttl          = 300
  rrdatas      = [google_compute_global_address.lb_ip.address]
}

# HTTPS routing
resource "google_compute_url_map" "url_map" {
  project         = var.project_id
  name            = "${var.name_prefix}-url-map"
  default_service = google_compute_backend_service.cloudrun.id
}

resource "google_compute_managed_ssl_certificate" "ssl_cert" {
  project = var.project_id
  name    = "${var.name_prefix}-ssl-cert"

  managed {
    domains = [var.domain_name]
  }

  depends_on = [google_dns_record_set.load_balancer]
}

resource "google_compute_target_https_proxy" "https_proxy" {
  project          = var.project_id
  name             = "${var.name_prefix}-https-proxy"
  url_map          = google_compute_url_map.url_map.id
  ssl_certificates = [google_compute_managed_ssl_certificate.ssl_cert.id]
}

resource "google_compute_global_forwarding_rule" "https_rule" {
  project    = var.project_id
  name       = "${var.name_prefix}-https-forwarding-rule"
  ip_address = google_compute_global_address.lb_ip.address
  target     = google_compute_target_https_proxy.https_proxy.id
  port_range = "443"
}

# HTTP-to-HTTPS redirect
resource "google_compute_url_map" "http_redirect" {
  project = var.project_id
  name    = "${var.name_prefix}-http-redirect"

  default_url_redirect {
    https_redirect = true
    strip_query    = false
  }
}

resource "google_compute_target_http_proxy" "http_proxy_redirect" {
  project = var.project_id
  name    = "${var.name_prefix}-http-proxy-redirect"
  url_map = google_compute_url_map.http_redirect.id
}

resource "google_compute_global_forwarding_rule" "http_rule" {
  project    = var.project_id
  name       = "${var.name_prefix}-http-forwarding-rule"
  ip_address = google_compute_global_address.lb_ip.address
  target     = google_compute_target_http_proxy.http_proxy_redirect.id
  port_range = "80"
}