# ShellCrash 1.9.4（iKuai 自维护版）

基于上游 [juewuy/ShellCrash](https://github.com/juewuy/ShellCrash) 的 `1.9.4`（tag `1.9.4`，提交 `0b7f7161b0e71d9930c43190f46325bfa4aa426e`，2026-02-15）的自维护快照，面向 iKuai 路由器使用。

当前版本：`v1.0.0`（上游 `1.9.4`）

## 维护范围

- 保留：`scripts/`（ShellCrash 运行时脚本）、`rules/`、`public/`、`install.sh`、`version`、`LICENSE.txt`
- 保留上游 `ShellCrash.tar.gz` 作为安装包基线
- 移除：`bin/`（各平台内核/面板/geodata 二进制，体积大，运行时按需下载）、`docker/`、`Dockerfile`、`.github/`（上游 CI 与自动发布）
- **iKuai 适配依赖上游自带逻辑，不改运行时代码**：
  - 安装目录应选持久分区 **`/etc/log/ShellCrash`**（iKuai 的 `/` 是 initrd 内存盘，`/etc/log` 才是磁盘分区）
  - 上游 `init.sh` 检测 `/bin/ash` 后会把入口脚本 shebang 批量改为 `/bin/ash`
  - 无 systemd/procd 的环境会自动启用**保守模式**，并由 cron 守护（`start_legacy_wd.sh`）

## 环境

- iKuai（x86_64，busybox，root，SSH 可用）
- 需要外网（下载内核与规则）
- 安装目录 `CRASHDIR=/etc/log/ShellCrash`

## 安装（iKuai）

1. 上传 release 的 `ShellCrash-own-<版本>.tar.gz` 到 `/tmp` 并解包：

```sh
mkdir -p /tmp/SC_tmp
tar -xzf ShellCrash-own-1.0.0.tar.gz -C /tmp/SC_tmp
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

> 注意：不要装到 `/tmp`、`/etc` 等内存位置（重启会丢）。`/etc/log` 是 iKuai 的磁盘分区。

## 构建与发布

```sh
bash deploy/build-release.sh 1.0.0
```

产物：

- `release/ShellCrash-own-1.0.0.tar.gz`
- `release/SHA256SUMS-1.0.0`

## 校验

- 本仓库 `scripts/` 与上游 `1.9.4` 的 `scripts/` 一致（`diff -r` 为空），运行时无改动
- 上游 `init.sh` 的 iKuai 适配已在真机验证（主路由 `/etc/log/ShellCrash`：入口脚本 shebang=`/bin/ash`、保守模式启动、cron 守护）
- `ShellCrash.tar.gz` 基线来自上游 tag `1.9.4`

## 许可

沿用上游 GPL-3.0，全文见 [`LICENSE.txt`](LICENSE.txt)。修改说明见 [`NOTICE.md`](NOTICE.md)，基线信息见 [`UPSTREAM.md`](UPSTREAM.md)。
