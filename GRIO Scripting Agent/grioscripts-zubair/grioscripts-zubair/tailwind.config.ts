import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  darkMode: "class",
  theme: {
    extend: {
      colors: {
        // Apple Dark-Mode Core Tokens
        canvas: "#121212",
        surface: "#1C1C1C",
        elevated: "#242424",
        borderSubtle: "#303031",
        borderHover: "#454546",
        textPrimary: "#F5F5F7",
        textSecondary: "#86868B",
        textTertiary: "#515154",
        accentBlue: "#1D8CD8",
        accentBlueHover: "#1877B8",
        accentBlueSubtle: "rgba(29, 140, 216, 0.15)",

        // Status Accents
        statusSuccess: "#30D158",
        statusWarning: "#FFD60A",
        statusDanger: "#FF453A",

        // Platform Brand Colors (Direct Keys)
        reddit: "#FF4500",
        x: "#FFFFFF",
        instagram: "#E1306C",
        quora: "#B92B27",
        youtube: "#FF0000",
        tiktok: "#00F2FE",
        linkedin: "#0A66C2",
        hackerNews: "#FF6600",
        indieHackers: "#0E2439",
        productHunt: "#DA552F",
        betalist: "#000000",
        medium: "#00AB6C",
        threads: "#FFFFFF",
        facebook: "#1877F2",

        // Platform Grouping
        platform: {
          reddit: "#FF4500",
          x: "#FFFFFF",
          instagram: "#E1306C",
          quora: "#B92B27",
          youtube: "#FF0000",
          tiktok: "#00F2FE",
          linkedin: "#0A66C2",
          hackerNews: "#FF6600",
          indieHackers: "#0E2439",
          productHunt: "#DA552F",
          betalist: "#000000",
          medium: "#00AB6C",
          threads: "#FFFFFF",
          facebook: "#1877F2",
        },
      },
      borderRadius: {
        card: "14px",
        button: "10px",
        input: "10px",
        chip: "6px",
        pill: "9999px",
      },
      fontFamily: {
        sans: [
          "Inter",
          "-apple-system",
          "BlinkMacSystemFont",
          "'SF Pro Text'",
          "system-ui",
          "sans-serif",
        ],
      },
      keyframes: {
        shimmer: {
          "0%": { backgroundPosition: "-200% 0" },
          "100%": { backgroundPosition: "200% 0" },
        },
      },
      animation: {
        shimmer: "shimmer 2s infinite linear",
      },
    },
  },
  plugins: [],
};

export default config;
