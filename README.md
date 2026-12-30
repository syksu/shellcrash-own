# ShellCrash 1.9.4（iKuai 自维护版）

基于上游 [juewuy/ShellCrash](https://github.com/juewuy/ShellCrash) 的 `1.9.4`（tag `1.9.4`，提交 `0b7f7161b0e71d9930c43190f46325bfa4aa426e`，2026-02-15）的自维护快照，面向 iKuai 路由器使用。

当前版本：`v1.2.2`（上游 `1.9.4`）

## 维护范围

- 保留：`scripts/`（基于上游 1.9.4 的运行时脚本，已改为自指本仓库）、`rules/`、`public/`、`install.sh`、`version`、`LICENSE.txt`
- 保留上游 `ShellCrash.tar.gz` 作为安装包基线（`deploy/build-release.sh` 用它重建 release）
- `bin/` 只保留 **x86_64（amd64）** 所需文件：
  - 内核：`bin/meta/`、`bin/singboxp/`、`bin/singboxr/` 下的 `*-amd64.tar.gz`
  - 数据：`bin/geodata/`、`bin/dashboard/`、`bin/fix/`、`bin/clashfm.tar.gz`、`bin/version`、`bin/release_version`
  - 移除其它架构及 `hfs.exe`
- 移除：`docker/`、`Dockerfile`、`.github/`（上游 CI 与自动发布）
- `install.sh` 默认安装源、`servers.list`、各更新/帮助/规则 URL 全部改为本仓库 `https://raw.githubusercontent.com/syksu/shellcrash-own/main`
- 版本号改为自维护版本 `1.9.4-own-1.2.2`（`version` / `bin/version`）；移除上游才能提供的 clashpre 选项与公共 TG 机器人
- **内核与数据下载全部走本仓库**：安装时 `init.sh` 会把 `update_url` 设为 `$url`（本仓库 GitHub raw）；`get_bin` 从 `$update_url/bin/...` 取 Mihomo / SingBoxR / SingBox 内核、geodata、面板、证书，分支固定 `main`
- **iKuai 适配依赖上游自带逻辑（不改脚本）**：
  - 安装目录应选持久分区 **`/etc/log/ShellCrash`**（iKuai 的 `/` 是 initrd 内存盘，`/etc/log` 才是磁盘分区）
  - 上游 `init.sh` 检测 `/bin/ash` 后会把入口脚本 shebang 批量改为 `/bin/ash`
  - 无 systemd/procd 的环境会自动启用**保守模式**，并由 cron 守护（`start_legacy_wd.sh`）

## iKuai 持久化目录（实测）

- `/etc/log`：磁盘分区 `/dev/sda5`（测试机 VM300 8G 盘：7.7G 容量、7.3G 可用）——**安装目录选这里**，实际 `CRASHDIR=/etc/log/ShellCrash`
- `/etc/mnt`：磁盘分区 `/dev/sda3`，仅 43M（可用 38.6M），iKuai 自用（`audit/ bak/ data/ ikuai/`），不要占用
- `/`：`root=/dev/ram0` 的 initrd 内存盘（120M），重启还原；`/tmp` 是 tmpfs

## 环境

- iKuai（x86_64，busybox，root，SSH 可用）
- 可访问 GitHub（首次安装、下载内核与规则时需要）
- 安装目录 `CRASHDIR=/etc/log/ShellCrash`

## 在线安装（GitHub 直链）

```sh
export url='https://raw.githubusercontent.com/syksu/shellcrash-own/main'
sh -c "$(curl -kfsSl $url/install.sh)" && . /etc/profile
```

或者（wget）：

```sh
export url='https://raw.githubusercontent.com/syksu/shellcrash-own/main'
wget -q --no-check-certificate -O /tmp/install.sh $url/install.sh && sh /tmp/install.sh && . /etc/profile
```

安装时：

- 选一个别名（如 `1` = `crash`）
- **安装目录选 `5`（手动设置安装目录），输入 `/etc/log`** → 实际安装到 `/etc/log/ShellCrash`

> `install.sh` 里已把默认 `url` 设为本仓库的 GitHub raw 地址；不设 `export url` 也可以直接用上述链接。

## 本地安装（release 压缩包）

1. 上传 `ShellCrash-own-<版本>.tar.gz` 到 `/tmp` 并解包：

```sh
mkdir -p /tmp/SC_tmp
tar -xzf ShellCrash-own-1.2.2.tar.gz -C /tmp/SC_tmp
```

2. 初始化（指定持久目录）：

```sh
cd /tmp/SC_tmp
CRASHDIR=/etc/log/ShellCrash sh init.sh
```

3. 进入菜单：

```sh
sh /etc/log/ShellCrash/menu.sh
```

## 构建与发布

```sh
bash deploy/build-release.sh 1.2.2
```

产物：

- `release/ShellCrash-own-1.2.2.tar.gz`
- `release/SHA256SUMS-1.2.2`

## 校验

- `scripts/` 与上游 `1.9.4` 的 `scripts/` 一致（`diff -r` 为空），运行时无改动
- release tar 与上游 `ShellCrash.tar.gz` 解出内容一致（基线时 diff 0）
- iKuai 适配（`/bin/ash` shebang、保守模式、cron 守护）已在真机验证（主路由 `/etc/log/ShellCrash`）

## 许可

沿用上游 GPL-3.0，全文见 [`LICENSE.txt`](LICENSE.txt)。修改说明见 [`NOTICE.md`](NOTICE.md)，基线信息见 [`UPSTREAM.md`](UPSTREAM.md)。
