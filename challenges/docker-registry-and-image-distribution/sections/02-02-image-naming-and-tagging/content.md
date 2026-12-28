## Image Naming and Tagging

A full Docker image reference has four parts:

```text
<registry-host>/<namespace>/<repository>:<tag>
localhost:5000 /  platform /   alpine   : v1
```

If you omit `<registry-host>`, Docker assumes `docker.io`. If you omit `<tag>`, Docker assumes `:latest`.

---

## 1. Tagging Images with `docker tag`

`docker tag` does **not** copy image data—it creates a new alias pointing to the exact same local image ID:

```bash
docker tag alpine:3.18.5 localhost:5000/platform/alpine:v1
```

Both `alpine:3.18.5` and `localhost:5000/platform/alpine:v1` share the same `Id`.

---

## 2. Why Versioned Tags Beat `:latest`

`:latest` is a mutable tag that silently changes over time. In production, always use explicit version tags (such as `1.2.0` or git commit SHAs) so deployments are reproducible and easy to roll back.

---

## Lab Tasks

### Task 1: Inspect image references (`dkr-inspect-image-references`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-image-references
   ```

2. An image tagged `localhost:5000/team/app:1.0.0` exists locally. Inspect its `Id` and `RepoTags`.
3. Write the image `Id` and tag to `$HOME/reg-labs/ref_info.txt`:
   ```text
   id=<image-id>
   tag=localhost:5000/team/app:1.0.0
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Tag images for registry (`dkr-tag-images-for-registry`)

1. Start the lab:

   ```bash
   tld start dkr-tag-images-for-registry
   ```

2. Create a new tag `localhost:5000/platform/alpine:v1` pointing to `alpine:3.18.5`.
3. Verify both references share the same image `Id`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Use versioned image tags (`dkr-use-versioned-image-tags`)

1. Start the lab:

   ```bash
   tld start dkr-use-versioned-image-tags
   ```

2. `reg-svc:latest` exists locally. Tag it with explicit version tags `reg-svc:1.2.0` and `reg-svc:1.2`.
3. Remove the mutable `reg-svc:latest` tag.
4. Validate your solution:

   ```bash
   tld check
   ```

