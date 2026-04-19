# terraform-aws-infra

Dieses Repo baut eine AWS-Infrastruktur mit Terraform auf.  
Ziel ist eine produktionsnahe Umgebung mit VPC, ECS Fargate, ALB und RDS — Infrastructure as Code von Null.

> **Status:** In Arbeit 🚧  
> **Stack:** Terraform, AWS, GitHub Actions CI/CD  
> **Remote State:** S3 Backend

---

## Projektstruktur

```
terraform-aws-infra/
├── environment/
│   └── dev/
│       ├── backend.tf       # S3 Remote State Konfiguration
│       ├── main.tf          # Provider Konfiguration
│       ├── variables.tf     # Input Variablen
│       └── outputs.tf       # Output Werte
├── modules/                 # Wiederverwendbare Module (VPC, ECS, RDS...)
├── .gitignore
├── .terraform.lock.hcl      # Provider Lock File (wie package-lock.json)
└── README.md
```

---

## Voraussetzungen

Folgendes muss lokal installiert sein:

- [Terraform](https://developer.hashicorp.com/terraform/install) (`terraform --version`)
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) (`aws --version`)
- Ein AWS Account (Free Tier reicht)
- Git

---

## Schritt 1 — AWS Account vorbereiten

### 1.1 IAM User anlegen

Niemals mit dem Root-Account arbeiten. Stattdessen einen dedizierten IAM User für Terraform anlegen.

1. In der AWS Console einloggen unter [console.aws.amazon.com](https://console.aws.amazon.com)
2. Oben in der Suchleiste **IAM** eingeben → öffnen
3. Links auf **Personen (Users)** → **Person hinzufügen (Add user)**
4. Name: `terraform-dev`
5. **Keinen** Console-Zugang aktivieren
6. Weiter → **Direktes Anfügen von Richtlinien** auswählen
7. `AdministratorAccess` suchen und anhaken
8. Durchklicken → **Person erstellen**

> ⚠️ `AdministratorAccess` ist für ein Lernprojekt okay. In Produktion würde man die Berechtigungen auf das Minimum einschränken.

### 1.2 Access Keys erstellen

1. Den neu erstellten User `terraform-dev` anklicken
2. Tab **Sicherheitsanmeldeinformationen (Security credentials)**
3. Runterscrollen zu **Zugriffsschlüssel → Zugriffsschlüssel erstellen**
4. Use case: **Befehlszeilenschnittstelle (CLI)** auswählen
5. Häkchen bei Bestätigung setzen → Weiter
6. **CSV-Datei herunterladen** — das ist die einzige Möglichkeit den Secret Key zu sehen!

> ⚠️ Den Secret Key niemals in ein Git-Repository committen. Niemals in Code schreiben.

---

## Schritt 2 — AWS CLI konfigurieren

```bash
aws configure
```

Du wirst nach 4 Werten gefragt:

```
AWS Access Key ID:     # aus der CSV-Datei
AWS Secret Access Key: # aus der CSV-Datei
Default region name:   eu-central-1
Default output format: json
```

Verbindung testen:

```bash
aws sts get-caller-identity
```

Erwartete Ausgabe:

```json
{
    "UserId": "AIDA...",
    "Account": "748999352906",
    "Arn": "arn:aws:iam::748999352906:user/terraform-dev"
}
```

Wenn das kommt alles gut, CLI ist verbunden.

---

## Schritt 3 — S3 Bucket für Remote State anlegen

Terraform speichert den State (welche Ressourcen existieren) in einer `.tfstate` Datei.  
Lokal ist das gefährlich, Remote in S3 ist die richtige Lösung.

### 3.1 Bucket erstellen

```bash
aws s3api create-bucket \
  --bucket terraform-state-748999352906-dev \
  --region eu-central-1 \
  --create-bucket-configuration LocationConstraint=eu-central-1
```

> 💡 Bucket-Namen müssen **global unique** sein (weltweit, nicht nur dein Account).  
> Deshalb die Account-ID im Namen — so ist er garantiert einzigartig.

### 3.2 Versioning aktivieren

Damit ältere State-Versionen nicht verloren gehen falls was schiefläuft:

```bash
aws s3api put-bucket-versioning \
  --bucket terraform-state-748999352906-dev \
  --versioning-configuration Status=Enabled
```

---

## Schritt 4 — Terraform konfigurieren

### 4.1 backend.tf

Sagt Terraform wo der Remote State gespeichert wird:

```hcl
terraform {
  backend "s3" {
    bucket = "terraform-state-748999352906-dev"
    key    = "dev/terraform.tfstate"
    region = "eu-central-1"
  }
}
```

### 4.2 main.tf

Provider-Konfiguration welche Cloud und welche Region:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
}
```

### 4.3 .gitignore

```
.terraform/
*.tfstate
*.tfstate.backup
*.tfvars
.env
```

> 💡 `.terraform/` enthält die heruntergeladenen Provider-Binaries groß, lokal generiert, gehört nicht ins Repo.  
> `.terraform.lock.hcl` dagegen **gehört ins Repo** wie `package-lock.json`, fixiert die exakten Provider-Versionen.

---

## Schritt 5 — Terraform initialisieren

```bash
cd environment/dev
terraform init
```

Erwartete Ausgabe (gekürzt):

```
Terraform has been successfully initialized!
```

Das bedeutet:
- AWS Provider wurde heruntergeladen
- Verbindung zum S3 Backend wurde hergestellt
- Projekt ist bereit für `terraform plan` und `terraform apply`

---

## Commit Convention

Dieses Repo verwendet [Conventional Commits](https://www.conventionalcommits.org/):

| Prefix | Wann |
|--------|------|
| `feat:` | Neue Infrastruktur / neues Feature |
| `fix:` | Bugfix |
| `chore:` | Wartung, keine Funktionsänderung |
| `docs:` | Nur Dokumentation |
| `ci:` | GitHub Actions / Pipeline Änderungen |
| `refactor:` | Umstrukturierung ohne neue Funktion |

Beispiele:
```
feat: init terraform project with S3 remote backend
chore: add gitignore for terraform artifacts
chore: add terraform provider lock file
docs: update README with setup instructions
```

---

## Nächste Schritte

- [ ] VPC + Subnets Modul
- [ ] Security Groups
- [ ] ALB (Application Load Balancer)
- [ ] ECS Fargate Cluster + Service
- [ ] RDS Datenbank
- [ ] GitHub Actions CI/CD Pipeline

---

## Nützliche Commands

```bash
# Initialisieren
terraform init

# Vorschau was gebaut wird (ohne wirklich zu bauen)
terraform plan

# Infrastruktur bauen
terraform apply

# Infrastruktur wieder löschen (wichtig für Free Tier!)
terraform destroy

# Aktuellen State anzeigen
terraform show

# Verbindung zur AWS testen
aws sts get-caller-identity
```

> ⚠️ **Wichtig:** Nach dem Testen immer `terraform destroy` ausführen damit keine Kosten entstehen!
