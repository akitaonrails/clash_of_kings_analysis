local MineResourceCell = class("MineResourceCell", cc.TableViewCell)

function MineResourceCell:create()
    local cell = MineResourceCell.new()
    Drequire("game.alliance.MineResourceCell_ui"):create(cell, 0)
    return cell
end

function MineResourceCell:refreshCell(info, idx)
    self.info = info

    local icon = CCLoadSprite:createSprite(info.icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 68, true)

    self.ui.m_nameTitle:setString(info.name)
    self.ui.m_numTitle:setString(CC_CMDITOA(info.num))

    if info.resType then
        self.ui.m_useBtn:setVisible(true)
        self.ui.m_getBtn:setVisible(false)
    else
        self.ui.m_useBtn:setVisible(false)
        self.ui.m_getBtn:setVisible(true)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("108590"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("550008"))
end

function MineResourceCell:onEnter()

end

function MineResourceCell:onExit()

end

function MineResourceCell:onClickGet()
    if self.info.honor then
        YesNoDialog:show(getLang("134122"))
    elseif self.info.itemId then
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.info.itemId))
    end
end

function MineResourceCell:onClickUse()
    if self.info.resType then
        local view = Drequire("game.CommonPopup.UseResToolView"):create(self.info.resType)
        PopupViewController:addPopupInView(view)
    end
end

return MineResourceCell