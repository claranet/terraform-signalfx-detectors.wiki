<!-- START doctoc generated TOC please keep comment here to allow auto update -->
<!-- DON'T EDIT THIS SECTION, INSTEAD RE-RUN doctoc TO UPDATE -->
:link: **Contents**

- [Convention](#convention)
  - [Environment name](#environment-name)
  - [Monitored flag](#monitored-flag)
- [Goal](#goal)
- [Dimensions](#dimensions)
  - [Agent](#agent)
  - [Cloud providers](#cloud-providers)
    - [AWS](#aws)
    - [Azure](#azure)
    - [GCP](#gcp)

<!-- END doctoc generated TOC please keep comment here to allow auto update -->

The tagging convention is an opinionated choices of information to use to filter the detectors.
Information come from SignalFx 
[Metadata](https://docs.signalfx.com/en/latest/metrics-metadata/metrics-metadata.html#metrics-metadata)
available depending of the metrics and its source.

It is often used as base to determine the default filtering strategy for modules of detectors.

## Convention

### Environment name

It will use the [environment](Variables#environment) variable as value to filter in time series in 
a detector signals for one specific environment.

The key used could depends on the source and its metadata but should end by `env`.

### Monitored flag

It will limit the resources on which detectors apply or not. 

Indeed, even for a production environment we do not always want to monitor all available resources.
Sometimes we want to collect metrics for some resources but not alert on.

This is the goal of this tag; by default detectors only apply to resources where this tag exists 
and is `true`.

If you use Infrastructure as Code so you can dynamically change the "monitoring status" of a 
resource simply updating its tag value. For example, when automated, the CD could automatically 
change the value to `false` at the start of the deployment and restore to `true` at the end.
This will avoid alerts due to deployment known as causing short downtime. 

This way could be easier to automate than setup setup muting rules.

## Goal

* identify and separate the environment because if we should monitor same things for every 
environments we also often want different configuration like notifications recipients for example.

* define and delimit the scope of alerting on specific resources (i.e. apply detectors only on 
set of resources in the same account for multi parties or teams usage.

* both `env` and `sfx_monitored` represent the general convention but it default filtering could 
change per module for multiple factors. For example, GCP managed services labels are not synced 
as dimensions into SignalFx which make impossible to use `gcp_label_env` as we did for 
`aws_tag_env` and so we use the `project_id` dimension instead.

## Dimensions

This tagging convention uses 
[dimensions](https://docs.signalfx.com/en/latest/metrics-metadata/metrics-metadata.html#dimensions) 
as metadata for filtering.

If values should be the same no matter the source of metrics, its key could depend on this.

### Agent

Dimensions are free in the agent except some very specific ones like `host`.
So the keys are simply `env` for [environment name](#Environment-name) and `sfx_monitored` for 
[monitored flag](#Monitored-flag).

### Cloud providers

Tags from cloud providers are also synced as dimensions in SignalFx but a prefix will be added 
changing its key.
Also some cloud provider could have known limitations and use different default filtering than 
this targeted tagging convention.

#### AWS

Signalfx add the prefix `aws_tag` to any tags synced from [AWS 
integration](https://docs.signalfx.com/en/latest/integrations/amazon-web-services.html#importing-account-metadata-and-custom-tags).

So keys are `aws_tag_env` for [environment name](#Environment-name) and `aws_tag_sfx_monitored` 
for [monitored flag](#Monitored-flag).

Some rare services are known to not sync aws tags as SignalFx dimensions. In this case, their 
corresponding module will use `aws_account_id` instead of usual convention.

#### Azure 

Signalfx add the prefix `azure_tag` to any tags synced from [Azure 
integration](https://docs.signalfx.com/en/latest/integrations/azure-info.html#resource-tags).

So keys are `azure_tag_env` for  [environment name](#Environment-name) and `azure_tag_sfx_monitored` 
for [monitored flag](#Monitored-flag).

#### GCP

Signalfx add the prefix `gcp_label` to any labels synced from [GCP 
integration](https://docs.signalfx.com/en/latest/integrations/google-cloud-platform.html#cloud-spanner-instance).

So keys should be `gcp_label_env` for [environment name](#Environment-name) and `gcp_label_sfx_monitored` 
for [monitored flag](#Monitored-flag). Sadly, SignalFx supports only 2 services for labels syncing: 
Spanner and Storage bucket.

Indeed, even GCE instances do not see their labels synced to SignalFx which make the default 
tagging convention and its usual filtering impossible to follow.

This is why, we only use `project_id` dimension as default filtering waiting for SignalFx to 
support labels to major managed services.