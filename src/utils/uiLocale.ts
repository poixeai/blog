export function getUiLocale(pathname: string): "en" | "zh" {
  return /(^|\/)zh(\/|$)/.test(pathname) ? "zh" : "en";
}
