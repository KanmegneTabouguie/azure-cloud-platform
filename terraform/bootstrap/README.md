# terraform/bootstrap — remote-state backend (run ONCE, by hand)

Creates the **permanent** Azure Storage Account that holds every *other* dir's tfstate, plus a
`cluster-data` container for the nightly seed/restore dumps. Uses **local state** on purpose (it
can't store its own state in the SA it is creating). Run once; essentially never destroyed.

```bash
cd terraform/bootstrap
# terraform.tfvars (gitignored): subscription_id + a globally-unique storage_account_name
terraform init
terraform apply        # review first — this is permanent

# then wire the other dirs' azurerm backend from the outputs:
terraform output backend_config_hint
```

Foundation + clusters then `terraform init -backend-config="storage_account_name=<SA>" \
-backend-config="resource_group_name=<rg>" -backend-config="container_name=tfstate" \
-backend-config="key=<foundation|primary|secondary>.tfstate"`.

**Cost:** a few cents/month (LRS Standard, tiny blobs). Part of the ~permanent base, not per-session.
