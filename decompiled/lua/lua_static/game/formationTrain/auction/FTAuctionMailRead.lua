-- @Author: yanwei
-- @Date:   2020-07-13 10:10:19
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-04 15:46:30
-- 邮件读取
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionMailRead = class('FTAuctionMailRead', PopupBaseView)

function FTAuctionMailRead:create( mailInfo, idx )
	local view = FTAuctionMailRead.new()
	Drequire("game.formationTrain.auction.FTAuctionMailRead_ui"):create(view, 1)
	if view:initView(mailInfo, idx) then
		return view
	end
end

function FTAuctionMailRead:initView( mailInfo, idx )
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.auctionModel = self.control:getAuctionModel()
	self.mailInfo = mailInfo
	self.idx = idx
	self.mailList = self.auctionModel:getMailsData().info
	self.m_rewardData = {}--奖励列表
	self.ui.m_mailTitle:setString(getLang('3000002'))--3000002=阿加莎
	self.coinItemInfo, self.coinItemId = self.control:getAuctionItemInfo()
	return true
end

function FTAuctionMailRead:updateArrow(  )
	-- 刷新箭头
	self.ui.m_btnLeft:setVisible(self.idx>1)
	self.ui.m_btnRight:setVisible(#self.mailList>1 and self.idx<#self.mailList)
end

function FTAuctionMailRead:updateView(  )
	--请求协议
	local readed = tonumber(self.mailInfo.readed)
	if readed == 0 then
		local cmd = self.control:getAuctionCmd()
		cmd:reqMailRead(self.mailInfo.uuid)
	end
	--刷新标题
	self.ui.m_titleText:setString(self.configModel:getAuctionMailTitle(self.mailInfo.title))
	local cTime = tonumber(self.mailInfo.cTime)
	self.ui.m_timeText:setString(getDateTime(cTime,"%Y-%m-%d %H:%M:%S"))

	self:updateList()

	self:updateArrow()
end

function FTAuctionMailRead:updateList( )
	-- 刷新scrollView
	local viewSize = self.ui.m_nodeList:getContentSize();
	if not self.swDetail then
		self.swDetail = CCScrollView:create(viewSize)
	    self.swDetail:setDirection(kCCScrollViewDirectionVertical)
	    self.ui.m_nodeList:addChild(self.swDetail)
	    self.ui.m_listContent:removeFromParent()
	    self.swDetail:addChild(self.ui.m_listContent)
	end
	--阿加莎
	self.ui.m_userHeadContainer:removeAllChildren()
	local picCircleSpr = PicCircleSprite:call("create", 'guidePlayerIcon')
	self.ui.m_userHeadContainer:addChild(picCircleSpr)
	self.ui.m_nameText:setString(getLang('3000002'))--3000002=阿加莎
	--奖励列表
	local rewardData = {}
	self.m_rewardData = rewardData
	--1白金币
	local returnCoin = self.mailInfo.returnCoin or 0
    returnCoin = tonumber(returnCoin)
    if returnCoin>0 then
    	table.insert(rewardData, {tpe = 1, num = returnCoin, itemId = self.coinItemId})
    end
    --阵法球
    local lv = self.mailInfo.lv or 0
    lv = tonumber(lv)
    if lv>0 then
    	table.insert(rewardData, {tpe = 2, num = 1, ftObj = self.mailInfo.ftObj})
    end
    --道具
    local itemObj = self.mailInfo.itemObj
    if itemObj then
    	local itemId = itemObj.itemId
    	local itemNum = itemObj.num
    	table.insert(rewardData, {tpe = 1, num = itemNum, itemId = itemId})
    end
    local t_b = 20
    self.ui.m_listBG:setContentSize(cc.size(self.ui.m_listBG:getContentSize().width, t_b+#rewardData*120+t_b))
    local children = self.ui.m_listBG:getChildren()
    local maxNum = math.max(#children, #rewardData)
    local height = self.ui.m_listBG:getContentSize().height-t_b
    for i=1, maxNum do
    	local child = children[i]
    	local data = rewardData[i]
    	if child then
    		child:setVisible(data~=nil)
    	end
    	if data then
    		height = height-120
    		if not child then
    			child = Drequire('game.formationTrain.auction.FTAuctionMailRewardCell'):create()
    			self.ui.m_listBG:addChild(child)
    		end
    		child:refreshCell(data)
    		child:setPositionY(height)
    	end
    end

    local rewarded = tonumber(self.mailInfo.rewarded)--已经领取
    self.ui.m_btnReward:setEnabled(rewarded == 0)

	height = -9
	self.ui.m_contentTitle:setString(getLang('6000084'))--6000084 	请领取您的物品
	height = height - self.ui.m_contentTitle:getContentSize().height

	self.ui.m_listBG:setPositionY(height)
	height = height-self.ui.m_listBG:getContentSize().height

	self.ui.m_btnReward:setPositionY(height-40)
	height = height-80

	local contentSize = cc.size(viewSize.width, -height)
	self.swDetail:setContentSize(contentSize)
	self.ui.m_listContent:setPositionY(-height)
	self.swDetail:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function FTAuctionMailRead:onDeleteClick()
	-- 删除邮件
	local rewarded = tonumber(self.mailInfo.rewarded)--已经领取
	if #self.m_rewardData>0 and rewarded == 0 then
		--有未领取的奖励
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105512"))
        return
    end
	local dialog = YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
		local cmd = self.control:getAuctionCmd()
		cmd:reqMailAllDelete(self.mailInfo.uuid)
	end ), true)
end

function FTAuctionMailRead:onReturnClick(  )
	self:call("closeSelf")
end

function FTAuctionMailRead:onClickBtnLeft(  )
	-- 左
	self.idx = self.idx-1
	self.mailInfo = self.mailList[self.idx]
	self:updateView()

end

function FTAuctionMailRead:onClickBtnRight(  )
	-- 右
	self.idx = self.idx+1
	self.mailInfo = self.mailList[self.idx]
	self:updateView()
end

function FTAuctionMailRead:onClickReward(  )
	self.ui.m_btnReward:setEnabled(false)
	local cmd = self.control:getAuctionCmd()
	cmd:reqMailReward(self.mailInfo.uuid)
end

function FTAuctionMailRead:onMailReward( tbl )
	-- 读邮件
	if tbl.info.uuid == self.mailInfo.uuid then
		self.mailInfo = tbl.info
		local rewarded = tonumber(self.mailInfo.rewarded)--已经领取
		self.ui.m_btnReward:setEnabled(rewarded == 0)
	end
end

function FTAuctionMailRead:onMailDelete(tbl)
	-- 删除邮件
	self:call("closeSelf")
end

function FTAuctionMailRead:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionMailReward, self.onMailReward, self)
	gNotifierCenter:listen(Events.FTAuctionMailAllDelete, self.onMailDelete, self)
	self:updateView()
end

function FTAuctionMailRead:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionMailReward, self.onMailReward, self)
	gNotifierCenter:ignore(Events.FTAuctionMailAllDelete, self.onMailDelete, self)
end

return FTAuctionMailRead