--[[
    QuickEquipmentDetailMagicTitleCell_v2020
    一键换装 - 魔法 分类 Cell
]]
local QuickEquipmentDetailMagicTitleCell_v2020 = class("QuickEquipmentDetailMagicTitleCell_v2020", function()
    return cc.Layer:create()
end)

local MagicBookTitleIconTag = {
    [0] = "icon_magic_bing.png", 
    [1] = "icon_magic_huo.png",
    [2] = "icon_magic_guang.png",
    [3] = "icon_magic_an.png",
    [4] = "icon_magic_feng.png",
}

function QuickEquipmentDetailMagicTitleCell_v2020:create(idx)
    local ret = QuickEquipmentDetailMagicTitleCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailMagicTitleCell_v2020_ui"):create(ret)
    local frame = CCLoadSprite:call("loadResource", MagicBookTitleIconTag[idx])
    if frame then
        ret.ui.m_iconSprite:setSpriteFrame(frame)
    end
    ret.m_idx = idx
    return ret
end

function QuickEquipmentDetailMagicTitleCell_v2020:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info
    if self.m_info.selectedType then
        if tonumber(self.m_info.selectedType) - 1 == self.m_idx then
            self.ui.m_titleButton:setEnabled(false)
        else
            self.ui.m_titleButton:setEnabled(true)
        end
    end
end

function QuickEquipmentDetailMagicTitleCell_v2020:onTitleClick()
    self.ui.m_titleButton:setEnabled(false)
    local dict = CCDictionary:create() 
    dict:setObject(CCInteger:create(self.m_info.skillType), "MagicWearTitleTag")
    CCSafeNotificationCenter:postNotification("QuickEquip_V2020.magic.wear.titleClicked", dict)
end

function QuickEquipmentDetailMagicTitleCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshClickState, "QuickEquip_V2020.magic.wear.titleClicked")
end

function QuickEquipmentDetailMagicTitleCell_v2020:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquip_V2020.magic.wear.titleClicked")
end

function QuickEquipmentDetailMagicTitleCell_v2020:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.MagicWearTitleTag then
        -- 页签
        if tonumber(tbl.MagicWearTitleTag) ~= self.m_info.skillType then
            self.ui.m_titleButton:setEnabled(true)   
        end
    end
end

return QuickEquipmentDetailMagicTitleCell_v2020