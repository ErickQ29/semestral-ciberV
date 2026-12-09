# semestral-ciberV — Pipeline OWASP con GitHub Actions

Proyecto semestral de Ciberseguridad V. Un pipeline de GitHub Actions que escanea dos aplicaciones vulnerables a propósito, bloquea los cambios que no cumplen los umbrales y guarda evidencia verificable de cada corrida.

> Las aplicaciones objetivo son vulnerables **a propósito**. Solo se escanea `http://localhost:8888`, dentro del runner de GitHub o en la máquina local. Nunca se expone a internet (el compose escucha en `127.0.0.1` por defecto).

## Objetivos y versiones

| Objetivo | Qué cubre | Versión |
|---|---|---|
| [OWASP crAPI](https://github.com/OWASP/crAPI) | Web y API (trae OpenAPI) | compose v1.1.6, las 11 imágenes fijadas por digest |
| InsecureBankv2 (APK) | Móvil, análisis estático con MobSF | `mobile/InsecureBankv2.apk` con su `.sha256` |

## Marcos OWASP

Web Top 10 2021 · API Security Top 10 2023 · Mobile Top 10 2024 · CI/CD Top 10 2022.

## Workflows

| Workflow | Disparador | Qué hace |
|---|---|---|
| `static.yml` | `pull_request` | gitleaks (secretos), actionlint + zizmor (workflows), Spectral (OpenAPI), MobSF (APK) |
| `passive.yml` | `pull_request` | Verifica el scope, levanta crAPI en el runner y corre ZAP baseline |
| `active.yml` | `workflow_dispatch` (solo desde `main`) | Scope check, luego ZAP full + API scan autenticado con aprobación obligatoria (environment `staging-active`, revisor distinto de quien lo dispara) |
| `promote` | dentro de `active.yml` | Job final que solo corre si el scope check y el escaneo activo pasan (environment `production-sim`); no despliega nada real |

## Umbrales (qué bloquea)

crAPI e InsecureBankv2 son vulnerables por diseño, así que "cero hallazgos" nunca pasaría. Los umbrales son:

- **ZAP:** `.zap/rules.tsv` marca como FAIL reglas concretas (10020 Anti-clickjacking, 10021 X-Content-Type-Options, 10038 CSP).
- **MobSF:** falla si los hallazgos High superan la línea base guardada en `mobile/baseline.json` (7 High).

## Ejecuciones y remediación

| N° | Ejecución | Resultado |
|---|---|---|
| 1 | [passive #1](https://github.com/ErickQ29/semestral-ciberV/actions/runs/46192479222) | **Bloquea** (exit 1): faltaban las cabeceras de las reglas 10020, 10021 y 10038 |
| 2 | [passive #2](https://github.com/ErickQ29/semestral-ciberV/actions/runs/46547117727) | **Pasa**, tras la remediación |
| 3 | active | En desarrollo (rama `feat/active-promote`) |

**Remediación (A05, Security Misconfiguration):** se agregó un proxy inverso nginx delante de crAPI (`staging/nginx/security-headers.conf`) que añade CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, Referrer-Policy, Permissions-Policy, COOP y CORP, y oculta la versión del servidor (`server_tokens off`). Se corrigió la configuración y no el código de crAPI.

Compromiso conocido: la CSP usa `style-src 'unsafe-inline'` porque crAPI aplica estilos en línea; sin eso se rompe la interfaz.

## Controles de seguridad del pipeline (CI/CD)

- `permissions: contents: read` en cada job y `persist-credentials: false` en el checkout.
- Acciones fijadas por SHA completo; imágenes por digest; herramientas con versión exacta (gitleaks 8.30.1, actionlint 1.7.12, zizmor 1.32.0, Spectral CLI 6.17.1, ZAP 2.17.0, MobSF v4.6.4, nginx 1.30.8). Dependabot revisa las actualizaciones.
- Disparador `pull_request` (nunca `pull_request_target`) y sin secretos en los escaneos.
- `scripts/check-scope.sh` rechaza cualquier objetivo que no esté en `scope/scope.txt`.
- Cada reporte se hashea con SHA-256 y se verifica con `sha256sum -c`; los artefactos se retienen 30 días.
- Runner hosted de GitHub, efímero y sin `--privileged`.

## Estructura del repositorio

```
.github/workflows/   static.yml, passive.yml, active.yml
.github/dependabot.yml, .github/CODEOWNERS
.zap/rules.tsv       reglas de ZAP que bloquean
.spectral.yaml       reglas de Spectral
scope/scope.txt      única URL escaneable
scripts/             check-scope.sh, hash-reports.sh, mobsf-threshold.sh, zap-threshold.sh
staging/             docker-compose.yml de crAPI (digests) y proxy nginx
openapi/             crapi-openapi.json (v1.1.6)
mobile/              APK, su hash y baseline.json
```

## Correr crAPI en local

Requiere Docker Desktop corriendo.

```powershell
docker compose -f staging/docker-compose.yml --compatibility up -d
curl.exe -sI http://localhost:8888
docker compose -f staging/docker-compose.yml down -v
```

La primera vez tarda 1 o 2 minutos hasta que `crapi-web` queda healthy. La respuesta del `curl` debe traer `Server: nginx` (sin número) y las cabeceras de seguridad. El correo de verificación del registro llega a MailHog en `http://localhost:8025`.

## Estado

- [x] Repo, workflows estático y pasivo, crAPI fijada por digest
- [x] Run que bloquea (1) y run que pasa tras la remediación (2)
- [x] PR #1 revisado y aprobado por la compañera, mergeado a `main` con merge commit
- [x] `main` protegida por ruleset: PR con 1 aprobación, aprobación del push más reciente, 5 checks obligatorios, sin force push
- [x] Environments `staging-active` (revisor obligatorio, sin autorrevisión, sin bypass de administradores, solo `main`) y `production-sim`
- [ ] `active.yml`, job `promote` y `CODEOWNERS` (rama `feat/active-promote`)
- [ ] Corrida con scope rechazado a propósito y corrida activa aprobada
