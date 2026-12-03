# zashboard（固定版本）

OpenClash 的 Web 面板之一。原项目 [Zephyruso/zashboard](https://github.com/Zephyruso/zashboard)
已于 2026-11-27 归档、停止维护。为避免上游删除后固件里的面板失效，
这里固定保存它停更前的最后一次构建，编译时由 `scripts/zashboard.sh`
替换 OpenClash 软件包自带的那一份。

| 项 | 值 |
|---|---|
| 来源分支 | `gh-pages-cdn-fonts`（与 OpenClash 自带更新按钮下载的是同一类构建） |
| 构建提交 | `6a12fbb0d804800f0fc71b192f8183723f53008c` |
| 对应源码 | `main` @ `a35833eec890c2aaa2bfe5f8797892a6998b4c78`（2026-11-27，v3.30.0 之后的最终版本） |
| 许可 | MIT，见同目录 `LICENSE` |

- `dist/`：面板文件，原样保存，不做修改
- `SHA256SUMS`：`dist/` 下每个文件的校验值，编译时逐一核对，不一致即中止

路由器上点 OpenClash 里的「更新面板」仍会去原项目下载；原项目删除后该按钮会失效，
但固件自带的这一份不受影响。
