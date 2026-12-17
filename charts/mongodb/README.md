# Helm chart: mongodb

Chart nasadzuje MongoDB pomocou oficiálneho image `mongo:7`, vytvára Kubernetes Secret s prihlasovacími údajmi a URL pre backend a sprístupňuje databázu v clustri. Dáta sa ukladajú do `emptyDir`, preto sa po odstránení podu neuchovajú. Nastavenia sú v `values.yaml`; povolené typy a rozsahy hodnôt kontroluje `values.schema.json`.

## Vstupné hodnoty

| Hodnota | Predvolená hodnota | Význam |
|---|---:|---|
| `image` | `mongo:7` | MongoDB container image vrátane tagu. |
| `replicaCount` | `1` | Počet MongoDB podov; musí byť celé číslo aspoň 1. Pre túto konfiguráciu sa používa jedna databázová replika. |
| `secret.name` | `tasklist-mongodb` | Názov Secretu vytvoreného chartom. Backend musí odkazovať na tento názov. |
| `secret.usernameKey` | `MONGO_INITDB_ROOT_USERNAME` | Kľúč v Secrete pre používateľské meno MongoDB. |
| `secret.passwordKey` | `MONGO_INITDB_ROOT_PASSWORD` | Kľúč v Secrete pre heslo MongoDB. Heslo generuje chart. |
| `secret.urlKey` | `MONGO_URL` | Kľúč v Secrete, pod ktorým chart uloží MongoDB connection string pre backend. |
| `service.type` | `ClusterIP` | Typ Kubernetes Service. Podporované sú `ClusterIP`, `NodePort` a `LoadBalancer`; databáza má zostať interná. |
| `service.port` | `27017` | Port MongoDB Service a kontajnera; musí byť v rozsahu `1–65535`. |
| `auth.username` | `root` | Používateľské meno vytvorené oficiálnym MongoDB image. |
| `resources.requests.cpu` | `250m` | Rezervované CPU pre kontajner. |
| `resources.requests.memory` | `256Mi` | Rezervovaná pamäť pre kontajner. |
| `resources.limits.cpu` | `500m` | Maximálne CPU pre kontajner. |
| `resources.limits.memory` | `512Mi` | Maximálna pamäť pre kontajner. |

Chart používa `lookup` na zachovanie už existujúceho hesla pri Helm upgrade. Pri prvom nasadení sa heslo vygeneruje; backend načíta zostavený connection string z toho istého Secretu. Heslo nevkladám do Git-u ani do hodnôt chartu.

## Príklad

```bash
helm upgrade --install mongodb ./charts/mongodb -n final --create-namespace --wait
```
