import type { NextConfig } from "next";
import { execFileSync } from "node:child_process";
import { resolve } from "node:path";

const verified = execFileSync(process.execPath, [
  resolve(process.cwd(), "../scripts/verify-firebase.mjs"), "web",
], { encoding: "utf8" }).trim();

const nextConfig: NextConfig = {
  output: "export",
  trailingSlash: true,
  env: { NEXT_PUBLIC_FOODFLOW_CONFIG: verified },
};

export default nextConfig;
