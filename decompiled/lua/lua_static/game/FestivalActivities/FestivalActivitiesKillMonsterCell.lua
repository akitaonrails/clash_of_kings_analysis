--极速杀怪cell
local FestivalActivitiesKillMonsterCell = class("FestivalActivitiesKillMonsterCell", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesKillMonsterCell_ui"


function FestivalActivitiesKillMonsterCell:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesKillMonsterCell:create(actId, ccb_ui)
	local node = FestivalActivitiesKillMonsterCell.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesKillMonsterCell:initNode( )
	dump("override me")	
	return true
end

function FestivalActivitiesKillMonsterCell:initBase()
	self.killMonsterCtl = require("game.FestivalActivities.FestivalActivitiesKillMonsterController").getInstance()
	-- 个人
	self.ui.m_timeLabel:setString(getLang("500057"))  --500057=本日活动刷新剩余时间：
	self.ui.m_desLabel:setString(getLang("500058"))  --500058=消灭速度越快，获得奖励越多
	self.ui.m_personalTitle:setString(getLang("500059"))  --500059=个人奖励
	self.ui.m_pointLabel:setString(getLang("500061"))  --500061=积分：
	self.ui.m_pLabelTip1:setString(getLang("500062"))  --500062=消灭怪物等级越高，获得积分越多！
	self.ui.m_pLabelBtn1:setString(getLang("101313"))  --101313=领取
	-- 国家
	self.ui.m_kingdomTitle:setString(getLang("500063"))  --500063=王国奖励
	self.ui.m_pointLabel2:setString(getLang("500061"))  --500061=积分：
	self.ui.m_pLabelTip2:setString(getLang("500064"))  --500064=每获得一次奖励，下次奖励将会增加一份！！
	self.ui.m_pLabelBtn2:setString(getLang("101313"))  --101313=领取
	self:changeBg()
	-- 点击事件
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.m_time = 0
end

function FestivalActivitiesKillMonsterCell:onTouchBegan( x,y )
	if self.parent and self.parent:isVisible() then
		self.m_touchPoint = ccp(x,y)
		return true
	end
	return false
end

function FestivalActivitiesKillMonsterCell:onTouchEnded( x,y )
	if math.abs(x-self.m_touchPoint.x) > 30 and math.abs(y-self.m_touchPoint.y) > 30 then
		return
	end
	if isTouchInside(self.ui.m_heroTouch, x, y) then
		local dialog = "500121"
		if self.m_isSpecial == "0" then
			dialog = "500068"
		end
		YesNoDialog:call("show", getLang(dialog))
	end
	if isTouchInside(self.ui.m_sprBox, x, y) then
		if self.m_playerInfo.rewardId then
			local rwd = GlobalData:call("getCachedRewardData", self.m_playerInfo.rewardId)
			local rwdData = arrayToLuaTable(rwd)
			local view = Drequire("commonView.RewardListShowView"):create({
				reward = rwdData,
				callBack = nil,
				titleName = getLang("105055"),
				btnName = getLang("105260"),
			})
			PopupViewController:addPopupView(view)
		end
	end
	if isTouchInside(self.ui.m_sprBox2, x, y) then
		if self.m_kingdomInfo.rewardId then
			local rwd = GlobalData:call("getCachedRewardData", self.m_kingdomInfo.rewardId)
			local rwdData = arrayToLuaTable(rwd)
			local view = Drequire("commonView.RewardListShowView"):create({
				reward = rwdData,
				callBack = nil,
				titleName = getLang("105055"),
				btnName = getLang("105260"),
			})
			PopupViewController:addPopupView(view)
		end
	end
end

function FestivalActivitiesKillMonsterCell:changeBg()
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesKillMonsterCell:updateUI(parent)
	dump("FestivalActivitiesKillMonsterCell:updateUI")
	if parent then self.parent = parent end
	self.m_info = self.killMonsterCtl:getData(self.actId)
	if self.m_info then
		-- 个人
		self.m_playerInfo = self.m_info.playerInfo
		self.m_isSpecial = self.m_playerInfo.isSpecial
		-- spr置灰
		self.ui.m_sprSamllHero:removeAllChildren()
		local spr = CCLoadSprite:createSprite("hero_head_58.png")
		if spr then
			spr:setScale(0.5)
			if self.m_isSpecial == "0" then
				CCCommonUtilsForLua:call("setSpriteGray", spr, true)
			end
			self.ui.m_sprSamllHero:addChild(spr)
		end
		-- label
		local times = "x" .. self.m_playerInfo.buffEffect
		local lb = IFHyperlinkText:call("create","<s 22><c b8ac84ff>" .. getLang("500060", "<s 22><c 84e9aaff>" .. times .. "<s 22><c b8ac84ff>"),self.ui.m_lable2:getContentSize(), false, false)  --500060=当前积分倍数：{0}
		lb:setAnchorPoint(cc.p(0, 0))
		self.ui.m_lable2:removeAllChildren()
		self.ui.m_lable2:addChild(lb)
		self.ui.m_pLabelPro1:setString(self.m_playerInfo.processNum .. "/" .. self.m_playerInfo.sumProcessNum)
		self.ui.m_pLabelRwd1:setString("x" .. self.m_playerInfo.rewardNum)
		-- bar
		self.ui.m_levelBar1:setScaleX(tonumber(self.m_playerInfo.processNum)/tonumber(self.m_playerInfo.sumProcessNum))
		-- btn
		self.ui.m_getRwdBTn1:setEnabled(tonumber(self.m_playerInfo.rewardNum) > 0)
		-- reward
		if GlobalData:call("getCachedRewardData", self.m_playerInfo.rewardId) == nil then
			GlobalData:call("requestRewardData", self.m_playerInfo.rewardId)
		end


		-- 国家
		self.m_kingdomInfo = self.m_info.kingdomInfo
		-- label
		self.ui.m_pLabelPro2:setString(self.m_kingdomInfo.processNum .. "/" .. self.m_kingdomInfo.sumProcessNum)
		self.ui.m_pLabelTTFx2:setString("x" .. self.m_kingdomInfo.power)
		self.ui.m_pLabelRwd2:setString("x" .. self.m_kingdomInfo.rewardNum)
		-- btn
		self.ui.m_getRwdBTn2:setEnabled(tonumber(self.m_kingdomInfo.rewardNum) > 0)
		-- bar
		self.ui.m_levelBar2:setScaleX(tonumber(self.m_kingdomInfo.processNum)/tonumber(self.m_kingdomInfo.sumProcessNum))
		-- reward
		if GlobalData:call("getCachedRewardData", self.m_kingdomInfo.rewardId) == nil then
			GlobalData:call("requestRewardData", self.m_kingdomInfo.rewardId)
		end
	end
end

function FestivalActivitiesKillMonsterCell:refreshUI()
	self.ui.m_pLabelRwd1:setString("x" .. self.m_playerInfo.rewardNum)
	self.ui.m_pLabelRwd2:setString("x" .. self.m_kingdomInfo.rewardNum)
	self.ui.m_getRwdBTn1:setEnabled(tonumber(self.m_playerInfo.rewardNum) > 0)
	self.ui.m_getRwdBTn2:setEnabled(tonumber(self.m_kingdomInfo.rewardNum) > 0)
end

function FestivalActivitiesKillMonsterCell:onEnter()
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function ()
		self:onEnterFrame()
	end, 1, false))
