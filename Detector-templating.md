Here are templating tips and rules used to create detectors.

## Variables

Providing variables is the key to allow user adapt the behavior to meet their requirement.

We can see the templating rules as a mechanism which defines the behavior of a detector 
depending on variables values which will change the underlying code (terraform or signalflow).

Check the full list of variables on wiki, most of them are used in templating below.

## Default values

Providing (or not) default values for variables could help (or force) users to configure 
properly his monitoring.

* define default value as recommendation for everybody when possible.
* do not define default value to make something specific obvious to user. For example, if 
it is not possible to advice a good generic threshold, so do not set it will ask to user to 
define their own adapted to his use case.
* if alerting rule is too dangerous or tricky to deploy it by default, it is possible to 
disable it by default to avoid to many false alerts and let advanced users to configure it 
even so.

---------------------------



* `*_threshold[_severity]` obviously give ability to change thresholds.
* `*_disabled[_severity]` make it possible to disable alerting rule(s).

### Filtering

The variables `filter_custom_includes` and `filter_custom_excludes` allow to change the 
filtering behavior on every detectors of the module. 

Empty they use the default tagging convention to make it possible to:

* identify and separate the environment (i.e. `env` or `aws_tag_env` ..) because if we should 
monitor same things for every environments we also often want to define different recipients 
for example.
* define and delimit the scope of alerting on specific resources (i.e. apply detectors only on 
resources tagged with `sfx_monitored:true` 
* both `env` and `sfx_monitored` represent the general convention but it default filtering could 
change per module for multiple factors. For example, GCP managed services labels are not synced 
as dimensions into SignalFx which make impossible to use `gcp_label_env` as we did for 
`aws_tag_env` and so we use the `project_id` dimension instead.

If one of these variables are defined so it will not use this default tagging convention and 
let the user define his own which will also apply to every detectors in the module.

You have to import the common `filter-tags` module and use its output as filters in every 
detectors implemented. However, you still can add mandatory filters for each detector 
directly into the code in addition to this mandatory one.

## Aggregation

SignalFx does not aggregate by default so detectors evaluate every single active MTS 
matching a "signal". This is very convenient in general and allow to apply a detector 
to all reporting resources (depending of the filtering).

You must use `*_aggregation_function` variables in signalflow programm to let the user 
change it if desired because available dimensions could depend on multiple factors 
(like `extraDimensions`, `disableHostDimensions`) so user should be able to configure it.

When possible leave an empty value by default to works in every scenarios.
But if your detector needs to work at higher level you will need to define a value.
It is highly depends on the granularity of each metric and its corresponding source.

For example, you can have a metric serving multiple MTS for each member of a cluster.
But you could want to apply a rule on the entire cluster "above" each member because 
the aggregated stat makes more sens for alerting purpose.

In this case, choose dimensions generally available only to work in most of the cases.
This could be a dimension provided by the source of metrics itself.
But avoid dimensions specific to an environment or a configuration or you will need to 
explain why and how in the readme.

For example, we will not use `container_id` dimension which works only in containerized 
environment except if the module is dedicated to this kind of environment.

### Transformation

You must use `*_transformation_function` variables in signalflow programm even if you do 
not define on by default. This could help the user to adapt sensitivity of alerting rules 
depending on the situation.

That said, it is in general recommended to set default aggregation because we do not want 
to raise alert too soon as soon as conditions are meet. Transform all datapoints on a 
timeframe to one value gives a more reliable way to define rules.

For example, you can use 
[percentile](https://dev.splunk.com/observability/docs/signalflow/methods/percentile_stream_method/) 
method to `90` for a latency to ignore few high MTS.

### Severity

Playing with [severities](https://docs.signalfx.com/en/latest/detect-alert/set-up-detectors.html#severity) 
will help to judge the criticity, the purpose and the scope of an alert. 

Here are the binding to follow by convention for every modules:

1. `Critical` for high priority alert waking up on call agent 24/7. Notification is sent to 
alerting tool like Pagerduty. Often related to availability or saturation of a resource.
2. `Major` is similar to `Critical` but for incident which could wait to be resolved during 
business hours. Also sent to alerting tool but with lower priority to alert avoid notification 
during graceful period (i.e. the night).
3. `Minor` will also generate notification but not disruptive this time like Slack or email. 
The alert should and will be treated when agent is available. Often related to performance 
degradation or proactive alerts.
4. `Warning` should not notify at all but log the alert in a low priority aggregator like a 
dashboard for proactive treatment or to help providing troubleshooting inputs in case of 
more important problem.
5. `Info` must not notify at all. Often used for debugging purpose or to notice not incident 
events.

__Note__: the `[*_]notifications` variables is a map/object which bind each severity on its 
own list of recipients.

### No data

Think to no data and handle it. Indeed, often we create detectors on real situations. It is 
good, but it is also important to think at how they behave in no or few, irregular data 
presence.

Take a load balancer 5xx errors percentage as example:

* In most of the cases, load balancer will continually receive, at least, few requests but 
not always. 
* But for testing environment, we could expect to receive irregular traffic depending on 
developpers tests.

Imagine load balancer receive only one request resulting in 5xx error and no more traffic 
after that during 24h: 

* The percentage of errors will be considered as high (100%)
* but not persisted enough time to want to raise alert
* however, without traffic, no more data and this is the last dapatoint which will determine 
the evaluation singly
* given that this last datapoint is in error so the detector will raise an alert which 
seem not relevant.

To avoid this kind of undesired behavior we encourage to use [extrapolation 
policy](https://docs.signalfx.com/en/latest/charts/chart-builder.html#extrapolation-policy-and-max-extrapolations-missing-datapoints) 
or [fill](https://developers.signalfx.com/signalflow_analytics/methods/fill_stream_method.html) signalflow method.


### Documentation

Adding a `README.md` at the root of the module providing:

* general documentation on the purpose of this module, its scope...
* requirements listing
* metrics collection how to (i.e. agent configuration sample)
* usage example
* notes about specificities or behavior

will help the users to understand and customize module to satisfy 
their own constaints.

