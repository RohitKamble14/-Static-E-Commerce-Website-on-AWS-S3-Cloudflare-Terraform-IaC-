# Static E-Commerce Website on AWS S3 + Cloudflare (Terraform IaC)

This project deploys a static **electronics store website** on **Amazon S3**, fronted by **Cloudflare** for DNS, CDN, and HTTPS, using **Terraform** as Infrastructure as Code.

Live demo during development was hosted at:

> `https://www.rohitswebapp.store`  
> *(Infrastructure has been destroyed to avoid costs; the code and configuration remain reproducible.)*

---

## 🧱 Architecture Overview

**Components:**

- **AWS S3**
  - Hosts static website files (HTML, CSS, JS, images).
  - Configured for *Static Website Hosting* with `index.html` as index & error document.
  - Bucket name matches the domain: `www.rohitswebapp.store`.

- **Cloudflare**
  - Manages DNS for `rohitswebapp.store`.
  - `CNAME` record `www` → S3 **website endpoint**:
    - `www.rohitswebapp.store.s3-website-us-east-1.amazonaws.com`
  - Provides CDN caching & SSL termination (HTTPS).
  - Redirects HTTP → HTTPS at edge.

- **Terraform**
  - Uses both **AWS** and **Cloudflare** providers.
  - Provisions:
    - S3 bucket + website config
    - Bucket policy & public access settings
    - Uploads all static site files from `site/`
    - Cloudflare DNS record for `www`
  - Supports `terraform apply` for deployment and `terraform destroy` for cleanup.

### High-level flow

```text
User → https://www.rohitswebapp.store
       ↓
   Cloudflare (DNS, SSL, CDN)
       ↓
  S3 Website Endpoint (HTTP)
       ↓
  Static files (HTML/CSS/JS) served

```

### What I Learned

- **Configuring S3 static website hosting and bucket policies.**

- **Understanding difference between:**
  - S3 REST endpoint vs Website endpoint.

- **Using Cloudflare as:**
  - DNS manager
  - CDN
  - SSL terminator (Flexible SSL).
  - Managing Infrastructure as Code with Terraform across multiple providers (AWS + Cloudflare).

- **Debugging:**
  - NoSuchBucket on S3 when bucket name ≠ domain.
  - Cloudflare 522 host errors.
  - Incorrect Content-Type causing downloads instead of page render.
  - Nameserver propagation and SSL certificate activation.

## 📸 Screenshots

![s3-bucket](https://github.com/user-attachments/assets/1066c438-b53b-4f40-a4d4-7b3532bf7cf4)

![cloudflare-dns](https://github.com/user-attachments/assets/dcfeb53b-2ceb-49e4-86c7-0e8516a51fee)

![terraform-output](https://github.com/user-attachments/assets/28fae39d-9c15-4e66-b10c-9b527de62eb5)

![website-https](https://github.com/user-attachments/assets/c25e0f3a-759b-4c38-8b06-9cea14119457)

