# ShellCrash 1.9.4（iKuai 自维护版）

基于上游 [juewuy/ShellCrash](https://github.com/juewuy/ShellCrash) 的 `1.9.4`（tag `1.9.4`，提交 `0b7f7161b0e71d9930c43190f46325bfa4aa426e`，2026-02-15）的自维护快照，面向 iKuai 路由器使用。

当前版本：`v1.5.1`（上游 `1.9.4`）

## iKuai 持久化目录（实测）

- `/etc/log`：磁盘分区 `/dev/sda5`（测试机 VM300 8G 盘：7.7G 容量、7.3G 可用）——**安装目录选这里**，实际 `CRASHDIR=/etc/log/ShellCrash`
- `/etc/mnt`：磁盘分区 `/dev/sda3`，仅 43M（可用 38.6M），iKuai 自用（`audit/ bak/ data/ ikuai/`），不要占用
- `/`：`root=/dev/ram0` 的 initrd 内存盘（120M），重启还原；`/tmp` 是 tmpfs

## 环境

- iKuai（x86_64，busybox，root，SSH 可用）
- 能访问 `zrco.cc`（镜像；安装、内核、规则下载都走它，无需访问 GitHub）
- 安装目录 `CRASHDIR=/etc/log/ShellCrash`

## 在线安装（zrco 镜像，国内可用）

```sh
export url='https://zrco.cc/gh/syksu/shellcrash-own/main'
sh -c "$(curl -kfsSl $url/install.sh)" && . /etc/profile
```

或者（wget）：

```sh
export url='https://zrco.cc/gh/syksu/shellcrash-own/main'
wget -q --no-check-certificate -O /tmp/install.sh $url/install.sh && sh /tmp/install.sh && . /etc/profile
```

安装时：

- 选一个别名（如 `1` = `crash`）
- **安装目录选 `5`（手动设置安装目录），输入 `/etc/log`** → 实际安装到 `/etc/log/ShellCrash`

> `install.sh` 里已把默认 `url` 设为本仓库的 zrco 镜像地址；不设 `export url` 也可以直接用上述链接。GitHub 可直连的环境仍可手动 `export url=https://raw.githubusercontent.com/syksu/shellcrash-own/main`。

## 本地安装（release 压缩包）

1. 上传 `ShellCrash-own-<版本>.tar.gz` 到 `/tmp` 并解包：

```sh
mkdir -p /tmp/SC_tmp
tar -xzf ShellCrash-own-1.5.1.tar.gz -C /tmp/SC_tmp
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


## 维护 API（非交互，JSON）

`$CRASHDIR/api.sh`（也可用 `sc -a ...` 调用）：

```sh
api.sh status                        # 运行状态/版本/内核/端口/update_url
api.sh version                       # 版本 + 内核
api.sh start | stop | restart        # 服务控制
api.sh config get <key>              # 读配置
api.sh config set <key> <value>      # 写配置
api.sh config list                   # 全部配置（JSON）
api.sh proxies                       # 内核 clash API /proxies 原样输出
api.sh select <group> <node>         # 切换策略组节点
api.sh test [url]                    # 经混合端口连通性测试（默认 google generate_204）
api.sh log [n]                       # 最近 n 行 ShellCrash.log
api.sh task <func> [args...]         # 调 task/task.sh 的函数（update_core/update_mmdb 等）
api.sh update check                  # 检查脚本新版本
api.sh update scripts                # 在线更新管理脚本（会跑 init.sh）
```

## 维护范围

- 保留：`scripts/`（基于上游 1.9.4 的运行时脚本，已改为自指本仓库）、`rules/`、`public/`、`install.sh`、`version`、`LICENSE.txt`
- 保留上游 `ShellCrash.tar.gz` 作为安装包基线（`deploy/build-release.sh` 用它重建 release）
- `bin/` 只保留 **x86_64（amd64）** 所需文件：
  - 内核：`bin/meta/`、`bin/singboxp/`、`bin/singboxr/` 下的 `*-amd64.tar.gz`
  - 数据：`bin/geodata/`、`bin/dashboard/`、`bin/fix/`、`bin/clashfm.tar.gz`、`bin/version`、`bin/release_version`
  - 移除其它架构及 `hfs.exe`
- 移除：`docker/`、`Dockerfile`、`.github/`（上游 CI 与自动发布）
- `install.sh` 默认安装源、`servers.list`、各更新/规则 URL 全部改为 zrco 镜像：`https://zrco.cc/gh/syksu/shellcrash-own/main`（国内网络可直连，不依赖 GitHub）
- 版本号改为自维护版本 `1.9.4-own-1.5.1`（`version` / `bin/version`）；移除上游才能提供的 clashpre 选项与公共 TG 机器人
- **内核与数据下载全部走本仓库**：安装时 `init.sh` 会把 `update_url` 设为 `$url`（zrco 镜像）；`get_bin` 从 `$update_url/bin/...` 取 Mihomo / SingBoxR / SingBox 内核、geodata、面板、证书，分支固定 `main`
- **iKuai 适配依赖上游自带逻辑（不改脚本）**：
  - 安装目录应选持久分区 **`/etc/log/ShellCrash`**（iKuai 的 `/` 是 initrd 内存盘，`/etc/log` 才是磁盘分区）
  - 上游 `init.sh` 检测 `/bin/ash` 后会把入口脚本 shebang 批量改为 `/bin/ash`
  - 无 systemd/procd 的环境会自动启用**保守模式**，并由 cron 守护（`start_legacy_wd.sh`）
  - **iKuai 持久化启动钩子（通用口子）**：镜像的 `/etc/oemrc` 在 `boot_end` 时若存在 `/etc/log/boot.sh` 就执行；`/etc/profile` 若存在 `/etc/log/profile.sh` 就 source。SC 的 `init.sh` 在 iKuai 上安装/更新时会写这两个文件（启动 `start.sh init`、写 `sc` 别名 / `CRASHDIR`）。ISO 本身不含任何 SC 内容

## 构建与发布

```sh
bash deploy/build-release.sh 1.5.1
```

产物：

- `release/ShellCrash-own-1.5.1.tar.gz`
- `release/SHA256SUMS-1.5.1`

## 校验

- `deploy/build-release.sh` 从 `ShellCrash.tar.gz` 基线叠加本仓库 `scripts/`、`public/*.list`、规则 providers 列表与 `version`，再重新生成根 `ShellCrash.tar.gz`
- 所有下载地址（安装、脚本更新、内核、geodata、规则）均指向 `zrco.cc` 镜像或本仓库文件
- iKuai 适配在测试机 VM300 验证：`/bin/ash` shebang、保守模式、cron 守护、Tproxy 代理测试

## 许可

沿用上游 GPL-3.0，全文见 [`LICENSE.txt`](LICENSE.txt)。修改说明见 [`NOTICE.md`](NOTICE.md)，基线信息见 [`UPSTREAM.md`](UPSTREAM.md)。
