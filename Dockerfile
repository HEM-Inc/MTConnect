#!/bin/sh
### Latest Approved MTConnect Instute Agent Instance

# ---- MTConnect Agent Instance ----
FROM mtconnect/agent:2.8.0.7 AS mtc_agent

USER agent
COPY --chown=agent:agent ./styles/ /mtconnect/data/styles

VOLUME ["/mtconnect/config", "/mtconnect/log", "/mtconnect/data"]
ENTRYPOINT ["/usr/bin/mtcagent", "run", "/mtconnect/config/agent.cfg"]

### EOF
