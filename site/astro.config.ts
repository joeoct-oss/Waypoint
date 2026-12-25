//
//  astro.config.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import sitemap from "@astrojs/sitemap";
import tailwindcss from "@tailwindcss/vite";
import { defineConfig, fontProviders } from "astro/config";

import { site } from "./src/config/site";
import { isListed } from "./src/docc/listed";
import checkLinks from "./integrations/check-links";

const fonts = "./src/assets/fonts";

export default defineConfig({
  site: site.address,
  trailingSlash: "always",
  prefetch: { prefetchAll: true, defaultStrategy: "hover" },
  // The site's three typefaces: one variable file each, Latin only, served from the site.
  fonts: [
    {
      provider: fontProviders.local(),
      name: "Inter",
      cssVariable: "--font-inter",
      options: {
        variants: [
          { src: [`${fonts}/inter-latin-variable.woff2`], weight: "100 900", style: "normal" },
        ],
      },
    },
    {
      provider: fontProviders.local(),
      name: "Unbounded",
      cssVariable: "--font-unbounded",
      options: {
        variants: [
          { src: [`${fonts}/unbounded-latin-variable.woff2`], weight: "200 900", style: "normal" },
        ],
      },
    },
    {
      provider: fontProviders.local(),
      name: "JetBrains Mono",
      cssVariable: "--font-jetbrains-mono",
      options: {
        variants: [
          {
            src: [`${fonts}/jetbrains-mono-latin-variable.woff2`],
            weight: "100 800",
            style: "normal",
          },
        ],
      },
    },
  ],
  integrations: [sitemap({ filter: isListed }), checkLinks()],
  vite: { plugins: [tailwindcss()] },
});
