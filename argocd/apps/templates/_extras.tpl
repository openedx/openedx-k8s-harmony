{{/*
Cluster-specific values injected into the small extras charts.
Those charts render objects the upstream component charts do not create.
*/}}
{{- define "harmony-apps.extrasValues" -}}
{{- if eq .name "cert-manager" -}}
acme:
  email: {{ .root.Values.notificationEmail | quote }}
{{- else if eq .name "traefik" -}}
host: {{ .root.Values.echoHost | quote }}
{{- else if eq .name "karpenter" -}}
discovery: {{ .root.Values.karpenterDiscovery | quote }}
{{- end -}}
{{- end -}}
