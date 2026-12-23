# Network endpoint group that allows a connection directly between from the
# load balancer to the cloud run service
resource "google_compute_region_network_endpoint_group" "cloudrun_neg" {
  name                  = "cloudrun-neg"
  region                = var.region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service = var.cloudrun_name
  }
}

resource "google_compute_backend_service" "cloudrun" {
  name                  = "cloudrun-backend-service"
  load_balancing_scheme = "EXTERNAL"
  protocol              = "HTTP"

  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_neg.id
  }
}

resource "google_compute_url_map" "url_map" {
  name            = "url-map"
  default_service = google_compute_backend_service.cloudrun.id
}

resource "google_compute_global_address" "lb_ip" {
  name = "lb-ip"
}

data "google_dns_managed_zone" "existing" {
  name = var.dns_zone_name
}

resource "google_dns_record_set" "load_balancer" {
  managed_zone = data.google_dns_managed_zone.existing.name
  name         = "${var.domain_name}."
  type         = "A"
  ttl          = 300
  rrdatas      = [google_compute_global_address.lb_ip.address]
}

# HTTPS Setup
resource "google_compute_managed_ssl_certificate" "ssl_cert" {
  name = "ssl-cert"
  managed {
    domains = [var.domain_name]
  }

  depends_on = [google_dns_record_set.load_balancer]
}
resource "google_compute_target_https_proxy" "https_proxy" {
  name             = "https-proxy"
  url_map          = google_compute_url_map.url_map.id
  ssl_certificates = [google_compute_managed_ssl_certificate.ssl_cert.id]
}
resource "google_compute_global_forwarding_rule" "https_rule" {
  name       = "https-forwarding-rule"
  ip_address = google_compute_global_address.lb_ip.address
  target     = google_compute_target_https_proxy.https_proxy.id
  port_range = "443"
}

# HTTP Redirect
resource "google_compute_url_map" "http_redirect" {
  name = "http-redirect"

  default_url_redirect {
    https_redirect = true
    strip_query    = false
  }
}
resource "google_compute_target_http_proxy" "http_proxy_redirect" {
  name    = "http-proxy-redirect"
  url_map = google_compute_url_map.http_redirect.id
}
resource "google_compute_global_forwarding_rule" "http_rule" {
  name       = "http-forwarding-rule"
  ip_address = google_compute_global_address.lb_ip.address
  target     = google_compute_target_http_proxy.http_proxy_redirect.id
  port_range = "80"
}