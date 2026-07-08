--[[ 
    装备宝石：镶嵌界面
    2019.11.14   Awen
 ]]
local EquipmentGemInlayView = class("EquipmentGemInlayView", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
EquipmentGemInlayView.__index = EquipmentGemInlayView

function EquipmentGemInlayView.create(data)
    local view = EquipmentGemInlayView.new()
    Drequire("game.equipment.gem.EquipmentGemInlayView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function EquipmentGemInlayView:initView(data)
    if data == nil or data.uuid == nil then 
        return 
    end

    self.v_equipUuid = data.uuid
    self.v_equipInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.v_equipUuid)
	if self.v_equipInfo == nil then
		return
    end

    local _quality = self.v_equipInfo:call("getColor")
    local _iconBgName = CCCommonUtilsForLua:call("getToolBgByColor", _quality)
    local _iconBg = CCLoadSprite:createSprite(_iconBgName)
    CCCommonUtilsForLua:call('setSpriteMaxSize', _iconBg, 100, true)
    self.ui.m_nodeIcon:addChild(_iconBg)

    local _iconName = CCCommonUtilsForLua:call("getIcon", tostring(self.v_equipInfo:call("getEquipId")))
    local _icon = CCLoadSprite:createSprite(_iconName)
    CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 100, true)
    self.ui.m_nodeIcon:addChild(_icon)

    -- 名称
    self.ui.m_labelName:setString(string.format("%s Lv.%s", getLang(self.v_equipInfo:call("getName")), self.v_equipInfo:call("getLevel")))
    self.ui.m_labelName:setColor(EquipmentGemController.getEquipNameColor(_quality))
    
    return true
end

function EquipmentGemInlayView:refresh()
    Dprint('EquipmentGemInlayView:refresh')
    local _eHole = {}
    local _eGems = {}
    if self.v_equipInfo then
        _eHole = EquipmentGemController:getEquipHoles(self.v_equipInfo:call("getHoles"))
        _eGems = EquipmentGemController:getEquipGems(self.v_equipInfo:call("getGems"))
    end

    local _data = {}
    local _openHoleItem = EquipmentGemController:getOpenHoleItemid()
    local _openHoleRate = EquipmentGemController:getOpenHoleRate()
    for i = 1, EquipmentGemController:getMaxHole() do
        table.insert(_data, {
            hole = self:getHole(_eHole, i), 
            pos = i, 
            eUuid = self.v_equipUuid,
            itemId = _openHoleItem[i],
            holeRate = _openHoleRate[i],
            gem = _eGems[i],
            site = self.v_equipInfo:call("getSite"),
        })
    end
    self.ui:setTableViewDataSource("m_tableView", _data)
end

function EquipmentGemInlayView:getHole(list, index)
    if list[index] then
        return 1
    elseif list[index - 1] then
        return 0
    end

    return -1
end

function EquipmentGemInlayView:onEnter()
    self:setTitleName(getLang("221265"))    --221265=镶嵌
    registerScriptObserver(self, self.refresh, "EquipmentGemInlayView:refresh")
    self:refresh()
end

function EquipmentGemInlayView:onExit()
    unregisterScriptObserver(self, "EquipmentGemInlayView:refresh")
end

return EquipmentGemInlayView