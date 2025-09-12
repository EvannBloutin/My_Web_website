const plugin = require("tailwindcss/plugin")

// Phoenix LiveView variants for loading states
module.exports = plugin(({addVariant}) => {
  addVariant("phx-click-loading", [".phx-click-loading&", ".phx-click-loading &"])
  addVariant("phx-submit-loading", [".phx-submit-loading&", ".phx-submit-loading &"])
  addVariant("phx-change-loading", [".phx-change-loading&", ".phx-change-loading &"])
})
