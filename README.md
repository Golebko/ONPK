# Finalne_zadanie_ONPK – dokumentácia

V tomto repozitári pripravujem nasadenie aplikácie TaskList do Kubernetes. Riešenie rozdeľujem podľa štyroch častí zadania: kontajnerizácia, Helm, CI/CD a AWS infraštruktúra cez Terraform. Nižšie uvádzam, čo som implementoval v mojom vypracovaní.

## Architektúra

TaskList tvorí frontend, backend a MongoDB. Prehliadač komunikuje iba s frontendom; frontend preposiela požiadavky `/api` na backend. Backend ukladá úlohy do MongoDB.

```text
prehliadač → frontend:3000 → backend:8080 → MongoDB:27017
```

V Kubernetes sú frontend, backend a MongoDB nasadzované samostatnými Helm chartmi. V častiach Helm a CI/CD sprístupňujem frontend cez `ClusterIP` na porte `3000`; až pri nasadení na EC2 v časti Cloud mením frontendovú službu na `NodePort`.

## 1. Kontajnerizácia

Pre frontend a backend som pripravil samostatné Dockerfile založené na `node:20-alpine`. Image kopírujú manifesty závislostí pred zdrojovým kódom, spúšťajú aplikáciu cez `npm start` a proces beží pod používateľom `node`. MongoDB používam ako neupravený oficiálny image `mongo:7`.

Verziu image používam ako tag podla sémantického verziovania.Do `frontend/.dockerignore` a `backend/.dockerignore` som pridal pravidlá na vylúčenie lokálnych závislostí, cache, `.env`, dokumentácie a pomocných súborov z build contextu. Tým som zabránil kopírovaniu nepotrebných súborov do výsledných image a zmenšil ich celkovu veľkosť.


## 2. Helm

V `charts/` som vytvoril samostatné charty pre frontend, backend a MongoDB. Charty definujú Deploymenty a Services; MongoDB chart vytvára Secret s prihlasovacími údajmi a URL pripojenia. Backend číta `MONGO_URL` zo Secretu, názov podu používa ako `INSTANCE_NAME` a databáza používa `emptyDir`.

Konfiguráciu replík, image, portov a resources zadávam cez `values.yaml`. Frontend chart v tejto fáze nastavujem na `ClusterIP` na porte `3000`; backend a MongoDB používajú interné služby. Na prístup k UI počas tejto časti môžem použiť napríklad `kubectl port-forward svc/frontend 3000:3000 -n final`. Všetky tri charty obsahujú `values.schema.json`, CPU a pamäťové limity a liveness/readiness kontroly. Backend má liveness endpoint `/healthz`, ale chýba endpoint `/readyz` v povodnej verzii aplikacie, takze probe bol vytvoreny len pre /healtz. Počet replík je vo všetkých chartoch predvolene 1. Vstupné hodnoty chartov som popísal v README jednotlivých chartov; výstupné pokyny po nasadení sú v `templates/NOTES.txt`.


## 3. CI/CD

V `tekton/` som pripravil Pipeline a Tasky na klonovanie repozitára, zostavenie a push frontendového a backendového image pomocou Kaniko a nasadenie chartov cez `helm upgrade --install`. Pipeline používa workspace PVC, ServiceAccount a namespaced RBAC. Verziu image a `APP_VERSION` odovzdáva ako parametre.

Pred spustením treba nastaviť prístupové údaje do Docker Hubu ako Kubernetes Secret a skontrolovať, že názov Secretu zodpovedá ServiceAccountu. V aktuálnych súboroch je ServiceAccount pripojený na Secret `dockerhub-secret`.

V repozitári som nepripravil automatický spúšťač pipeline pri Git push evente. Pipeline sa teda spúšťa vytvorením PipelineRun. GitOps cez Flux alebo Argo CD a automatické generovanie semver verzie z Git tagu nie sú implementované.


## 4. Cloud a Terraform

V `terraform/` som pripravil AWS infraštruktúru pre základnú cestu zadania: VPC, verejný subnet, Internet Gateway, route table, Security Group, SSH key pair a jednu EC2 inštanciu. Vstupné premenné umožňujú zadať verejnú IP adresu pre obmedzenie prístupu a cestu k SSH public key. Výstupy poskytujú verejnú IP.

Skript `install.sh`, spúšťaný cez `user_data`, inštaluje Docker, kubectl, Minikube a Helm. Naštartuje však Minikube ale nenasadzuje TaskList - to sa mi zautomatizovat nepodarilo, nakolko som narazil na zopár problémou, ktoré som riešil aj na kozultáciách, avšak pre časové vyťaženie aj pri ostatných predmetoch sa mi ich nepodarilo včas vyriešiť, ale verim že sa k riešenie dostanem v blizkej dobe :D. A teda pre otestovanie som finalnu pipeline spustil ručne:
```bash
helm upgrade --install frontend ./charts/frontend -n final \
  --set service.type=NodePort \
  --wait
``` 
Pri nasadení na EC2 som zmeníl typ frontendu na `NodePort`. V Security Group povoľujem porty od 30000 - 32767.

Taktiež som implementoval Terraform state backend na S3 bucket `onpk-tfstate-bucket` v `eu-north-1` s `use_lockfile = true`, ten som predtym vytvoril ručne cez AWS konzolu.

K Bonusovej ceste som sa pre už hore spomínanú časovú náročnosť, tiež nedostal.

## Štruktúra repozitára

```text
backend/       REST API a Dockerfile
frontend/      webové UI, proxy a Dockerfile
charts/        Helm charty frontend, backend a MongoDB
tekton/        CI/CD - Tekton Pipeline, PipelineRun, Tasky, PVC a RBAC
terraform/     AWS infraštruktúra pre nasadenie na cloud