local MagicManager = require("game.magic.MagicManager")

local MagicWearUnlockView = class("MagicWearUnlockView", function()
    return PopupBaseView:create()
end)
MagicWearUnlockView.__index = MagicWearUnlockView

------------------------------------------ MagicWearUnlockView：主界面 Start --------------------------------------------
function MagicWearUnlockView:create(tbl)
    local view = MagicWearUnlockView.new()
    Drequire("game.magic.wear.MagicWearUnlockView_ui"):create(view, 0)
    if view:initView(tbl) == false then
        return nil
    end
    return view
end

function MagicWearUnlockView:initView(tbl)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
-- 5000171=道具不足，无法解锁
-- 176631=可解锁
-- 176632=佩戴解锁
-- 176633=您可以使用{0}个{1}解锁新的魔法佩戴位，现在要解锁吗？
-- 169869=解锁
    self.m_unLockType = 0 -- 没有解锁类型
    if tbl and tbl.unLockInfo and tbl.index then
        self.m_index = tonumber(tbl.index)
        local tempUnlockTbl = string.split(tbl.unLockInfo, ";")
        if tempUnlockTbl and #tempUnlockTbl == 4 then
            if tonumber(tempUnlockTbl[2]) == 1 then -- 需求道具
                self.m_itemId = tempUnlockTbl[3]
                self.m_itemNum = tonumber(tempUnlockTbl[4])
                self.m_unLockType = 1
            elseif tonumber(tempUnlockTbl[2]) == 2 then -- VIP/SVIP
            end
        end
        self:refreshSkillView()
    end
    self.ui.m_titleLabel:setString(getLang("176632"))
    self.ui.txt_buttonContent:setString(getLang("169869"))
    return true
end

-- 刷新界面
function MagicWearUnlockView:refreshSkillView()
    if self.m_unLockType == 1 and self.m_itemId and self.m_itemNum then
        local itemName = CCCommonUtilsForLua:call("getNameById", self.m_itemId)
        self.ui.m_titleTabTxt:setString(getLang("176633", self.m_itemNum, itemName))-- 176633=您可以使用{0}个{1}解锁新的魔法佩戴位，现在要解锁吗？
        
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
        if tinfo == nil then
            return
        end
        local count = tinfo:call("getCNT")
        self.ui.txt_needNum:setString(count .. "/" .. self.m_itemNum)
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_itemId), self.ui.node_needImg, CCSizeMake(40, 40))
        if count < self.m_itemNum then
            self.ui.m_nowButton:setEnabled(false)
        else
            self.ui.m_nowButton:setEnabled(true)
        end
    end
end

function MagicWearUnlockView:onClickInformation(  )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId) -- 跳转魔法屋
    if view then
        PopupViewController:call("addPopupView", view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("176600"))
    end
end

function MagicWearUnlockView:onCloseButtonClick( )
    self:closeSelf()
end

function MagicWearUnlockView:onStarUpClick(  )
    if self.m_index then
        MagicManager.unLockWearByPos(self.m_index)
        self:onCloseButtonClick()
    end
end

function MagicWearUnlockView:onEnter()
    Dprint("MagicWearUnlockView:onEnter")
    UIComponent:call("showPopupView", 0)
end

function MagicWearUnlockView:onExit()
    Dprint("MagicWearUnlockView:onExit")
end

return MagicWearUnlockView