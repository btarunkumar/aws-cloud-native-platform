# Node React Platform – Kubernetes manifests

This is a starter manifest set for the two-node K3s learning cluster.

## Before applying

1. Confirm both nodes are Ready and have labels:
   - control-plane node: `workload=data`
   - worker node: `workload=applications`
2. Replace `ACCOUNT_ID` in both application Deployments with your AWS account ID.
3. Replace `app.example.com` in `ingress/ingress.yaml` with a domain you control.
4. Replace the email in `ingress/clusterissuer.yaml`.
5. Rotate any password previously exposed in Docker inspection output.
6. Keep `config/secret.yaml` out of Git. The supplied file contains a placeholder only.
7. Create the ECR pull secret in the application namespace (commands below).

## Create namespace and secret

```bash
kubectl apply -f namespace.yaml

kubectl -n node-react-platform create secret generic app-secrets \
  --from-literal=DB_PASSWORD='REPLACE_WITH_A_NEW_STRONG_PASSWORD' \
  --dry-run=client -o yaml | kubectl apply -f -
```

Do not use the example placeholder password. Use the exact same newly rotated password that you set in PostgreSQL and the backend.

## ECR image pull secret

Run on a machine with AWS CLI credentials authorized for ECR. Set the registry to your account and region:

```bash
AWS_REGION=us-east-1
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
ECR_PASSWORD=$(aws ecr get-login-password --region "$AWS_REGION")

kubectl -n node-react-platform create secret docker-registry ecr-registry \
  --docker-server="$ECR_REGISTRY" \
  --docker-username=AWS \
  --docker-password="$ECR_PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -f -

unset ECR_PASSWORD
```

ECR authorization tokens expire after 12 hours. For this lab, recreate the secret when it expires. For a longer-lived production setup, configure node-level ECR credential-provider integration or use an appropriate workload/node identity design.

## Apply application manifests

Apply in this order after cert-manager/ingress setup is complete:

```bash
kubectl apply -f config/configmap.yaml
kubectl apply -f database/postgres-pvc.yaml
kubectl apply -f database/postgres-service.yaml
kubectl apply -f database/postgres-statefulset.yaml
kubectl apply -f redis/redis-service.yaml
kubectl apply -f redis/redis-statefulset.yaml
kubectl apply -f backend/service.yaml
kubectl apply -f backend/deployment.yaml
kubectl apply -f frontend/service.yaml
kubectl apply -f frontend/deployment.yaml
```

Then configure DNS, apply the ClusterIssuer and Ingress:

```bash
kubectl apply -f ingress/clusterissuer.yaml
kubectl apply -f ingress/ingress.yaml
```

## Validation

```bash
kubectl get all -n node-react-platform
kubectl get pvc -n node-react-platform
kubectl get ingress -n node-react-platform
kubectl get certificate,certificaterequest,order,challenge -n node-react-platform
```

## Important lab limitations

- `local-path` PVCs are node-local. PostgreSQL is pinned to the data/control-plane node; Redis is pinned to the application worker. This is a learning setup, not highly available storage.
- Back up PostgreSQL before deleting or rebuilding the cluster. PVCs do not migrate Docker named-volume data automatically.
- The frontend routing assumes the React application calls its API using a relative `/api` URL. Confirm this in the frontend build/config before testing ingress.
- The backend readiness probe uses a TCP check because only `/api/health/live` was confirmed from the Docker healthcheck. Replace it with a dedicated readiness endpoint when the application exposes one.
- The separate Docker `app-worker` container has not been represented as a Kubernetes workload because its command/role has not yet been verified.
- This two-node K3s cluster is a production-style learning lab, not a production HA cluster.
