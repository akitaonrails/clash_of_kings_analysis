--[[ 
    决战暗影岛:势力值
    @author: Awen
 ]]
local NA_BuffView = class("NA_BuffView", function() return PopupBaseView:create() end)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_BuffView.create()
    local view = NA_BuffView.new()
    Drequire("game.NightArena.NA_BuffView_ui"):create(view, 0)
    view:initView()
    return view
end

function NA_BuffView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    NA_Controller:reqBuff()
end

function NA_BuffView:refresh()
    local keys = string.splitNSep(NA_Controller.BuffKey or "", ";")
    local values = string.splitNSep(NA_Controller.BuffValue or "", ";")
    local size = math.min(#keys, #values)
    local keyValue = {}
    for i = 1, size do
        keyValue[keys[i]] = values[i]
    end

    local data = {}
    local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
    for k,v in pairs(effectMap or {}) do
        local effectStr = v:getProperty("effect")
        for ii,vv in ipairs(string.split(effectStr, "|") or {}) do
            local list = string.split(vv, ";")
            if keyValue[list[1]] then
                table.insert(data, {
                    icon = v:getProperty("icon"), 
                    name = v:getProperty("name"), 
                    show = v:getProperty("show"), 
                    buff = v:getProperty("buff"), 
                    value = keyValue[list[1]], 
                })
                break
            end
        end
    end

    self.ui:setTableViewDataSource("m_tableView", data)
end

function NA_BuffView:onEnter()
    self:setTitleName(getLang("52045561")) -- 52045561=暗影岛属性增益
    registerScriptObserver(self, self.refresh, "NA_BuffView:refresh")
end

function NA_BuffView:onExit()
    unregisterScriptObserver(self, "NA_BuffView:refresh")
end

return NA_BuffView