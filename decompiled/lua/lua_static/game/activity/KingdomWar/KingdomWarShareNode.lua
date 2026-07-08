local KingdomWarShareNode = class("KingdomWarShareNode", Drequire("game.FestivalActivities.FestivalActivitiesShareNode"))

function KingdomWarShareNode:create(actId)
	local node = KingdomWarShareNode.new(actId)
	if node:initNode() then return node end
end

function KingdomWarShareNode:initNode()
	self.ui.m_speakNode:setPosition(cc.p(367,420))
	self.ui.m_talkPop:setScaleX(-1)
	self.ui.m_dialogNode:setPositionX(-self.ui.m_dialogNode:getPositionX())
	return true
end

-- ******需求改变，目前仍沿用旧逻辑，未来可能会打开广告******
-- hasGot|int 今天是否领取奖励 0为未领取 1为领取
-- rewardId|String 奖励id
-- isDouble|int 是否双倍了 1为双倍
-- lastShareTime|String 上次分享的时间
-- function KingdomWarShareNode:updateUI()
--     self.ui.m_haveGetNode:setVisible(false)
--     self.m_canReward = false
--     local data = self.shareCtl:getData(self.actId)
--     if data then
--         if data.rewardId and data.rewardId ~= "" then
--             self.rewardId = data.rewardId
--         end
--         if data.isDouble and data.isDouble == "1" then
--             self:setReward(self.rewardId, true)
--         else
--             self:setReward(self.rewardId)
--         end
--         local tomorrow = self:getTomorrowTime()
--         if tomorrow - 86400 <= data.lastShareTime and data.lastShareTime < tomorrow then
--             self.m_canReward = true
--             if data.hasGot and data.hasGot == "1" then
--                 self.ui.m_shareBtn:setEnabled(false)
--                 self.ui.m_shareBtn:setPositionX(280)
--                 CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("101312"))  --101312=已领取
--                 self.ui.m_adNode:setVisible(false)
--                 self.ui.m_haveGetNode:setVisible(true)
--             elseif data.hasGot and data.hasGot == "0" then
--                 self.ui.m_haveGetNode:setVisible(false)
--                 self.ui.m_shareBtn:setEnabled(true)
--                 self.ui.m_shareBtn:setPositionX(160)
--                 self.ui.m_adNode:setVisible(true)
--                 if data.isDouble and data.isDouble == "1" then
--                     CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("4100048"))  --4100048=2倍领取
--                     self.ui.m_adBtn:setVisible(false)
--                     self.ui.m_adLabel:setVisible(true)
--                 elseif data.isDouble and data.isDouble == "0" then
--                     CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("4100047"))  --4100047=直接领取
--                     self.ui.m_adBtn:setVisible(true)
--                     self.ui.m_adLabel:setVisible(false)
--                 end
--             end
--         else
--             self.ui.m_adNode:setVisible(false)
--             self.ui.m_shareBtn:setEnabled(true)
--         end
--     else
--         self.ui:setTableViewDataSource("m_listTableView", {})
--         self.ui.m_shareBtn:setEnabled(false)
--     end
-- end

-- function KingdomWarShareNode:onClickShare()
--     if self.m_canReward then
--         self.shareCtl:getReward(self.actId)
--     else
--         local function callback(tblData)
--             if tblData.shareResult == 1 then
--                 self.shareCtl:reqReward(self.actId)
--             end
--         end
--         local view = Drequire("game.CommonPopup.CommonShareView"):create(1, self.shareId, nil, callback, "FestivalActivities_" .. self.actId)
--         PopupViewController:addPopupView(view)
--     end
-- end

-- function KingdomWarShareNode:onClickAd()
--     self.shareCtl:watchAd(self.actId)
-- end

return KingdomWarShareNode