end

function FestivalActivitiesKillMonsterCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function FestivalActivitiesKillMonsterCell:onEnterFrame()
	-- 每天倒计时
	local curTime = GlobalData:call("getTimeStamp")
	if self.tomorrowTime == nil or self.tomorrowTime <= 0 then
		self.tomorrowTime = GlobalDataCtr.getTomorrowTime()
	end
	self.m_deltTime = (self.tomorrowTime - curTime)
	if self.m_deltTime and self.m_deltTime > 0 then
		self.ui.m_leftTime:setString(format_time(self.m_deltTime))
	end
	-- lb
	if self.m_time then
		self.m_time = self.m_time + 1
		if self.m_time == 10 then
			self.m_time = 0
			local times = "x" .. self.m_playerInfo.buffEffect
			local lb = IFHyperlinkText:call("create","<s 22><c b8ac84ff>" .. getLang("500060", "<s 22><c 84e9aaff>" .. times .. "<s 22><c b8ac84ff>"),self.ui.m_lable2:getContentSize(), false, false)
			lb:setAnchorPoint(cc.p(0, 0))
			self.ui.m_lable2:removeAllChildren()
			self.ui.m_lable2:addChild(lb)
		elseif self.m_time  == 5 then
			local now = getTimeStamp()
			local leftTime = self.m_playerInfo.buffEndTime/1000 - now
			if leftTime < 0 then leftTime = 0 end
			local times = format_time(leftTime)
			local lb = IFHyperlinkText:call("create", "<s 22><c b8ac84ff>" .. getLang("134072", "<s 22><c 84e9aaff>" .. times .. "<s 22><c b8ac84ff>"), self.ui.m_lable2:getContentSize(), false, false)
			if self.m_playerInfo.buffEffect == "1" then
				lb = IFHyperlinkText:call("create", "<s 22><c b8ac84ff>" .. getLang("134072", "<s 22><c 84e9aaff>" .. getLang("101502") .. "<s 22><c b8ac84ff>"), self.ui.m_lable2:getContentSize(), false, false)
			end
			lb:setAnchorPoint(cc.p(0, 0))
			self.ui.m_lable2:removeAllChildren()
			self.ui.m_lable2:addChild(lb)
		end
	end
end

function FestivalActivitiesKillMonsterCell:onClickGetRwds1()
	self.killMonsterCtl:reqReward(self.actId, 0)
	self.m_playerInfo.rewardNum = 0
	self:refreshUI()
end

function FestivalActivitiesKillMonsterCell:onClickGetRwds2()
	self.killMonsterCtl:reqReward(self.actId, 1)
	self.m_kingdomInfo.rewardNum = 0
	self:refreshUI()
end

return FestivalActivitiesKillMonsterCell