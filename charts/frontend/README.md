# Helm chart: frontend

Chart nasadzuje webovú časť TaskList. Frontend počúva na porte `3000` a požiadavky `/api` preposiela backendu. Nastavenia sú v `values.yaml`; povolené typy a rozsahy hodnôt kontroluje `values.schema.json`.

## Vstupné hodnoty

| Hodnota | Predvolená hodnota | Význam |
|---|---:|---|
| `replicaCount` | `1` | Počet podov frontendu; musí byť celé číslo aspoň 1. |
| `image` | `golebko/onpk-frontend` | Repository Docker image bez tagu. Tag sa berie z `env.APP_VERSION`. |
| `service.type` | `NodePort` | Typ Kubernetes Service. Podporované sú `ClusterIP`, `NodePort` a `LoadBalancer`. |
| `service.nodePort` | `30080` | Port uzla, v rozsahu `30000–32767`, používaný pri type `NodePort`. |
| `env.BACKEND_URL` | `http://backend:8080` | URL backendu, kam server frontendu preposiela `/api` požiadavky. Musí začínať `http://` alebo `https://`. |
| `env.APP_VERSION` | `1.0.1` | Verzia aplikácie. Používa sa ako tag image aj ako hodnota zobrazená v aplikácii. |
| `env.PORT` | `3000` | Port kontajnera a Service; musí byť v rozsahu `1–65535`. |
| `resources.requests.cpu` | `50m` | Rezervované CPU pre kontajner. |
| `resources.requests.memory` | `64Mi` | Rezervovaná pamäť pre kontajner. |
| `resources.limits.cpu` | `250m` | Maximálne CPU pre kontajner. |
| `resources.limits.memory` | `256Mi` | Maximálna pamäť pre kontajner. |

## Príklady

Nasadenie ako interná služba počas Helm/CI/CD časti:

```bash
helm upgrade --install frontend ./charts/frontend -n final --create-namespace \
  --set service.type=ClusterIP --wait
```

Pre nasadenie na EC2 nastavím Service na NodePort:

```bash
helm upgrade --install frontend ./charts/frontend -n final \
  --set service.type=NodePort \
  --wait
```

Pri type `ClusterIP` sa k UI dá dostať napríklad cez `kubectl port-forward svc/frontend 3000:3000 -n final`. Hodnota `service.nodePort` je v `values.yaml` a schéme uvedená ako `30080`, no aktuálna Service šablóna ju nevypisuje do manifestu. Kubernetes preto pri NodePort pridelí port automaticky; pevný port `30080` sa začne používať až po doplnení tejto hodnoty do šablóny. Port pridelený Kubernetesu musí byť povolený aj v AWS Security Group.
