-- @Author:fenghaibin 
-- @Date: 2020-03-24
-- @Description: 登录有礼主页面
local SignInGiftView = class("SignInGiftView", function() 
    return cc.Layer:create() 
end)

function SignInGiftView:create(viewSize)
	local view = SignInGiftView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SignInGiftView.ccbi",0,viewSize,true,
    	{"onClickBtnInfo","onGetRwdBtn","onBuyBtn"})
    view.ctl = require("game.WelfareIntegrate.SignInGift.SignInGiftMgr").getInstance()
	if view:initView() then 
    	return view 
    end
end

function SignInGiftView:initView()
	self:initOffset()
	self.m_data = self.ctl.m_curData
	self.ui.m_getDesTxt:setString(getLang("9461339"))	-- 9461339=登录游戏即可领取
	self.ui.m_buyDesTxt:setString(getLang("9461340"))	-- 9461340=登录游戏即可购买

	self.nowDayIdx = self.ctl:getNowDayIndexInConfig()
	local configArray = self.ctl:getConfigArray()
	self.configArray = configArray
	local tabNum = configArray and #configArray or 0
	if tabNum > 0 then
		self.m_switchNames = {}
		self.stardayNumTbl = {}
		for i = 1,tabNum do
			local startDayNum = tonumber(configArray[i].mergeStart)+1
			table.insert(self.stardayNumTbl,startDayNum)
			table.insert(self.m_switchNames,getLang("9800231", startDayNum)) -- 9800231=第{0}天
		end
		self:setSwitch()
		if self.nowDayIdx then
			self.m_touchGroup:highLight(self.nowDayIdx)
		else
			self.m_touchGroup:highLight(1)
		end
	end
	
	self:initActTime()
	return true
end

function SignInGiftView:initActTime()
    if not self.ctl.startTime and not self.ctl.endTime then 
    	return 
	end
	local s_time = self.ctl.startTime
	local e_time = self.ctl.endTime - 86400
	local s_mStr = os.date("!%m",s_time)
	local s_dStr = os.date("!%d",s_time)
	local e_mStr = os.date("!%m",e_time)
	local e_dStr = os.date("!%d",e_time)
	local timeStr = getLang("9461353",s_mStr,s_dStr,e_mStr,e_dStr) -- 9461353=活动时间：{0}月{1}日-{2}月{3}日
	self.ui.m_timeLabel:setString(timeStr)
end

function SignInGiftView:onEnter()
	self.ctl:getInfoEvent():add(self.refreshData,self)
end

function SignInGiftView:onExit()
	self.ctl:getInfoEvent():remove(self.refreshData,self)
end

function SignInGiftView:refreshData()
	self:pushUpdateTipCountMsg()
	self:refreshView()
end

function SignInGiftView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,56,bw},parKey="SignInGiftView"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function SignInGiftView:toggleIdx( switchIdx )
	self.curSwitchIdx = switchIdx
	local configTime = self.ctl:getConfigTimeByIndex(switchIdx)
	if configTime then
		-- local timeStr = os.date("!%m/%d",configTime)
		local mStr = os.date("!%m",configTime)
		local dStr = os.date("!%d",configTime)
		local timeStr = getLang("9461352",mStr,dStr) -- 9461352={0}月{1}日
		self.ui.m_upTimeLabel:setString(timeStr)
		self.ui.m_downTimeLabel:setString(timeStr)
	end
	self:createIcons(self.configArray[switchIdx].freeReward, self.ui.m_freeIconNode, self.freeNodeSize)
	self:createIcons(self.configArray[switchIdx].buyReward, self.ui.m_buyIconNode, self.buyNodeSize)
	self:refreshView()
end

function SignInGiftView:createIcons(rwdId, rootNode, nodeOriSize)
	local iconWidth = 85
	local iconCellWidth = 100
	local rwdData = self.ctl:getRewards(rwdId)
	local rewardNum = rwdData and rwdData.data and #rwdData.data
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local freeRwdIcons = utils.getMultiRewardNode(rwdData.data,{width,"icon_kuang.png",
			iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
	rootNode:addChild(freeRwdIcons)
end

function SignInGiftView:refreshView()
	local switchIdx = self.curSwitchIdx
	local s_Day = tostring(self.stardayNumTbl[switchIdx] - 1)
	local getRwdBtnTitle = ""
	if self.nowDayIdx == switchIdx then
		self.ui.m_getRwdBtn:setEnabled(true)
		self.ui.m_buyBtn:setEnabled(true)
		if self.ctl:isGetRreeRwd(s_Day) then
			getRwdBtnTitle = getLang("101312") --101312=已领取
			self.ui.m_getRwdBtn:setEnabled(false)
		else
			getRwdBtnTitle = getLang("133251") --133251=可领取
		end
	else
		self.ui.m_getRwdBtn:setEnabled(false)
		self.ui.m_buyBtn:setEnabled(false)
		if self.ctl:isGetRreeRwd(s_Day) then
			getRwdBtnTitle = getLang("101312") --101312=已领取
		elseif self.nowDayIdx and self.nowDayIdx < switchIdx then
			getRwdBtnTitle = getLang("182002") --182002=即将开始
		else
			getRwdBtnTitle = getLang("9401344") --9401344=已过期
		end
	end
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRwdBtn, getRwdBtnTitle)
	
	if self.ctl:isBuyRwd(s_Day) then
		self.ui.m_buyBtn:setEnabled(false)
		self.ui.m_costNode:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, getLang("169108")) --169108=已购买
	else
		self.ui.m_costNode:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn,"")
		local icon_name = self.ctl.m_refreshCurrComp[switchIdx]:getIcon()
		local sf = utils.getSafeSpriteFrame( icon_name, 'blankFrame.png' )
		self.ui.m_costIcon:setSpriteFrame(sf)
		self.ui.m_costNum:setString(self.configArray[switchIdx].currNum)
	end
end

function SignInGiftView:onClickBtnInfo()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461341")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SignInGiftView:onGetRwdBtn( pSender )
	if utils.delayClickBtn( pSender, 2 ) then
		return
	end
	self.ctl:reqFreeRwd()
end

function SignInGiftView:onBuyBtn( pSender )
	if utils.delayClickBtn( pSender, 2 ) then
		return
	end
	local costNum = tonumber(self.configArray[self.curSwitchIdx].currNum)
	local refreshCurrComp = self.ctl.m_refreshCurrComp and self.ctl.m_refreshCurrComp[self.curSwitchIdx]
	if costNum > 0 and refreshCurrComp and not refreshCurrComp:hasEnoughCurrency(costNum) then
		self:showGetMethodView()
		return
	end
	self.ctl:reqBuyRwd()
end

function SignInGiftView:initOffset()
	self.freeNodeSize = self.ui.m_freeIconNode:getContentSize()
	self.buyNodeSize = self.ui.m_buyIconNode:getContentSize()
end

function SignInGiftView:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateSignInGift"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function SignInGiftView:showGetMethodView(  )
	local refreshCurrComp = self.ctl.m_refreshCurrComp and self.ctl.m_refreshCurrComp[self.curSwitchIdx]
	if refreshCurrComp and refreshCurrComp:getShortName() == 'diamond' then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
		PopupViewController:call("addPopupView", view)
	end
end

return SignInGiftView