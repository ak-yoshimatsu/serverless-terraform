# terraform-serverless

Terraform によるサーバーレス構成の実装リポジトリ。  
API Gateway HTTP API (v2) + Lambda (Python 3.12) をモジュール分割で管理します。

---

## アーキテクチャ

```md
クライアント
    │
    ▼
API Gateway HTTP API (v2)
    ├─ GET /hello               ──▶ Lambda: hello  (クエリパラメータ)
    └─ GET /users/{id}          ──▶ Lambda: users  (パスパラメータ)
         │
         └─ JWT Authorizer ─── Cognito (enabled = false / 後で有効化)
```

---

## ディレクトリ構成

```md
terraform-serverless/
├── environments/
│   └── dev/
│       ├── main.tf         # モジュール呼び出し・変数
│       ├── providers.tf    # Terraform / AWS プロバイダ設定
│       └── outputs.tf      # 出力値（API URL など）
├── modules/
│   ├── api_gateway/
│   │   ├── main.tf         # HTTP API / Stage / Authorizer / Routes
│   │   ├── variables.tf    # 入力変数
│   │   └── outputs.tf      # 出力値
│   └── lambda/
│       ├── main.tf         # Lambda / IAM Role / CloudWatch Logs
│       ├── variables.tf    # 入力変数（バリデーション付き）
│       └── outputs.tf      # 出力値
├── src/
│   ├── hello/handler.py    # GET /hello ハンドラ
│   └── users/handler.py    # GET /users/{id} ハンドラ
└── .build/                 # ZIP 生成先（git 管理外）
```

---

## デプロイ手順

```bash
# 1. ビルドディレクトリ作成（初回のみ）
mkdir -p .build

# 2. dev 環境へ移動
cd environments/dev

# 3. 初期化
terraform init

# 4. 差分確認
terraform plan

# 5. 適用
terraform apply
```

apply 完了後、以下のような出力が表示されます:

```md
api_endpoint        = "https://xxxxxxxxxx.execute-api.ap-northeast-1.amazonaws.com"
api_url_hello       = "https://xxxxxxxxxx.execute-api.ap-northeast-1.amazonaws.com/hello"
api_url_get_user    = "https://xxxxxxxxxx.execute-api.ap-northeast-1.amazonaws.com/users/{id}"
```

---

## 動作確認

```bash
# GET /hello（クエリパラメータ）
curl "$(terraform output -raw api_url_hello)?name=Akihiro"

# GET /users/{id}（パスパラメータ）
API=$(terraform output -raw api_endpoint)
curl "${API}/users/1"
curl "${API}/users/999"   # → 404
```

---

## JWT 認証の有効化（Cognito 準備後）

`environments/dev/main.tf` の `jwt_authorizer` ブロックを編集します:

```hcl
jwt_authorizer = {
  enabled  = true
  issuer   = "https://cognito-idp.ap-northeast-1.amazonaws.com/<UserPoolId>"
  audience = ["<AppClientId>"]
}
```

認証が必要なルートの `auth_required = true` に変更します:

```hcl
get_user = {
  route_key         = "GET /users/{id}"
  lambda_invoke_arn = module.lambda_users.invoke_arn
  auth_required     = true   # ← ここを変更
}
```

---

## モジュール: `modules/api_gateway` 変数一覧

| 変数 | 型 | デフォルト | 説明 |
| ------ | ---- | ----------- | ------ |
| `service_name` | string | 必須 | サービス名 |
| `env` | string | 必須 | dev/stg/prod |
| `routes` | map(object) | 必須 | ルート定義（route_key, lambda_invoke_arn, auth_required） |
| `jwt_authorizer` | object | enabled=false | JWT Authorizer 設定 |
| `throttling_burst_limit` | number | 100 | バーストスロットリング |
| `throttling_rate_limit` | number | 50 | レートスロットリング (req/s) |
| `cors_allow_origins` | list | ["*"] | CORS 許可オリジン |
| `log_retention_days` | number | 30 | アクセスログ保持日数 |

---

## 次のステップ

- [ ] Cognito User Pool の作成と JWT Authorizer の有効化
- [ ] POST / PUT / DELETE ルートの追加
- [ ] カスタムドメイン設定（`aws_apigatewayv2_domain_name`）
- [ ] WAF の関連付け
- [ ] environments/stg, prod の追加
- [ ] GitHub Actions による CI/CD パイプライン
