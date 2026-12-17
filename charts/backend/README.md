# Helm chart: backend

Chart nasadzuje REST API TaskList. Backend počúva na porte `8080`, obsluhuje požiadavky `/api` a pripája sa k MongoDB. Nastavenia sú v `values.yaml`; povolené typy a rozsahy hodnôt kontroluje `values.schema.json`.

## Vstupné hodnoty

| Hodnota | Predvolená hodnota | Význam |
|---|---:|---|
| `backend.replicas` | `1` | Počet backend podov; musí byť celé číslo aspoň 1. |
| `backend.image` | `golebko/onpk-backend` | Repository Docker image bez tagu. Tag sa berie z `env.APP_VERSION`. |
| `service.type` | `ClusterIP` | Typ Kubernetes Service. Podporované sú `ClusterIP`, `NodePort` a `LoadBalancer`; backend má zostať interný. |
| `env.PORT` | `8080` | Port, na ktorom backend počúva; musí byť v rozsahu `1–65535`. |
| `env.MONGO_DB` | `todos` | Názov MongoDB databázy. |
| `env.APP_VERSION` | `1.0.1` | Verzia aplikácie; používa sa aj ako tag image. |
| `mongo.secretName` | `tasklist-mongodb` | Názov Secretu, z ktorého sa číta URL MongoDB. |
| `mongo.secretKey` | `MONGO_URL` | Kľúč v uvedenom Secrete obsahujúci connection string. Heslo sa nastavuje v MongoDB charte a neukladá sa do tohto chartu. |
| `resources.requests.cpu` | `100m` | Rezervované CPU pre kontajner. |
| `resources.requests.memory` | `128Mi` | Rezervovaná pamäť pre kontajner. |
| `resources.limits.cpu` | `500m` | Maximálne CPU pre kontajner. |
| `resources.limits.memory` | `512Mi` | Maximálna pamäť pre kontajner. |

Backend Deployment napĺňa `INSTANCE_NAME` názvom podu a číta `MONGO_URL` cez `secretKeyRef`. URL a prihlasovacie údaje preto neposielam ako obyčajné hodnoty chartu.

## Príklad

```bash
helm upgrade --install backend ./charts/backend -n final --create-namespace \
  --set env.APP_VERSION=1.0.1 --wait
```
