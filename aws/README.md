# Serving libredel.com from AWS (S3 + CloudFront + Route 53)

Everything runs in **us-east-1** (CloudFront certificates must live there).

## 1. Create the hosted zone and copy existing DNS records
```sh
aws route53 create-hosted-zone --name libredel.com --caller-reference "$(date +%s)"
```
Note the `HostedZoneId` and the four `NameServers` it returns.
**Before switching nameservers**, recreate every record from your current DNS
provider (especially MX/TXT for email) in this zone. The stack creates the
apex/www A and AAAA records itself, so skip those.

## 2. Point the registrar at Route 53
Replace the domain's nameservers at your registrar with the four from step 1.
The ACM certificate in step 3 validates through DNS, so the stack will wait
until delegation has propagated (can take minutes to hours).

## 3. Deploy the stack
```sh
aws cloudformation deploy --region us-east-1 --stack-name libredel-site \
  --template-file aws/site.yaml \
  --parameter-overrides HostedZoneId=<HostedZoneId>
```

## 4. Upload the site
```sh
aws/deploy.sh
```
Check `https://<DistributionDomain>` (stack output) and then https://libredel.com.

## 5. Retire GitHub Pages
After verifying, delete the repo's `CNAME` file and disable Pages in repo
settings. Re-run `aws/deploy.sh` after each change to `main` (or wire it into
a GitHub Actions workflow using OIDC; ask and I'll add it).
