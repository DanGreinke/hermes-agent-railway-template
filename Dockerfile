FROM nousresearch/hermes-agent:v1.0.1@sha256:46cb0bc70cdcbacd875b6594c28bc57c71b802fb8858742f2661cdc2405268d2

# Upstream never bumps hermes_cli.__release_date__ (NousResearch/hermes-agent#148353), so the
# banner and `hermes --version` show 2026.9.24. Stamp the pinned release's date; the build fails
# if the image is not HERMES_VERSION, so update both together with the FROM pin.
ARG HERMES_VERSION=1.0.1
ARG HERMES_RELEASE_DATE=2026.12.10
RUN grep -q "\"baseVersion\": \"${HERMES_VERSION}\"" /opt/hermes/install-stamp.json || \
        { echo "Image is not Hermes v${HERMES_VERSION}; update HERMES_VERSION and HERMES_RELEASE_DATE" >&2; exit 1; } && \
    sed -i "s/^__release_date__ = \".*\"$/__release_date__ = \"${HERMES_RELEASE_DATE}\"/" /opt/hermes/hermes_cli/__init__.py && \
    grep -qx "__release_date__ = \"${HERMES_RELEASE_DATE}\"" /opt/hermes/hermes_cli/__init__.py && \
    /opt/hermes/.venv/bin/python -m py_compile /opt/hermes/hermes_cli/__init__.py

COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/hermes-railway-entrypoint

ENV HERMES_HOME=/data/.hermes \
    HERMES_WRITE_SAFE_ROOT=/data/.hermes \
    HERMES_LAZY_INSTALL_TARGET=/data/.hermes/lazy-packages \
    HERMES_DASHBOARD=1 \
    HERMES_DASHBOARD_HOST=0.0.0.0 \
    HERMES_GATEWAY_BOOTSTRAP_STATE=running

ENTRYPOINT ["/usr/local/bin/hermes-railway-entrypoint"]
CMD ["gateway", "run"]
