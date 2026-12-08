{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "osg-hosted-ce.name" -}}
{{- default .Chart.Name .Values.Instance | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "osg-hosted-ce.fullname" -}}
{{- $name := default .Chart.Name .Values.Instance -}}
{{- if contains $name .Chart.Name -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Chart.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "osg-hosted-ce.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Default host cert/key secret name.
*/}}
{{- define "osg-hosted-ce.certname" -}}
{{- if .Values.HostCredentials.HostCertKeySecret -}}
{{- .Values.HostCredentials.HostCertKeySecret -}}
{{- else -}}
{{ include "osg-hosted-ce.name" . }}-gencert
{{- end -}}
{{- end -}}

{{/*
"true" when the CE runs glideins as pods in this cluster (k8s_gahp)
instead of over SSH; "" otherwise.
*/}}
{{- define "osg-hosted-ce.kubernetes" -}}
{{- if eq (lower .Values.RemoteCluster.Batch) "kubernetes" -}}true{{- end -}}
{{- end -}}

{{/*
Namespace glidein pods go in.
*/}}
{{- define "osg-hosted-ce.glideinNamespace" -}}
{{- if .Values.Kubernetes.Namespace -}}
{{- .Values.Kubernetes.Namespace -}}
{{- else if not .Values.Kubernetes.KubeconfigSecret -}}
{{- .Release.Namespace -}}
{{- end -}}
{{- end -}}
