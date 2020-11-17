<!-- START doctoc generated TOC please keep comment here to allow auto update -->
<!-- DON'T EDIT THIS SECTION, INSTEAD RE-RUN doctoc TO UPDATE -->
:link: **Contents**

- [Goal](#goal)
- [Why](#why)
- [Limits](#limits)
- [Where to start?](#where-to-start)

<!-- END doctoc generated TOC please keep comment here to allow auto update -->

Welcome to the terraform-signalfx-detectors wiki!

## Goal

This repository is a collection of generic detectors usable in most of the situations.
This goal will restrict the scope of available detectors.

It also provides an opinionated way to configure and manage his monitoring with SignalFx.
First because it uses [Terraform](https://www.terraform.io/) as deployment tool but also 
because it tries to enforce patterns, follow templating rules and provide a common 
and repeatable basement for all detectors.

It does not aim to cover too specific usage, setup or implementation because they will not 
be reusable or do not address a more common need.

It is a good start for a new project, to detect known anomalies and usual problems, in 
common situations. Each module is focused on monitor one target from its own internal view.

## Why

The metric collection is good to understand this:

* using highly complex formulas on multiple metrics from the same source is not a problem 
while it remains easy to setup and could be used in common situations.
* but a very simple detector using only two metrics from different sources could be too 
difficult to setup or require dependencies not available for most of the people.

For example, correlate a simple CPU usage of an host (fully generic) with the latency of 
his own application (collected by a custom or apm metric): the detector is simple, 
easy to deploy but requirements cannot be generic by design.

## Limits

Given that this scope and because we want to preserve homogeneity and maintainability, 
some propositions could not have his place here.

The behavior which corresponds to the most of the people will always be favored compared 
to a better or more accurate approach which will only work in few situations.

This is also why we always recommend to create his own detectors, specific to his use 
case, data sources and situations. They will be a good complement to get a global 
monitoring coverage.

## Where to start?

Check the [Getting started](Getting-started) documentation first, try to import one of 
the existing module and configure it to suit your need well.

Then, we recommend to check other documentations in the __Usage__ section of this wiki, 
especially the [Guidance](Guidance).

If you are not satisfied by the way it works or it cannot fit your needs but you 
are still interesting by the approach and the goal of this project, please open an 
issue to discuss.

If you want to go further, use advanced customization features or simply propose a change 
or contribute yourself, please take a look to _Development__ section of this wiki which 
describe a module [Structue](Structure) and a detector [Templating](Templating).