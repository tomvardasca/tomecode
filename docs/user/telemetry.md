# Product usage data and diagnostics

Tomecode locks product analytics off. Saved choices, environment variables and managed settings cannot enable them. The client omits analytics identifiers from connection requests. The mobile build disables automatic crash reporting and performance tracing.

## Environment variables and managed policies

The server reports the telemetry level as **Off** under a fixed build policy. A saved preference may still exist in the settings file.

## Export diagnostics to your own OpenTelemetry receiver

Tomecode disables OpenTelemetry export, including endpoints supplied through settings and environment variables. Local logs and diagnostics remain available for troubleshooting.

## Agent feedback

The product telemetry channel does not deliver feedback. Review any logs you share manually.

## Agent activity for mobile notifications

**Settings → Sharing & access → Publish agent activity** sends project and thread titles, model names, and turn status to the Tome Connect relay for [mobile notifications and live activities](./mobile-notifications.md). This is not telemetry, and the telemetry level does not change it. Turn it off on the host if you don't want it.
