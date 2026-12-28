## Pulling and Pushing Images

Once an image is tagged with a registry host (such as `localhost:5000/app/worker:1.0`), you can distribute it with `docker push` and retrieve it on any machine with `docker pull`.

---

## 1. Pulling Images (`docker pull`)

```bash
docker pull localhost:5000/demo/alpine:3.18.5
```

Docker contacts the registry's v2 API, downloads the manifest, and pulls only the layer blobs that are not already stored locally.

---

## 2. Pushing Images (`docker push`)

```bash
docker tag alpine:3.18.5 localhost:5000/app/worker:1.0
docker push localhost:5000/app/worker:1.0
```

You can verify what tags exist in a local Registry v2 server with `curl`:

```bash
curl -s http://localhost:5000/v2/app/worker/tags/list | jq .
```

---

## 3. Retagging and Republishing

When promoting or releasing an updated version of an image, tag the image with the new version (`1.1`) and push it alongside `1.0`. Because the underlying layers haven't changed, the registry skips re-uploading existing blobs (`Layer already exists`).

---

## Lab Tasks

### Task 1: Pull images from registry (`dkr-pull-images-from-registry`)

1. Start the lab:

   ```bash
   tld start dkr-pull-images-from-registry
   ```

2. A local registry is running on `localhost:5000` and hosts `localhost:5000/demo/alpine:3.18.5`.
3. Pull `localhost:5000/demo/alpine:3.18.5` to the local Docker host.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Push images to registry (`dkr-push-images-to-registry`)

1. Start the lab:

   ```bash
   tld start dkr-push-images-to-registry
   ```

2. Tag `alpine:3.18.5` as `localhost:5000/app/worker:1.0` and push it to the local registry at `localhost:5000`.
3. Verify the tag appears in the local registry's tag list for `app/worker`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Retag and republish images (`dkr-retag-and-republish-images`)

1. Start the lab:

   ```bash
   tld start dkr-retag-and-republish-images
   ```

2. `localhost:5000/app/api:1.0` is already published in the local registry at `localhost:5000`.
3. Pull `localhost:5000/app/api:1.0` (if not present locally), tag it as `localhost:5000/app/api:1.1`, and push `localhost:5000/app/api:1.1` to `localhost:5000`.
4. Validate your solution:

   ```bash
   tld check
   ```

