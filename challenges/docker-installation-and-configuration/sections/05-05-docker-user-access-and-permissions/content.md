## Docker User Access and Permissions

By default, `/var/run/docker.sock` is owned by `root:docker` with `0660` permissions. That means only `root` and members of the `docker` group can run `docker` commands without `sudo`.

---

## 1. Granting Non-Root Access via the `docker` Group

To allow a non-root user (for example, `devops`) to run Docker commands without `sudo`, add them to the `docker` group:

```bash
sudo usermod -aG docker devops
```

Verify group membership with:

```bash
id -nG devops
```

> **Security warning:** Membership in the `docker` group grants **root-equivalent** privileges on the host, because any user who can talk to `/var/run/docker.sock` can start a container with `--privileged` or bind-mount `/` into a container. Only grant `docker` group membership to trusted users, or consider Rootless Docker for untrusted multi-user hosts.

---

## 2. Inspecting `/var/run/docker.sock` Permissions

You can inspect the exact octal permissions and ownership of `/var/run/docker.sock` with `stat`:

```bash
stat -c '%a %U:%G' /var/run/docker.sock
```

Typical output is `660 root:docker`. If permissions are overly permissive (such as `666`), any local user on the system can control the Docker daemon.

---

## Lab Tasks

### Task 1: Configure Docker group access (`dkr-configure-docker-group-access`)

1. Start the lab:

   ```bash
   tld start dkr-configure-docker-group-access
   ```

2. A local user named `devops` exists on the system. Add `devops` to the `docker` group.
3. Verify `devops` is a member of the `docker` group.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate Docker socket permissions (`dkr-investigate-docker-socket-permissions`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-docker-socket-permissions
   ```

2. Inspect the octal permissions and `user:group` ownership of `/var/run/docker.sock`.
3. Save the permissions and ownership to `$HOME/docker-install/socket_perms.txt` in `key=value` format:
   ```text
   perms=<octal-permissions>
   owner=<user>:<group>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

