## Content

Every modules belongs to the `/modules` root directory and provide a similar content. 

### TLDR

```
.
├── common
│   ├── filter-tags
│   │   ├── locals.tf
│   │   ├── outputs.tf
│   │   ├── README.md
│   │   └── variables.tf
│   ├── locals.tf
│   ├── modules.tf
│   ├── variables.tf
│   └── versions.tf
└── modules
    └── [mymodule]
        ├── common-locals.tf -> ../../common/locals.tf
        ├── common-modules.tf -> ../../common/modules.tf
        ├── common-variables.tf -> ../../common/variables.tf
        ├── common-versions.tf -> ../../common/versions.tf
        ├── detectors-[mymodule].tf
        ├── locals.tf
        ├── outputs.tf
        ├── README.md
        └── variables.tf
```

The `common-` prefixed files provide common content to every modules.
Other files are specifically written or generated for each module.

### Detectors

The detectors and their alerting rules are written in a `./*-detectors.tf` file defining 
[Terraform detector 
resource](https://registry.terraform.io/providers/splunk-terraform/signalfx/latest/docs/resources/detector) 
from the [Terraform SignalFx 
provider](https://registry.terraform.io/providers/splunk-terraform/signalfx/latest/docs).

The code leverages Terraform 
[funtions](https://www.terraform.io/docs/configuration/functions.html), 
[expressions](https://www.terraform.io/docs/configuration/expressions.html)
and 
[SignalFlow](https://docs.signalfx.com/en/latest/getting-started/concepts/analytics-signalflow.html) 
capabilities to make the detectors customizable thanks to inputs variables from the user 
(or their default value when not defined by the user).

Detectors must follow our [Templating](Templating) model which is based on all these notions.

### Variables

[Variables](Variables) allow user to adapt the configuration of detectors to suit their own 
requirements and needs. They are all [Terraform 
variables](https://www.terraform.io/docs/configuration/variables.html).

By convention, their name use underscore `_` as separator when applicable.

#### Common global

There are global variables common to every modules and make the experience repeatable 
and homogeneous through multiple deployments.

They are defined in the local `./common-variables.tf` file which is a symlink to the 
`/common/variables.tf` file.

These variables impact the entire module changing every detectors inside.

This is the case of [notifications](Variables#notifications) or 
[environment](Variables#environment) variables which are, in general, 
the only required variables to use a module. They define very opinionated way to 
configure SignalFx detectors [spitting deployment per environment](Tagging-convention) 
and [defining notifications recipients per severity basis](Notifications-binding).

#### Common per detector

There are also variables common to every modules but with a scope limited to one 
detector inside its module (or one if its rule). They are defined in a local 
`./variables.tf` file in the module.

The name of these variables is always prefixed by the detector `id` which is a "short and 
canonical name" of the detector and optionally suffixed by `severity` when apply to 
specific rule of the detector.

Some variables like [aggregation_function](Variables#aggregation_function) or 
[transformation_function](Variables#aggregation_function) are 
obviously related to one detector only (and not to the entire module).

But some others could be a "replica" of an existing global common variable and will be 
used to override the defined global behavior by a different one specific to one detector 
or one of its rule.

This is the case of `disabled` feature:
- the `detectors_disabled` global variable allows to disable every alerting rules of every 
detectors in the module. It is set to `false` by default obviously.
- the `[id]_disabled` per detector variable allows to disable every rules of one detector.
In general, it is `false` by default but it could be `true` for a detector not enough 
generic to be usable in "when desired" only.
- the `[id]_disabled_[severity]` per detector variable allows to disable one rule of one 
detector.

#### Specific

It could exist some variables very specific to one or a subset of modules. They could 
be global or per detector basis and should be explained in the module readme.

They will be defined in a local `./variables.tf` file in the module.

### Locals

Terraform [locals](https://www.terraform.io/docs/configuration/locals.html) are 
powerful because they allow to use all terraform capabilities that variables do 
not support.

#### Common

Locals are often used to "share" repetitive code over modules without to have to deal 
with the complexity of a full submodule (which help to keep the structure as flat as 
possible as recommended by HashiCorp).

These locals are defined in the `./common-locals.tf` file which is a symlink to 
`/common/locals.tf` file.

For example, the default filtering on virtual machine state for heartbeat detectors is 
defined here.

#### Specific

As for variables it is possible to define locals specific to one module into 
local `./local.tf` file.

For example, the `usage` module defines a local for `aggregation_function` which make 
the module usable for parent or child org thanks to the `is_parent` flag variable.

### Outputs

Each module provides an output of every entire detectors resources defined inside.
This is a list of Terraform 
[outputs](https://www.terraform.io/docs/configuration/outputs.html) defined in 
the `./outputs.tf` file which must be generated.

### Documentation

Every modules should have its own documentation to help the user to use it and 
especially inform of any specificities to know compared to other modules.

The local `README.md` file is generated thanks to Jinja Generator and its corresponding 
configuration file `readme.yaml`.

It should contains:
- a short how to use
- a list of available detectors
- the source of metrics it depends to (like theintegration)
- a sample configuration example for collection if applicable (like an agent monitor)
- Free notes on useful information about detectors behaviors or recommendations for 
configuration (like discovery rules in containerized environment).

### Sub-modules

Some sub-modules could be used through [module 
composition](https://www.terraform.io/docs/modules/composition.html) by a 
module of detectors to extend its features.

Either if it is a common or a specific, they will be defined respectively in 
`common-modules.tf` (a symlink to `/common/modules.tf`) or in the local 
`./modules.tf` file.

For example, the default filtering in modules is defined from an output of the 
`filter-tags` common module and often leverages the our 
[Tagging convention](Tagging-convention) to work.

### Version

Terraform [requirements and versions 
constraints](https://www.terraform.io/docs/configuration/version-constraints.html) 
are defined in the `common-versions.tf` which is, again, a symlink to 
`/common/versions.tf`.

For now, this is the same for every modules but specific versions constraint could be 
also defined per module in a local `./versions.tf` file.

## Source

We try to keep module atomic, easy to use and which address common scenarios. This is 
why we limit the modules to depend each one of only one source of metrics.

If you want to monitor a service which could depend on multiple different sources like [agent 
monitors](https://docs.signalfx.com/en/latest/integrations/agent/monitors/_monitor-config.html#monitor-list) 
we recommend to cut it into separate module.

This will also ease to define one heartbeat detector per module to check the health of 
its related source of metrics.

## Cutout

Split your detectors into as much different modules as it could exist different 
predictable situations.

Having big modules with lot of detectors is not a problem itself but it increases the 
risk to miss of flexibility. Proposing atomic module will allow users to pick up only what 
they want without to disable some detectors.

### Examples

* There is a `common` Kubernetes module which should work in any case (at least if the 
agent is deployed with the official [Helm 
chart](https://github.com/signalfx/signalfx-agent/blob/master/deployments/k8s/helm/). 
The `volume` detectors should also be useful for everybody but has its own separated 
module while it requires non default agent configuration which could not be done 
everywhere. Finally, there are other modules fully specific to the situation. For 
example, `ingress-nginx` makes sens only if Nginx Ingress Controller is deployed in 
the Kubernetes cluster.

* The GCP `cloud-sql` monitoring is broken down into a `common` module which works 
for every cases and engine specific module (for MySQL or PostgreSQL) only relevant 
depending on the engine used. There is also a separate module `failover` because it 
requires to explicitly filter in failover (it will raise false alert if applied on 
master instances).

## Heartbeat

In general we define one [Heartbeat 
detector](https://docs.signalfx.com/en/latest/detect-alert/alert-condition-reference/heartbeat-check.html) 
per module. 

This allows to simulate, from a generic way and without any complex dependency or 
specific custom script, an health-check for the monitored service.

You can see this as an alternative of a Nagios status check or a [Datadog service 
check](https://docs.datadoghq.com/developers/service_checks/).

This is a good practice we set to be alerted when monitoring is broken and metrics 
are no longer collected. For example, after a configuration change mistake in the 
agent.

Be careful, heartbeat is not always relevant especially for inherently highly 
volatile resources which could stop to report "normally". For cloud IAAS instances 
(AWS EC2, GCP GCE, Azure VM) we add filters by default to every heartbeat 
detectors to prevent alerts coming from downscaled instances in cloud environment.

Also, you need to choose smartly the dimensions used for its aggregation because 
every "group" stopping to report data point will raise alert.

Finally, we try to use a maximum of one heartbeat per module. While each module 
should has only one source of metrics, it is not useful to create more of them else 
this will lead to duplicated alerts when source is down.

### Examples

For [Apache](https://httpd.apache.org/), the [Datadog service 
check](https://docs.datadoghq.com/integrations/apache/?tab=host#service-checks) 
is `apache.can_connect` which:

> Returns `CRITICAL` if the Agent cannot connect to the configured 
`apache_status_url`, otherwise returns OK

Behind the scene, this is a simple check done just before to collect the metrics, 
you can [check this 
yourself](https://github.com/DataDog/integrations-core/blob/master/apache/datadog_checks/apache/apache.py#L71) 
given that the code of integrations is opensource.

As you can, see if "status url" responds you will get an `OK` AND every metrics 
collected after, else a `CRITICAL` without any metrics.

On SignalFx there is no equivalent of "service check" because this is a metric 
focused monitoring tool exactly as [Prometheus](https://prometheus.io/) which 
only supports numerical data.

Nevertheless, Apache metrics are collected from the exact same way connecting 
to the Apache status url so:

* If metrics are received, the monitor can connect (`OK`)
* If metrics do not come, the monitor cannot connect (`CRITICAL`)

Using an heartbeat to check data points arrival does basically the same as the 
Datadog service check.

However, heartbeat do not always make sens. For example, check if every single 
serverless function or container still send metrics would be absurd because 
disappearing is something "normal" for this kind of dynamic infrastucture.

About dimension to pick for aggregation, it could depends on the granularity of 
each metric. For example, postgresql monitor collect set of metrics for each 
database. In general, we do not want to be alerted when a database is dropped but only 
when the server does not respond anymore.

In this case, the only possibility is to set aggregation to "above" dimensions 
do not use the too "low"/granular dimension.
