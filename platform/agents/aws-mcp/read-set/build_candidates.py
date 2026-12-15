import json,urllib.request,re,hashlib,sys,time
W1=[("s3","s3"),("sso","sso"),("sts","sts"),("bedrock-runtime","bedrock"),("secrets-manager","secretsmanager"),("sqs","sqs"),("lambda","lambda"),("dynamodb","dynamodb"),("cognito-identity","cognito-identity"),("ssm","ssm"),("kms","kms"),("sesv2","ses"),("cloudwatch-logs","logs"),("cloudwatch","cloudwatch"),("cloudfront","cloudfront"),("sns","sns"),("ecs","ecs"),("sso-oidc","sso-oauth"),("cognito-identity-provider","cognito-idp"),("iam","iam"),("ec2","ec2"),("ses","ses"),("firehose","firehose"),("ecr","ecr"),("eventbridge","events")]
svc={s['service']:s for s in json.load(open(sys.argv[1]))}
deny=set(l.strip() for l in open(sys.argv[2]) if l.strip())
FLAG=re.compile(r'(Secret|Password|Token|Credential|Decrypt|Encrypt|Download|Export|Invoke|Query|Scan|Select|Receive|Content|Object|Data|Url|PublicKey|KeyMaterial|Value|Session|Authoriz|Message|Record|Item|Document|Parameter|Log|Text|Body|Code|Config$|Policy|Certificate|Console|Screenshot)')
out={}; seen=set(); tot=[0,0,0,0]
for client,p in W1:
    if p in seen: continue
    seen.add(p)
    if p not in svc: print("NO SUCH PREFIX",p); continue
    for t in range(4):
        try:
            d=json.load(urllib.request.urlopen(urllib.request.Request(svc[p]['url'],headers={'User-Agent':'curl/8'}),timeout=30)); break
        except Exception as e: time.sleep(3)
    acts=d['Actions']; rows=[]
    for a in acts:
        pr=a.get('Annotations',{}).get('Properties')
        if pr is None: lvl='unannotated'
        elif pr.get('IsList'): lvl='List'
        elif pr.get('IsWrite') or pr.get('IsPermissionManagement') or pr.get('IsTaggingOnly'): continue
        else: lvl='Read'
        full=f"{p}:{a['Name']}"
        rows.append((full,lvl,full in deny, bool(FLAG.search(a['Name']))))
    out[p]={'name':d.get('ServiceName') or svc[p]['serviceName'],'total':len(acts),'rows':rows}
    c=[r for r in rows if not r[2]]
    tot[0]+=len(acts); tot[1]+=len(rows); tot[2]+=len(c); tot[3]+=sum(len(r[0])+3 for r in c)
    print(f"{p:18} actions {len(acts):4}  list/read {len(rows):4}  denied {sum(r[2] for r in rows):3}  candidates {len(c):4}  flagged {sum(r[3] for r in c):4}  unannot {sum(r[1]=='unannotated' for r in rows)}")
print("TOTAL actions",tot[0],"list/read",tot[1],"candidates",tot[2],"chars",tot[3])
json.dump(out,open(sys.argv[3],'w'))
print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest()[:16], len(svc))
