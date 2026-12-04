environment = "prod"

# Keep one replica warm so customers never wait for a cold start.
backend_min_replicas  = 1
backend_max_replicas  = 3
frontend_min_replicas = 1
frontend_max_replicas = 3
