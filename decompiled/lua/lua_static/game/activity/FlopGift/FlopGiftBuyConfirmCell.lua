-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 兑换奖品确认框Cell
local FlopGiftBuyConfirmCell = class("FlopGiftBuyConfirmCell", cc.TableViewCell)

function FlopGiftBuyConfirmCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftBuyConfirmCell.ccbi",0,viewSize,true,
    {'onBtnSelect'})
end

function FlopGiftBuyConfirmCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FlopGift.FlopGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function FlopGiftBuyConfirmCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx

    local rewardData = info.rewardData
    local rwd_id = rewardData.rewardId
    self.ui.m_cellBg2:setVisible(rewardData.selected ~= '0' )

    local rwd_data = self:getMgrIns():getRewards(rwd_id)
    local goodsData = rwd_data.data[1]
    LibaoCommonFunc.createRewardItemInfo(goodsData, self.ui.m_iconNode, 80, 
    nil, self.ui.m_numLabel, nil, true)
    self.ui.m_iconNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_selectBtn:setEnabled(true)
    self.ui.m_hadLimitBg:setVisible(false)
    self.ui.m_numDes:setString("")
    if rewardData.limit ~= '-1' then
        -- 113070=剩余次数：{0}/{1}
        self.ui.m_numDes:setString(getLang('113070', rewardData.buyNum, rewardData.limit))
        if atoi(rewardData.buyNum) >= atoi(rewardData.limit) then
            self.ui.m_selectBtn:setEnabled(false)
            self.ui.m_hadLimitBg:setVisible(true)
            self.ui.m_cellBg2:setVisible(false)           
        end
    end
end

function FlopGiftBuyConfirmCell:onBtnSelect()
    if self.m_info.rewardData.selected ~= '0' then
        return
    end
    self:getMgrIns():reqSelectReward(self.m_info.selectInfo.index, self.m_info.rewardData.rewardId)
    self.m_info.parentIns:onClickClose()
end

return FlopGiftBuyConfirmCell