-- MENU-context script: registers the action-button setting renderer used on Options -> Scripts -> Wayfinder.
local core = require('openmw.core')
local ui = require('openmw.ui')
local async = require('openmw.async')
local menu = require('openmw.menu')
local I = require('openmw.interfaces')

local function register()
  if not (I.Settings and I.Settings.registerRenderer) then
    return
  end
  I.Settings.registerRenderer('wayfinderAction', function(value, set, argument)
    argument = argument or {}
    local tr = core.l10n(argument.l10n or 'Wayfinder')
    local text = tr(argument.label or 'btn_action_open')
    local running = menu.getState() == menu.STATE.Running
    local disabled = argument.disabled or not running
    local box = {
      template = I.MWUI.templates.box,
      content = ui.content({
        {
          template = I.MWUI.templates.padding,
          content = ui.content({
            {
              template = I.MWUI.templates.padding,
              content = ui.content({
                {
                  template = I.MWUI.templates.textNormal,
                  props = { text = text },
                },
              }),
            },
          }),
        },
      }),
    }
    if not disabled then
      box.events = {
        mouseClick = async:callback(function()
          if menu.getState() == menu.STATE.Running then
            set((tonumber(value) or 0) + 1)
          end
        end),
      }
    else
      box = { template = I.MWUI.templates.disabled, content = ui.content({ box }) }
    end
    return box
  end)
end

local ok, err = pcall(register)
if not ok then
  print('[Wayfinder] menu renderer error: ' .. tostring(err))
end

return {}
