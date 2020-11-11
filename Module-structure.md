### Content

#### Detectors

#### Variables

common variables and specific ones

#### Locals

#### Documentation

auto generated readme + config
how to collect (only agent) + sample config depending of situation (i.e. discovery rule)

#### Modules

tagging convention / default filtering

#### Version

terraform requirements

### Source

We try to keep module atomic, easy to use and which address 
common scenarios. This is why we limit the module to depend 
on only one source of data.

If you want to monitor a service which could depend of 
multiple different [agent 
monitors](https://docs.signalfx.com/en/latest/integrations/agent/monitors/_monitor-config.html#monitor-list) 
for example we recommend to cut it into separate module.

This will also ease to defined an heartbeat detector per 
module depending on its single source of data.

### Cutout

Split your detectors into as much different modules as it could 
exist different predictable situations.

Having big modules with lot of detectors is not a problem itself 
but it increases the risk to miss of flexibility.
Proposing atomic module will allow users to pick up only what 
they want without to disable some detectors.

#### Examples

* There is a `common` Kubernetes module which should work in any 
case (at least if the agent is deployed with the official [Helm 
chart](https://github.com/signalfx/signalfx-agent/blob/master/deployments/k8s/helm/). 
The `volume` detectors should also be useful for everybody but 
has its own separated module while it requires non default 
agent configuration which could not be done everywhere.
Finally, there are other modules fully specific to the situation. 
For example, `ingress-nginx` makes sens only if Nginx Ingress 
Controller is deployed in the Kubernetes cluster.

* The GCP `cloud-sql` monitoring is broken down into a `common` 
module which works for every cases and engine specific module 
(for MySQL or PostgreSQL) only relevant depending on the engine 
used. There is also a separate module `failover` because it 
requires to explicitly filter in failover (it will raise false 
alert if applied on master instances).

### Heartbeat

In general we define one [Heartbeat 
detector](https://docs.signalfx.com/en/latest/detect-alert/alert-condition-reference/heartbeat-check.html) 
per module. 

This allows to simulate, from a generic way and without any 
complex dependency or specific custom script, an health-check 
for the monitored service.

You can see this as an alternative of a Nagios status check or 
a [Datadog service 
check](https://docs.datadoghq.com/developers/service_checks/).

This is a good practice we set to be alerted when monitoring 
is broken and metrics are no longer collected. For example, 
after a configuration change mistake in the agent.

Be careful, heartbeat is not always relevant especially 
for inherently highly volatile resources which could stop 
to report "normally". For cloud IAAS instances (AWS EC2,
GCP GCE, Azure VM) we add filters to every heartbeat 
detectors to prevent alerts coming from downscaled 
instances in cloud environment.

Also, you need to choose smartly the dimensions used for 
its aggregation because every "group" stopping to report 
data point will raise alert.

Finally, we try to use a maximum of one heartbeat per 
module. While each module should has only one source of 
data, it is not useful to create more of them else this 
will lead to duplicated alerts when service is down.

#### Examples

For [Apache](https://httpd.apache.org/), the [Datadog service 
check](https://docs.datadoghq.com/integrations/apache/?tab=host#service-checks) 
is `apache.can_connect` which:

> Returns `CRITICAL` if the Agent cannot connect to the 
configured `apache_status_url`, otherwise returns OK

Behind the scene, this is a simple check done just before 
to collect the metrics, you can [check this 
yourself](https://github.com/DataDog/integrations-core/blob/master/apache/datadog_checks/apache/apache.py#L71) 
given that the code of integrations is opensource.

As you can, see if "status url" responds you will get an 
`OK` AND every metrics collected after, else a `CRITICAL` 
without any metrics.

On SignalFx there is no equivalent of "service check" 
because this is a metric focused monitoring tool exactly 
as [Prometheus](https://prometheus.io/) which only 
supports numerical data.

Nevertheless, Apache metrics are collected from the 
exact same way connecting to the Apache status url so:

* If metrics are received, the monitor can connect.
* If metrics do not come, the monitor can connect.

Using an heartbeat to check data points arrival does 
basically the same as the Datadog service check.

However, heartbeat do not always make sens. For 
example, check if every single serverless function 
or container still send metrics would be absurd 
because disappearing is something "normal" for 
this kind of dynamic resources.

About dimension to pick for aggregation, it could 
depends on the granularity of each metric. For 
example, postgresql monitor collect set of metrics 
for each database. In general, we do not want to 
be alerted when a database is dropped but only 
when the server does not respond anymore.
