import type { APIRoute } from "astro";
import { getCollection } from "astro:content";

export const GET: APIRoute = async ({ site }) => {
  const base = new URL(import.meta.env.BASE_URL.replace(/\/?$/, "/"), site ?? "https://poixeai.github.io").href;
  const posts = (await getCollection("posts", ({ data }) => !data.draft)).sort(
    (a, b) => +new Date(b.data.pubDatetime) - +new Date(a.data.pubDatetime)
  );
  const lines: string[] = [
    "# Poixe AI Blog",
    "",
    "> Guides and notes from the Poixe AI team on LLM API gateways, Claude Code, Codex CLI, free models and API pricing. Bilingual (English / 中文).",
    "",
    "## Articles",
    "",
  ];
  for (const p of posts) {
    const lang = p.id.startsWith("zh/") ? "zh" : "en";
    const slug = p.id.replace(/^(en|zh)\//, "");
    lines.push(`- [${p.data.title}](${base}posts/${lang}/${slug}/): ${p.data.description} (lang: ${lang})`);
  }
  lines.push("", "## Site", "", `- Home: ${base}`, `- English: ${base}en/`, `- 中文: ${base}zh/`, "");
  lines.push("## Links", "", "- Platform: https://poixe.com", "- Pricing: https://poixe.com/pricing", "- Docs: https://docs.poixe.com", "- Contact: support@poixe.com", "");
  return new Response(lines.join("\n"), { headers: { "Content-Type": "text/plain; charset=utf-8" } });
};
