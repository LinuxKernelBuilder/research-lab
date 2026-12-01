# research-lab

从固定上游提交收集构建入口和许可证文件的 Git 对象 ID，生成可复查的架构研究记录。

运行 `./run.sh > upstream.json`。LFS 用 DocBook 组织版本与包步骤；jhalfs 的 XSL 将命令转换为带断点的 Makefile；Kernel Center 将内核生产、OpenWrt 和证据查询分开。记录锁定提交和每个被研究文件的 blob ID。重新选版时先核对这些上游接口及许可。

## 验证

使用 Ubuntu 24.04。运行 `./test.sh` 执行与 PR 相同的验收。查看 Actions 工件 evidence 获取本次日志、摘要或原始测量结果。

项目原创脚本采用 MIT 许可证。外部软件及被处理的文件保留其上游许可证。

source-kit.sh 从固定 LFS 构建器取得 94 份源码和补丁，保留包内许可证，记录书籍、jhalfs、构建器提交和逐包 SHA-256。设置 LFS_REVISION 并给出新输出路径。EXPECTED_LOCK 可指向已审核的 SHA-256 清单；不一致时终止。
