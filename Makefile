# Lightdash content (charts, dashboards) <-> lightdash/, dev by default.
#   export LIGHTDASH_API_KEY=<personal access token>   (Lightdash: Settings > Personal access tokens)
#   make download      # Lightdash -> lightdash/
#   make upload        # lightdash/ -> Lightdash (normally done by the CD)
# Set GCP_PROJECT_ID and LIGHTDASH_URL (e.g. in .envrc); no real values are committed.
# The IAP ID token is generated on each run (impersonates the CI/CD service account, dev only).

GCP_PROJECT_ID ?=
SERVICE_ACCOUNT_GH ?= pbk-dash-gh@$(GCP_PROJECT_ID).iam.gserviceaccount.com
LIGHTDASH_URL ?=
LIGHTDASH_PROJECT_UUID ?= b9765175-e797-4ea0-a30d-beec92746a79
LIGHTDASH_CLI ?= npx --yes @lightdash/cli@3.237.0

IAP_CLIENT_ID = $(shell gcloud secrets versions access latest --secret=lightdash-iap-client-id --project=$(GCP_PROJECT_ID))
IAP_TOKEN = $(shell gcloud auth print-identity-token --impersonate-service-account=$(SERVICE_ACCOUNT_GH) --audiences=$(IAP_CLIENT_ID) --include-email)

.PHONY: guard
guard:
	@test -n "$(GCP_PROJECT_ID)" || (echo "GCP_PROJECT_ID not set" && exit 1)
	@test -n "$(LIGHTDASH_URL)" || (echo "LIGHTDASH_URL not set" && exit 1)
	@test -n "$(LIGHTDASH_API_KEY)" || (echo "LIGHTDASH_API_KEY not set" && exit 1)

.PHONY: download
download: guard
	@LIGHTDASH_URL=$(LIGHTDASH_URL) LIGHTDASH_PROXY_AUTHORIZATION="Bearer $(IAP_TOKEN)" \
		$(LIGHTDASH_CLI) download --path lightdash --project $(LIGHTDASH_PROJECT_UUID)

.PHONY: upload
upload: guard
	@LIGHTDASH_URL=$(LIGHTDASH_URL) LIGHTDASH_PROXY_AUTHORIZATION="Bearer $(IAP_TOKEN)" \
		$(LIGHTDASH_CLI) upload --path lightdash --project $(LIGHTDASH_PROJECT_UUID)
