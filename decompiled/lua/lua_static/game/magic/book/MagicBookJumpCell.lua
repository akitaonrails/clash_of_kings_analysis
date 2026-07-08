local MagicBookJumpCell = class("MagicBookJumpCell", function()
    return cc.Layer:create()
end)

local MagicBookJumpNameTag = {
    [0] = "102160", 
    [1] = "9200270",
    [2] = "176474",
}

local MagicBookJumpIconTag = {
    [0] = "ICON_Manuual_position.png", 
    [1] = "ICON_info_tianfu.png",
    [2] = "ICON_info_chengjiu.png",
}

MagicBookJumpCell.__index = MagicBookJumpCell
function MagicBookJumpCell:create(idx)
    local ret = MagicBookJumpCell.new()
    Drequire("game.magic.book.MagicBookJumpCell_ui"):create(ret)
    ret.m_idx = idx

    local frame = CCLoadSprite:call("getSF", MagicBookJumpIconTag[idx])
    if frame then
        ret.ui.m_iconSprite:setSpriteFrame(frame)
    end

    return ret
end

function MagicBookJumpCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info
    self.m_idx = idx
    self.ui.txt_bg:setString(getLang(MagicBookJumpNameTag[idx]))
    -- 检查是否可以佩戴 
    self:refreshTips()
end

function MagicBookJumpCell:onJumpBtnClick(  )
    if self.m_idx == 0 then
        local view = Drequire("game.magic.bag.MagicBagView"):create()
        PopupViewController:addPopupInView(view)
    elseif self.m_idx == 1 then
        local view = Drequire("game.magic.index.MagicIndexView"):create()
        PopupViewController:addPopupInView(view)
    elseif self.m_idx == 2 then
        local dict = CCDictionary:create() 
        dict:setObject(CCInteger:create(self.m_idx), "MagicBookJumpTag")
        CCSafeNotificationCenter:postNotification("magic.book.jumpClicked", dict)
    end
end

function MagicBookJumpCell:refreshTips(  )
    self.ui.spr_tips:setVisible(false)
    if self.m_idx == 2 and checkMagicWearTips() then
        self.ui.spr_tips:setVisible(true)
    end
end

function MagicBookJumpCell:onEnter()
    registerScriptObserver(self, self.refreshTips, "magic.skill.refresh")
    Dprint("MagicBookJumpCell:onEnter")
end

function MagicBookJumpCell:onExit()
    unregisterScriptObserver(self, "magic.skill.refresh")
    Dprint("MagicBookJumpCell:onExit")
end


return MagicBookJumpCell