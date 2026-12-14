#
# Licensed to the Apache Software Foundation (ASF) under one or more
# contributor license agreements.  See the NOTICE file distributed with
# this work for additional information regarding copyright ownership.
# The ASF licenses this file to You under the Apache License, Version 2.0
# (the "License"); you may not use this file except in compliance with
# the License.  You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

{{/*
Route host on the cluster apps wildcard. An empty host, or the old
placeholder fineract.openshiftapps.com, is replaced with
<release>-<namespace>.<ingress domain> when the cluster Ingress is readable.
*/}}
{{- define "fineract.routeHost" -}}
{{- $host := .Values.route.host | default "" -}}
{{- if or (not $host) (eq $host "fineract.openshiftapps.com") -}}
{{- $ingress := lookup "config.openshift.io/v1" "Ingress" "" "cluster" -}}
{{- if and $ingress $ingress.spec $ingress.spec.domain -}}
{{- printf "%s-%s.%s" .Release.Name .Release.Namespace $ingress.spec.domain -}}
{{- end -}}
{{- else -}}
{{- $host -}}
{{- end -}}
{{- end -}}

{{- define "mysql_host" -}}
{{ .Release.Name }}-mysql.{{ .Release.Namespace }}
{{- end -}}

{{- define "mysql_url" -}}
jdbc:mysql://{{ include "mysql_host" . }}:3306/{{ .Values.global.db.tenantsDb }}
{{- end -}}

{{- define "mysql_user" -}}
{{ .Values.mysql.auth.username | default "root" }}
{{- end -}}

{{- define "mysql_password" -}}
{{ coalesce .Values.mysql.auth.password .Values.mysql.auth.rootPassword }}
{{- end -}}

{{- define "secrets" -}}
fineract_tenants_pwd: {{ include "mysql_password" . | b64enc }}
FINERACT_DEFAULT_TENANTDB_PWD: {{ include "mysql_password" . | b64enc }}
{{ if .Values.extraSecretEnv }}
{{- range $key, $value := .Values.extraSecretEnv }}
{{ $key }}: {{ tpl $value $ | b64enc }}
{{- end }}
{{- end }}
{{- end -}}
