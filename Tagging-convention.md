
* identify and separate the environment (i.e. `env` or `aws_tag_env` ..) because if we should 
monitor same things for every environments we also often want to define different recipients 
for example.
* define and delimit the scope of alerting on specific resources (i.e. apply detectors only on 
resources tagged with `sfx_monitored:true` 
* both `env` and `sfx_monitored` represent the general convention but it default filtering could 
change per module for multiple factors. For example, GCP managed services labels are not synced 
as dimensions into SignalFx which make impossible to use `gcp_label_env` as we did for 
`aws_tag_env` and so we use the `project_id` dimension instead.