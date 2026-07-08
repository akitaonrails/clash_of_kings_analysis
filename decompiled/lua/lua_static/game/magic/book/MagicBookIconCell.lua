local MagicBookIconCell = class("MagicBookIconCell", function()
    return cc.Layer:create()
end)

local MagicBookTitleIconTag = {
    [0] = "icon_magic_bing.png", 
    [1] = "icon_magic_huo.png",
    [2] = "icon_magic_guang.png",
    [3] = "icon_magic_an.png",
    [4] = "icon_magic_feng.png",
}

MagicBookIconCell.__index = MagicBookIconCell
function MagicBookIconCell:create(idx)
    local ret = MagicBookIconCell.new()
    Drequire("game.magic.book.MagicBookIconCell_ui"):create(ret)
    if idx == 0 then
        ret.ui.m_titleButton:setEnabled(false)
    end
    local frame = CCLoadSprite:call("getSF", MagicBookTitleIconTag[idx])
    if frame then
        ret.ui.m_iconSprite:setSpriteFrame(frame)
    end
    ret.m_idx = idx
    return ret
end

function MagicBookIconCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info
    dump(self.m_info , "MagicBookIconCell:refreshCell "..idx)
    if self.m_info.selectedIndex then
        if tonumber(self.m_info.selectedIndex) == self.m_idx then
            self.ui.m_titleButton:setEnabled(false)
        else
            self.ui.m_titleButton:setEnabled(true)
        end
    end

    --红点提示
    dump(MagicManager.m_tipsSkillTbl, "MagicManager.m_tipsSkillTblMagicManager.m_tipsSkillTbl " .. idx)
    if MagicManager.m_tipsSkillTbl[tostring(idx + 1)] then
        self.ui.spr_tips:setVisible(true)
    else
        self.ui.spr_tips:setVisible(false)
    end
end

function MagicBookIconCell:onTitleClick()
    self.ui.m_titleButton:setEnabled(false)
    local dict = CCDictionary:create() 
    dict:setObject(CCInteger:create(self.m_idx), "MagicBookTitleTag")
    CCSafeNotificationCenter:postNotification("magic.book.titleClicked", dict)
end

function MagicBookIconCell:onEnter()
    Dprint("MagicBookIconCell:onEnter")
    registerScriptObserver(self, self.refreshClickState, "magic.book.titleClicked")
end

function MagicBookIconCell:onExit()
    Dprint("MagicBookIconCell:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.book.titleClicked")
end

function MagicBookIconCell:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tonumber(tbl.MagicBookTitleTag) ~= self.m_idx then
        self.ui.m_titleButton:setEnabled(true)   
    end
end

return MagicBookIconCell