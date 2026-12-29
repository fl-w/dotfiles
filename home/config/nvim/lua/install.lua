-- install a mason package in the background, then call ready().
-- does nothing when offline, or when this machine can't run the package.
local needs = { npm = 'npm', pypi = 'python3' }

return function(name, ready)
  local registry = require 'mason-registry'
  registry.refresh(vim.schedule_wrap(function()
    if not registry.has_package(name) then return end
    local pkg = registry.get_package(name)
    local tool = needs[pkg.spec.source.id:match '^pkg:(%w+)/']
    if tool and vim.fn.executable(tool) == 0 then return end
    if pkg:is_installing() or not pkg:is_installable() then return end

    pkg:install({}, vim.schedule_wrap(function(ok)
      if ok then ready() end
      vim.notify(ok and 'installed ' .. name or 'could not install ' .. name .. ', see :Mason', vim.log.levels[ok and 'INFO' or 'WARN'])
    end))
  end))
end
