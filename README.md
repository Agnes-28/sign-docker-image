- Create ECR repo
- Create asymetric KMS key and export the public key with the command:

```bash
aws kms get-public-key \
  --key-id KMS_KEY_ID \
  --region eu-west-2 \
  --output text --query PublicKey | base64 -d | openssl ec -pubin -inform DER
```

- Create EC2 instance with public IP, and with kind installed, and create a K8s cluster (use bash)
- Attach instance profile to the instance to allow ECR raed access
- Create OIDC role for GitHub Actions
- Install helm in the EC2
- Create kind cluster
- Install kyverno in the cluster

```bash
helm repo add kyverno https://kyverno.github.io/kyverno/
helm repo update
helm install kyverno kyverno/kyverno -n kyverno --create-namespace
```
- apply the cluster policy
- apply CronJob manifests and trigger immediately:

```bash
kubectl create job --from=cronjob/ecr-cred-sync ecr-cred-sync-init -n kyverno
```
- patch kyverno and default namespace service accounts:

```bash
kubectl patch serviceaccount kyverno-admission-controller -n kyverno \
  -p '{"imagePullSecrets": [{"name": "ecr-registry-secret"}]}'

kubectl patch serviceaccount default -n default \
  -p '{"imagePullSecrets": [{"name": "ecr-registry-secret"}]}'
```
- prepare 2 GitHub Actions to push 2 images of the app - one signed and the other unsigned
- Prepare manifest files - 2 deployment for sample app (one using sined image and the other unsigned)
- apply the manifests - the unsigned first, then the signed
- Try tampering with the signed image and see

// Next to do step by step
* create iam roles for all 3 CI pipelines manually. Use placeholders in policy e.g KMS-KEY-ID, if necessary until resources are created
* Fill in CI secrets/ varialbles if available (all available except KMS ARN)
* Run infra pipeline
* Fetch ARNs and IDs, update OIDC roles (where necessary) and CI vars
* Run the other 2 CI pipelines
* SSH into EC2, create 2 clusters, install kyverno in them, and clone Git repo
* Fetch KMS public key and edit kyverno manifest before applying in both clusters
* Start cron job and patch services accounts - default and kyverno in both clusters
* Apply rest of manifests, one for each cluster
* Observe the outcome
* Destroy all resources using local terminal