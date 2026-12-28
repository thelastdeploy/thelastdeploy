## Docker Image Layers and Build Behavior

Every Dockerfile instruction that modifies the filesystem (`FROM`, `RUN`, `COPY`, `ADD`) adds a new **read-only layer** to the image. Metadata-only instructions (`ENV`, `WORKDIR`, `LABEL`, `EXPOSE`, `CMD`, `ENTRYPOINT`) update the image config without adding filesystem layers.

---

## 1. Inspecting Image History and Layers

Use `docker history` to see every build instruction and its size, and `docker image inspect` to count the actual filesystem layers (`RootFS.Layers`):

```bash
docker history my-image:1.0
docker image inspect my-image:1.0 --format '{{len .RootFS.Layers}}'
```

---

## 2. How `RUN` Instructions Affect Layer Count

- Three separate `RUN` instructions create **three separate filesystem layers**.
- Combining related commands into one `RUN cmd1 && cmd2 && cmd3` creates **one layer**, keeping the image smaller and cleaner (especially when cleaning up temporary files in the same `RUN` step).

---

## Lab Tasks

### Task 1: Inspect Dockerfile image layers (`dkr-inspect-dockerfile-image-layers`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-dockerfile-image-layers
   ```

2. An image named `df-layers-target:1.0` exists locally. Inspect its build history and `RootFS.Layers` count.
3. Save the `RootFS.Layers` count to `$HOME/df-labs/layer_count.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Observe image layer creation (`dkr-observe-image-layer-creation`)

1. Start the lab:

   ```bash
   tld start dkr-observe-image-layer-creation
   ```

2. In `$HOME/df-labs/observe`, write a `Dockerfile` from `alpine:3.18.5` with two separate `RUN` instructions:
   - First `RUN`: creates `/step1.txt` containing `step1`
   - Second `RUN`: creates `/step2.txt` containing `step2`
3. Build the image as `df-observe:1.0` and save its `RootFS.Layers` count to `$HOME/df-labs/observe_layers.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare image layer structures (`dkr-compare-image-layer-structures`)

1. Start the lab:

   ```bash
   tld start dkr-compare-image-layer-structures
   ```

2. Two images exist locally: `df-cmp-multi:1.0` and `df-cmp-single:1.0`. Inspect the `RootFS.Layers` count of each.
3. Write both counts to `$HOME/df-labs/layer_compare.txt`:
   ```text
   multi=<count>
   single=<count>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

