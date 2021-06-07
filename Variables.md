<!-- START doctoc generated TOC please keep comment here to allow auto update -->
<!-- DON'T EDIT THIS SECTION, INSTEAD RE-RUN doctoc TO UPDATE -->
:link: **Contents**

- [`environment`](#environment)
- [`notifications`](#notifications)
- [`prefixes`](#prefixes)
- [`filter_defaults`](#filter_defaults)
- [`filter_custom_includes`](#filter_custom_includes)
- [`filter_custom_excludes`](#filter_custom_excludes)
- [`disabled`](#disabled)
- [`aggregation_function`](#aggregation_function)
- [`transformation_function`](#transformation_function)
- [`threshold`](#threshold)
- [`lasting_duration_seconds` _DEPRECATED_](#lasting_duration_seconds-deprecated)
- [`lasting_duration`](#lasting_duration)
- [`at_least_percentage`](#at_least_percentage)
- [`runbook_url`](#runbook_url)
- [`tip`](#tip)
- [`authorized_writer_teams`](#authorized_writer_teams)
- [`teams`](#teams)

<!-- END doctoc generated TOC please keep comment here to allow auto update -->

Every variables have different properties:
- `required`: not to be confused with the terraform notion which make any variable without 
default value required. Here it means required to __declare__ in the detectors templating.
These variables could be dormant (empty value) but are declared as terraform variable in 
the module and this variable is used in the terraform resources.
- `scopes`: a variable must have, at least, one scope. In case of multiple scopes are 
supported so there exist different variable for each scope which could override the scope 
of its "higher version" variable. It could be `global`, per `detector` (prefix name with 
`[id]_`) or per `rule` per detector (prefix name with `[id]_` and suffix it with `_[severity]`.
- `type` which refer to [terraform type 
constraints](https://www.terraform.io/docs/configuration/types.html)
- `description`: a short summary of what it does


## `environment`

__description__: Infrastructure environment

__type__: `string`

__required__: `true`

__scopes__: `global`

## `notifications`

__description__: Default notification recipients list per severity

__type__: ```object({
    critical=list(string)
    major=list(string)
    minor=list(string)
    warning=list(string)
    info=list(string)
  })```

__required__: `true`

__scopes__: `global`, `detector`

## `prefixes`

__description__: Prefixes list to prepend between brackets on every monitors names before environment

__type__: `list`

__required__: `true`

__scopes__: `global`

## `filter_defaults`

__description__: Override the default filtering convention without needing to use custom filtering.

__type__: `string`

__required__: `false`

__scopes__: `global`

## `filter_custom_includes`

__description__:"List of tags to include when custom filtering is used"

__type__: `list`

__required__: `true`

__scopes__: `global`

## `filter_custom_excludes`

__description__:"List of tags to exclude when custom filtering is used"

__type__: `list`

__required__: `true`

__scopes__: `global`

## `disabled`

__description__:"Disable alerting rules. The global variable allowing to disabling all detectors of a module is `detectors_disabled`."

__type__: `bool`

__required__: `true`

__scopes__: `global`, `detector`, `rule`

## `aggregation_function`

__description__: Aggregation function and group by for [id] detector (i.e. `.mean(by=['host'])`)

__type__: `string`

__required__: `true`

__scopes__: `detector`

## `transformation_function`

__description__: Transformation function for [id] detector (i.e. `.mean(over='5m')`)"

__type__: `string`

__required__: `true`

__scopes__: `detector`

## `threshold`

__description__: [severity] threshold for [id] detector"

__type__: `number`

__required__: `false`

__scopes__: `rule`

## `lasting_duration_seconds` _DEPRECATED_

__description__: Use `lasting_duration` instead which allow define time unit and is per `rule` scope only

__type__: `number`

__required__: `false`

__scopes__: `detector`


## `lasting_duration` 

__description__: Minimum duration that conditions must be true before raising alert

__type__: `string`

__required__: `false`

__scopes__: `rule`

## `at_least_percentage`

__description__: Percentage of lasting that conditions must be true before raising alert (>= 0.0 and <= 1.0)

__type__: `number`

__required__: `false`

__scopes__: `rule` (DEPRECATED: `detector`)

## `runbook_url`

__description__: URL like SignalFx dashboard or wiki page which can help to troubleshoot the incident cause

__type__: `string`

__required__: `false`

__scopes__: `global`, `detector`

## `tip`

__description__: Suggested first course of action or any note useful for incident handling

__type__: `string`

__required__: `false`

__scopes__: `detector`

## `authorized_writer_teams`

__description__: List of teams IDs authorized to edit the detector. All admins are able to edit and must not be added to this. Be careful, if a list is defined so a long lived org token will not work anymore to apply. It will require a short lived user token from an authorized user (or an admin).

__type__: `list(string)`

__required__: `false`

__scopes__: `global`

## `teams`

__description__: List of teams IDs to associate the detector to. Be careful, you can also want to add this team as notification recipient also

__type__: `list(string)`

__required__: `false`

__scopes__: `global`
