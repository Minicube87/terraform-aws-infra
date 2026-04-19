# TAPEROOM — AWS Infrastructure

Production-grade AWS infrastructure for [TAPEROOM](https://github.com/Minicube87/taperoom) — a private self-hosted audio player with login and raw tape aesthetic.

Built with Terraform. Infra is the focus, the app is the reason.

> **Status:** In Arbeit 🚧

## Stack

- **Terraform** — Infrastructure as Code
- **AWS ECS Fargate** — Container deployment (Node.js/Express)
- **AWS ALB** — Load Balancer + HTTPS Termination
- **AWS RDS** — PostgreSQL (User/Auth)
- **AWS S3** — Audio File Storage
- **AWS Secrets Manager** — JWT Secret + DB Credentials
- **S3 Remote State** — Terraform State Backend
- **GitHub Actions** — CI/CD Pipeline (geplant)

## Architektur

```
Internet
    │
   ALB (HTTPS)
    │
   ECS Fargate
   (Node.js/Express)
    │           │
   RDS        S3 Bucket
(User/Auth)  (Audio Files)
```

## Projektstruktur

```
terraform-aws-infra/
├── environment/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── modules/
├── .gitignore
├── .terraform.lock.hcl
├── SETUP.md        ← Setup-Doku & Schritt-für-Schritt Guide
└── README.md
```

## Quickstart

Voraussetzungen: Terraform + AWS CLI installiert, AWS Account vorhanden.

```bash
cd environment/dev
terraform init
terraform plan
terraform apply
```

Alles löschen (wichtig für Free Tier!):

```bash
terraform destroy
```

## Roadmap

- [x] S3 Remote State Backend
- [x] Terraform initialisiert
- [ ] VPC + Subnets + Security Groups
- [ ] ALB
- [ ] ECS Fargate Cluster + Service
- [ ] RDS PostgreSQL
- [ ] S3 Audio Bucket
- [ ] Secrets Manager
- [ ] GitHub Actions CI/CD Pipeline
- [ ] Custom Domain + HTTPS

## Detaillierte Setup-Dokumentation

→ Siehe [SETUP.md](./SETUP.md)
