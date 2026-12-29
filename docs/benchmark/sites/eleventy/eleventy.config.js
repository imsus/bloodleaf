export default function (config) {
  config.addPassthroughCopy({ "src/static": "/" });
  config.setQuietMode(true);
  return { dir: { input: "src", output: "_site" }, markdownTemplateEngine: false };
}
