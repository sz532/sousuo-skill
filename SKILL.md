---
name: sousuo
description: "Web search skill — 双后端搜索 (ddgs + Tavily)。支持中英文搜索、高级运算符、多引擎切换。"
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [Search, Web, ddgs, DuckDuckGo, Tavily, 搜索, 双后端]
    related_skills: [arxiv, blogwatcher]
---

# Sousuo — 双后端网络搜索

Hermes 配置了双后端搜索：**ddgs (DuckDuckGo)** 负责搜索，**Tavily** 负责网页提取。

## 架构

| 功能 | 后端 | 说明 |
|------|------|------|
| 搜索 (`web_search`) | **ddgs** | DuckDuckGo 搜索引擎，免费，无需 API Key |
| 提取 (`web_extract`) | **Tavily** | 网页内容提取，需要 `TAVILY_API_KEY` |

配置文件：Hermes 配置中的 `web` 部分：
```yaml
web:
  backend: ddgs
  search_backend: ddgs
  extract_backend: tavily
```

## 搜索用法

直接用 `web_search` 工具，Hermes 自动走 ddgs 后端：

```
web_search(query="搜索内容", limit=5)
```

### 支持的高级运算符

| 运算符 | 示例 | 说明 |
|--------|------|------|
| `site:` | `site:arxiv.org LLM` | 限定站点 |
| `"精确短语"` | `"chain of thought"` | 精确匹配 |
| `-排除词` | `Python -Java` | 排除关键词 |
| `intitle:` | `intitle:transformer` | 标题搜索 |
| `filetype:` | `filetype:pdf` | 文件类型 |

### 中英文搜索

```python
# 中文搜索
web_search(query="北京天气预报", limit=3)

# 英文搜索
web_search(query="latest AI news 2026", limit=5)

# 学术搜索
web_search(query="site:arxiv.org LLM agent memory", limit=5)

# 精确短语
web_search(query='"mixture of experts" LLM', limit=5)
```

## 网页提取

搜索到结果后，用 `web_extract` 获取网页正文（走 Tavily）：

```python
web_extract(urls=["https://example.com/article"])
```

## 搜索引擎切换

如需临时切换搜索引擎，修改 `config.yaml` 中的 `search_backend`：

| 后端 | 配置值 | 需要 | 国内可用 |
|------|--------|------|----------|
| DuckDuckGo | `ddgs` | 无 | ⚠️ 偶尔不稳定 |
| Tavily | `tavily` | `TAVILY_API_KEY` | ⚠️ 海外服务 |
| Brave Free | `brave-free` | `BRAVE_SEARCH_API_KEY` | ⚠️ 海外服务 |
| SearXNG | `searxng` | 自托管 | ✅ 完全自控 |
| xAI (Grok) | `xai` | `XAI_API_KEY` | ⚠️ 海外服务 |
| Exa | `exa` | `EXA_API_KEY` | ⚠️ 海外服务 |
| Firecrawl | `firecrawl` | `FIRECRAWL_API_KEY` | ⚠️ 海外服务 |

修改后重启 gateway：
```bash
hermes gateway restart
```

## 验证搜索是否正常

```bash
# 测试 ddgs 搜索
python3 -c "
from ddgs import DDGS
results = list(DDGS().text('test query', max_results=3))
for r in results:
    print(r.get('title',''), '->', r.get('href',''))
"
```

## 注意事项

- ddgs 免费、无需 API Key，但 DDG 在国内访问偶尔不稳定
- Tavily 提取需要 API Key，免费额度每月 1000 次
- 如果 ddgs 超时，可临时切换回 `tavily` 作为搜索后端
- SearXNG 自托管方案见 `searxng-docker/` 目录（需 Docker）
