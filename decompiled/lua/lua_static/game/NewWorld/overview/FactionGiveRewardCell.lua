-- @Description: 纷争战场 封赏页面cell
local FactionGiveRewardCell = class("FactionGiveRewardCell", function()
    return cc.Layer:create()
end)

function FactionGiveRewardCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardCell.ccbi",0,nil,true,{
        'onGiveClick','onClickRwd'
    })
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_giveBtn, getLang('52248111'))
end

function FactionGiveRewardCell:refreshCell(info , idx)
    self.m_info = info
    self.m_idx = idx

    local curFactionState = self.m_ctrl:getFactionState(self.m_info.groupId)
    self.ui.m_giveBtn:setVisible(curFactionState == FACTION_STATE.FINAL_AWARD_STATE)
    if curFactionState ~= FACTION_STATE.FINAL_AWARD_STATE then
        self.ui.m_des2:setDimensions(500, 0)
    end

    local itemId = self.m_ctrl:getBoxGoodsId(idx+1,self.m_info.groupId)
    self.m_boxItemId = itemId
    local itemData = {
        type = 0,
        itemId = itemId
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 85, self.ui.m_des1)
    local description = CCCommonUtilsForLua:getPropByIdGroup("goods", itemId, "description")
    self.ui.m_des2:setString(getLang(description))

    local str = string.join('', getLang('110127'), info.curNum, '/', info.maxNum)
    self.ui.m_numTxt:setString(str)
end

function FactionGiveRewardCell:onGiveClick()
    local param = {
        idx = self.m_idx + 1,
        groupId = self.m_info.groupId,
    }
    self.m_ctrl:showGiveRewardSelect(param)
end

function FactionGiveRewardCell:onClickRwd()
    local param = {
        rewardId = self.m_info.rewardId,
        boxItemId = self.m_boxItemId
    }
    local view = Drequire("game.NewWorld.overview.FactionGiveRewardShow"):create(param)
    PopupViewController:addPopupView(view)
end

return FactionGiveRewardCell