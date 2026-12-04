# zashboard（固定版本）

OpenClash 的 Web 面板之一。原项目 [Zephyruso/zashboard](https://github.com/Zephyruso/zashboard)
最后一次提交在 2026-11-27，仓库于 2026-12-02 归档、停止维护。为避免上游删除后固件里的面板失效，
这里固定保存它 2026-11-27 的最终构建。编译时由 `scripts/zashboard.sh` 写入
OpenClash 软件包的面板目录（`root/usr/share/openclash/ui/zashboard`），替换自带的旧版；
软件包里找不到 `ui` 这一层目录时，改为通过 `files/` 放入固件。

| 项 | 值 |
|---|---|
| 来源分支 | `gh-pages-cdn-fonts`（与 OpenClash 自带更新按钮下载的是同一类构建） |
| 构建提交 | `6a12fbb0d804800f0fc71b192f8183723f53008c` |
| 对应源码 | `main` @ `a35833eec890c2aaa2bfe5f8797892a6998b4c78`（2026-11-27，v3.30.0 之后的最终版本） |
| 许可 | MIT，见同目录 `LICENSE` |

- `dist/`：面板文件，原样保存，不做修改
- `SHA256SUMS`：`dist/` 下每个文件的校验值。编译时核对文件集合和内容，多一个、少一个或改动任何一个即中止

路由器上点 OpenClash 里的「更新面板」仍会去原项目下载；原项目删除后该按钮会失效，
但固件自带的这一份不受影响。
