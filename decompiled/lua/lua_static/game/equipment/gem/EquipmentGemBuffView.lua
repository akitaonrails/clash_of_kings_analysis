--[[ 
    装备宝石：宝石图鉴界面
    2020.1.6   Awen
 ]]
local EquipmentGemBuffView = class("EquipmentGemBuffView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemBuffView.create()
    local view = EquipmentGemBuffView.new()
    Drequire("game.equipment.gem.EquipmentGemBuffView_ui"):create(view, 5)
    if view:initView() == false then
        return nil
    end
    return view
end

function EquipmentGemBuffView:initView()
    local _dataTemp = {}
    for i, v in pairs(CCCommonUtilsForLua:getGroupByKey("gem") or {}) do
        if atoi(v.show) > 0 then
            table.insert(_dataTemp, v)
        end
    end
    table.sort(_dataTemp, function(a, b)
        local aColor = atoi(a.color)
        local bColor = atoi(b.color)
        if aColor ~= bColor then
            return aColor > bColor
        else
            local aSubtype = atoi(a.subtype)
            local bSubtype = atoi(b.subtype)
            return aSubtype < bSubtype
        end
    end)

    local _data = {}
    local _temp = {}
    for _,v in ipairs(_dataTemp or {}) do
        v.extra = {noParticle=true}
        table.insert(_temp, v)
        if #_temp >= 4 then
            table.insert(_data, _temp)
            _temp = {}
        end
    end
    table.insert(_data, _temp)
    self.ui:setTableViewDataSource("m_tableView", _data)
    return true
end

function EquipmentGemBuffView:onEnter()
    self:setTitleName(getLang("221261"))    --221261=宝石
end

-- 点击返回
function EquipmentGemBuffView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

return EquipmentGemBuffView