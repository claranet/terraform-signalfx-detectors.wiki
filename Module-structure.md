* common (terraform, module)
  - one module per source: import each fragment depending on situation and constraints
  - one heartbeat per module: healthcheck of a service
  - variables (redirect to templating ?)
    + not for required vars (notifications, environment)

* module
  - variables
  - readme
  - tagging convention
  - how to collect
  - sample config to adapt depending of situation (i.e. discovery rule)

## Cutout

Split your detectors into as much different modules as it could 
exist different predictable situations.

Having big modules with lot of detectors is not a problem itself 
but it increase the risk to not meet requirements.
Proposing atomic module will allow users to pick up only what they 
want without to disable some detectors.

Some examples:
* there is a `common` kubernetes module which should work in any 
cases. The `volume` detectors should be useful for everybody but 
has its own module while it requires additional agent configuration.
Every other `kubernetes` modules depend on the situation like
`ingress-nginx` useful only if Nginx Ingress Controller is used.
* GCP `cloud-sql` module is broken down into `common` (for all 
cloudsql instances) and engine specific module (for MySQL, 
PostgreSQL) and `failover` because it will raise false alert if 
deployed on master.

### Common files

TODO (variables, versions, modules

### Specifc files

TODO
