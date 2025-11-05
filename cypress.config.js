const { defineConfig } = require("cypress");

module.exports = defineConfig({
  e2e: {
    baseUrl: "http://localhost:3000", // your API base
    video: true, // enable video recording
    videosFolder: "cypress/videos", // where videos will be saved
    supportFile: false, // optional if not using support
  },

  component: {
    devServer: {
      framework: "react",
      bundler: "webpack",
    },
  },
});
