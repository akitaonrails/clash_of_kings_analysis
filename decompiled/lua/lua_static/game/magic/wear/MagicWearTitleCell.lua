local MagicWearTitleCell = class("MagicWearTitleCell", function()
    return cc.Layer:create()
end)

local MagicBookTitleIconTag = {
    [0] = "icon_magic_bing.png", 
    [1] = "icon_magic_huo.png",
    [2] = "icon_magic_guang.png",
    [3] = "icon_magic_an.png",
    [4] = "icon_magic_feng.png",
}

MagicWearTitleCell.__index = MagicWearTitleCell
function MagicWearTitleCell:create(idx)
    local ret = MagicWearTitleCell.new()
    Drequire("game.magic.wear.MagicWearTitleCell_ui"):create(ret)
    local frame = CCLoadSprite:call("getSF", MagicBookTitleIconTag[idx])
    if frame then
        ret.ui.m_iconSprite:setSpriteFrame(frame)
    end
    ret.m_idx = idx
    return ret
end

function MagicWearTitleCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info
    dump(self.m_info , "MagicWearTitleCell:refreshCell "..idx)
    if self.m_info.selectedType then
        if tonumber(self.m_info.selectedType) - 1 == self.m_idx then
            self.ui.m_titleButton:setEnabled(false)
        else
            self.ui.m_titleButton:setEnabled(true)
        end
    end
end

function MagicWearTitleCell:onTitleClick()
    self.ui.m_titleButton:setEnabled(false)
    local dict = CCDictionary:create() 
    dict:setObject(CCInteger:create(self.m_info.skillType), "MagicWearTitleTag")
    CCSafeNotificationCenter:postNotification("magic.wear.titleClicked", dict)
end

function MagicWearTitleCell:onEnter()
    Dprint("MagicWearTitleCell:onEnter")
    registerScriptObserver(self, self.refreshClickState, "magic.wear.titleClicked")
end

function MagicWearTitleCell:onExit()
    Dprint("MagicWearTitleCell:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.wear.titleClicked")
end

function MagicWearTitleCell:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    dump(tbl, "cjy jy self.m_info.skillType ")
    if tbl.MagicWearTitleTag then
        -- 页签
        if tonumber(tbl.MagicWearTitleTag) ~= self.m_info.skillType then
            self.ui.m_titleButton:setEnabled(true)   
        end
    end
end

return MagicWearTitleCell