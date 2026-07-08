local FavorabilityDonateCell = class("FavorabilityDonateCell", cc.TableViewCell)

function FavorabilityDonateCell:create()
    local cell = FavorabilityDonateCell.new()
    Drequire("game.FestivalActivities.Favorability.FavorabilityDonateCell_ui"):create(cell, 0)
    return cell
end

function FavorabilityDonateCell:refreshCell(info, idx)
    dump(info, "FavorabilityDonateCell")
    self.m_info = info
    self.m_itemId = self.m_info.itemId
    self.m_score = self.m_info.score
    
    if self.m_score == 0 then self.m_score = math.huge end

    self.m_canDonate = self.m_info.canDonate
    self.m_itemCount = 0

    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_useBtn, getLang("102137"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_moreBtn, getLang("102153"))

    if self.m_itemId and self.m_score then
        local toolInfo = ToolController:call("getToolInfoForLua", self.m_itemId)
        if toolInfo then
            self.m_itemCount = toolInfo:call("getCNT")
            
            local name = toolInfo:call("getName")
            local desc = toolInfo:getProperty("des")
            self.ui.m_nameLabel:setString(name)
            self.ui.m_desLabel:setString(getLang(desc))
            self.ui.m_numLabel:setString(CC_CMDITOA(self.m_itemCount))

            self.ui.m_picNode:removeAllChildren()
            CCCommonUtilsForLua:call("createGoodsIcon", self.m_itemId, self.ui.m_picNode, CCSize(90, 90))
        end
    end

    if self.m_itemCount > 0 then
        self.ui.m_useBtn:setVisible(true)
        self.ui.m_moreBtn:setVisible(false)
    else
        self.ui.m_useBtn:setVisible(false)
        self.ui.m_moreBtn:setVisible(true)
    end

    self.m_useMaxNum = math.ceil(self.m_canDonate / self.m_score)
    if self.m_useMaxNum > self.m_itemCount then self.m_useMaxNum = self.m_itemCount end
end

function FavorabilityDonateCell:onClickUseBtn()
	local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
    local view = ToolNumSelectView:create(self.m_itemId, self.m_useMaxNum, nil, ToolType.Favorability, "650172" , "650166" , self.m_canDonate , "favorability_donate_notify" , self.m_score)
    PopupViewController:addPopupView(view)
end

function FavorabilityDonateCell:onClickMoreBtn()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	PopupViewController:call("addPopupView", ItemGetMethodView:create(self.m_itemId))
end

return FavorabilityDonateCell