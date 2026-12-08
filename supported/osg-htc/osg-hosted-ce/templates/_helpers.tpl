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
The Alloy log-shipping container.  Rendered as a regular container, or as a
Kubernetes native sidecar (init container with restartPolicy: Always) when
AlloySidecar.NativeSidecar is set, so it is stopped only after the CE exits.
*/}}
{{- define "osg-hosted-ce.alloy-container" -}}
- name: alloy
  image: {{ .Values.AlloySidecar.Image }}
  imagePullPolicy: IfNotPresent
  {{- if .Values.AlloySidecar.NativeSidecar }}
  restartPolicy: Always
  {{- end }}
  args:
    - run
    - /etc/alloy/config.alloy
    - --server.http.listen-addr=0.0.0.0:12345
    {{- if eq (.Values.AlloySidecar.Positions | default "LogVolume") "LogVolume" }}
    - --storage.path=/var/lib/alloy
    {{- else }}
    - --storage.path=/tmp/alloy
    {{- end }}
  env:
    - name: POD_NAME
      valueFrom:
        fieldRef:
          fieldPath: metadata.name
    - name: POD_NAMESPACE
      valueFrom:
        fieldRef:
          fieldPath: metadata.namespace
    - name: NODE_NAME
      valueFrom:
        fieldRef:
          fieldPath: spec.nodeName
  volumeMounts:
    - name: alloy-config
      mountPath: /etc/alloy
    {{- if .Values.AlloySidecar.PasswordSecret }}
    # Mounted outside /etc/alloy: that path is owned by the alloy-config
    # ConfigMap volume, and binding a subPath file inside another volume
    # mount fails at container init with "not a directory".
    - name: alloy-loki-password
      mountPath: /etc/alloy-secrets
      readOnly: true
    {{- end }}
    - name: log-volume
      mountPath: /var/log/condor-ce
      readOnly: true
    {{- if eq (.Values.AlloySidecar.Positions | default "LogVolume") "LogVolume" }}
    # Read positions live next to the logs they describe, so they survive pod
    # restarts.  Same PVC as above, writable, limited to its .alloy directory.
    - name: log-volume
      mountPath: /var/lib/alloy
      subPath: .alloy
    {{- end }}
  ports:
    - name: alloy-http
      containerPort: 12345
      protocol: TCP
  resources:
    {{- toYaml .Values.AlloySidecar.Resources | nindent 4 }}
{{- end -}}
