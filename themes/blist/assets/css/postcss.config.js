const themeDir = __dirname + "/../../";

module.exports = {
  plugins: [
    require("tailwindcss")(themeDir + "assets/css/tailwind.config.js"),
    require("autoprefixer")({
      path: [themeDir],
      // Keep Browserslist from looking for usage stats outside the project.
      stats: {},
    }),
  ],
};
