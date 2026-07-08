-- @Author: yanwei
-- @Date: 2022-04-02 11:33:53
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2022-04-02 13:53:52
-- 日常中火鹰宝箱入口
local WelfareLuckyDrawNode = class('WelfareLuckyDrawNode', cc.Node)

local default_ccb_ui = "game.FestivalActivities.luckyDraw.WelfareLuckyDrawNode_ui"

function WelfareLuckyDrawNode:ctor(actId, viewSize)
	Drequire(default_ccb_ui):create(self, 0, viewSize)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function WelfareLuckyDrawNode:create(actId, viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "festivalLuckyDraw_face")
	CCLoadSprite:call("loadDynamicResourceByName", "WelfareLuckyDraw_face")
	local node = WelfareLuckyDrawNode.new(actId, viewSize)
	if node:initNode() then return node end
end

function WelfareLuckyDrawNode:initNode( )
	dump("override me")
	return true
end

function WelfareLuckyDrawNode:initBase()
	self.luckDrawCtl = require("game.FestivalActivities.luckyDraw.FestivalLuckyDrawController").getInstance()
	self.desc_info = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")			
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",self.actId,"Advertise_pic")
	self.openGold = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",self.actId,"para1")
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
	end	
	
	--界面文本
	local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	self.ui.descLabel:setString(getLang(desc))	
	CCCommonUtilsForLua:setButtonTitle(self.ui.openButton, getLang("660047"))
	--自适应
	if self.ui.descLabel:getContentSize().height > 30 then		
		self.ui.descLabelBG:setScaleY((self.ui.descLabel:getContentSize().height+10) / 50)
	end
	self:changeBg()
    self:initEndTime()
end

function WelfareLuckyDrawNode:initEndTime()
    -- 结束时间
    --lefttime
    local startTime = 0
    local endTime = 0
	local act = self.actObj
	if act then
		startTime = act:getProperty("startTime")
		endTime = act:getProperty("endTime")
	end
    self.m_startTime = startTime
    self.m_endTime = endTime
    local now = getWorldTime()
	if self.m_startTime <= now and now < self.m_endTime then -- 进行中
        self:updateEndTime(0)
        self.entryEnd = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateEndTime(dt)
        end, 1, false))
    elseif self.m_startTime < self.m_endTime and self.m_endTime <= now then -- 已结束
        self.ui.m_lblTime:setString(getLang("4249604"))
    else -- 未开始或者没有数据
        local langId = "4249603"
        self.ui.m_lblTime:setString(getLang(langId))
    end
end

---替换界面图
function WelfareLuckyDrawNode:changeBg()
	--广告图
	-- local frame = self.actObj ~= nil and self.actObj:getAdFrame()  or nil
	local frame = CCLoadSprite:call("getSF", "activity_57534_bg.png")
	local bg = nil
	if frame then		 
		bg = cc.Sprite:createWithSpriteFrame(frame)		
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
	end
    bg:setAnchorPoint(cc.p(0.5, 1))	
	self.ui.bgNode:removeAllChildren()
	self.ui.bgNode:addChild(bg)

	--m_pNodeEffect
	local effectInfoStr = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",self.actId,"effect_info")
	if string.isNilOrEmpty(effectInfoStr) == false then
		local effectInfo = string.split(effectInfoStr,";")
		local spine =  utils.createSpineAnimation(effectInfo[1], effectInfo[2])
		if spine then 
			spine:setAnimation(0, effectInfo[3], true)
			self.ui.m_pNodeEffect:addChild(spine)
		end 
	end
 	
	--按钮
	frame = CCLoadSprite:call('getSF', self.actId..'_btn.png')
    if frame then
        self.ui.openButton:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        self.ui.openButton:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
        self.ui.openButton:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
	end
	
	--道具图标
	local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(self.itemId), "icon")..".png"
	frame = CCLoadSprite:call('getSF', iconStr)
	if frame then
		self.ui.keySprite:setSpriteFrame(frame)		
	end
	CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 65, true)
end

function WelfareLuckyDrawNode:updateEndTime(dt)
    local now = getWorldTime()
    local leftTime = self.m_endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang('681942', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.entryEnd then
            self:getScheduler():unscheduleScriptEntry(self.entryEnd)
            self.entryEnd = nil
        end
        CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView")
    end
end

function WelfareLuckyDrawNode:onEnter()	
	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_ACTIVITIES_DATA")
end


function WelfareLuckyDrawNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
    if self.entryEnd then
        self:getScheduler():unscheduleScriptEntry(self.entryEnd)
        self.entryEnd = nil
    end
end

--刷新
function WelfareLuckyDrawNode:updateUI()		
	local data = self.luckDrawCtl:getData(self.actId)
	if data then
		--道具数量		
		local toolInfo = ToolController:call("getToolInfoForLua",tonumber(data.needItemId))
		local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
		self.ui.keyNumber:setColor(cnt < data.needNum and cc.c3b(222,25,25) or cc.c3b(255,255,255))
		self.ui.keyNumber:setString(tostring(cnt).."/"..data.needNum)		
		
		--钥匙
		if nil ~= toolInfo then
			local frame = CCLoadSprite:call('getSF', toolInfo:getProperty("icon")..".png")
			if frame then
				self.ui.keySprite:setSpriteFrame(frame)
				CCCommonUtilsForLua:setSpriteMaxSize(self.ui.keySprite, 65, true)
			end
		end
		--有免费次数
		if data.freeTimes > 0 then			
			self.ui.limitLabel:setString(getLang("250074",data.freeTimes))			
		else
			--次数
			self.ui.limitLabel:setString(getLang("681578",data.openTimes,data.maxOpenTimes))
			self.ui.limitLabel:setColor(data.openTimes<data.maxOpenTimes and cc.c3b(255,255,255) or cc.c3b(222,25,25))
		end
		self.ui.openButton:setEnabled(true)
        self:refreshOpenCondition()
	
		--刷新小红点
		-- local dict = CCDictionary:create()
		-- dict:setObject(CCString:create("festivalLuckyDraw"), "1")
		-- CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
		-- CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
	end
end
--开启倒计时 --金币立即开启，倒计时结束开启
function WelfareLuckyDrawNode:refreshOpenCondition()
    local data = self.luckDrawCtl:getData(self.actId)
	if not data or data.isWaitOpen == nil or data.waitEnd== ""  then return end
	--等待倒计时
	if data.isWaitOpen  and data.waitEnd > getTimeStamp() then
		self.ui.m_nodeNowOpen:setVisible(false)
		if not self.entry then
			self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
				self:updateTime(dt)
					end, 1, false))
		end
	end
	local isCanReward = data.isWaitOpen and  getTimeStamp() >=  data.waitEnd
	local isCountDown = data.isWaitOpen and  getTimeStamp() <  data.waitEnd
	self.ui.m_nodeCountDown:setVisible( isCountDown)
	self.ui.m_btnNowOpen:setEnabled(true)
	self.ui.m_nodeNowOpen:setVisible(isCountDown )
	self.ui.openButton:setVisible(not data.isWaitOpen  or isCanReward)
	self.ui.openButton:setEnabled(true)
	self.ui.m_goldTxt:setString(self.openGold)
	local title = ""
	if not data.isWaitOpen then
		title = "660047"
	elseif isCanReward then
		title = "52226945"
	end
	CCCommonUtilsForLua:setButtonTitle(self.ui.openButton, getLang(title))
	
end
--倒计时
function WelfareLuckyDrawNode:updateTime(dt)
	local data = self.luckDrawCtl:getData(self.actId)
	if not data then return end
	local leftTime = data.waitEnd - getTimeStamp()
	if  leftTime > 0 then
		self.ui.m_lbCountDown:setString(format_time(leftTime))
	else
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		end
	    self:refreshOpenCondition()
	end
end


---请求数据
function WelfareLuckyDrawNode:reqData()	
	self.luckDrawCtl:reqData(self.actId)
end

---增加道具
function WelfareLuckyDrawNode:onClickAddBtn()
	local data = self.luckDrawCtl:getData(self.actId)
	if data and data.needItemId then		
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(data.needItemId))
	end
end

---打开宝箱
function WelfareLuckyDrawNode:onClickOpen()
	local data = self.luckDrawCtl:getData(self.actId)
	if data then
		if data.openTimes >= data.maxOpenTimes then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("681581"))
			return
		end

		if self.luckDrawCtl:getCanDrawTimes(self.actId) == 0 then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("681579"))
			return
		end
		if data.isWaitOpen ~= nil  and  data.isWaitOpen == false then
		    self.ui.openButton:setEnabled(false)
			self.luckDrawCtl:reqWaitOpen(self.actId)
			return
		end
		self.ui.m_btnNowOpen:setEnabled(false)
		self.ui.openButton:setEnabled(false)
		self.luckDrawCtl:doLuckyDrawAction(self.actId)
	end
end

---点击提示按钮
function WelfareLuckyDrawNode:onClickTipsBtn()
	local view = Drequire("commonView.commonTipsView"):create({text = getLang(self.desc_info)})
    PopupViewController:addPopupView(view)
end

---点击预览
function WelfareLuckyDrawNode:onClickPreviewBtn()
	local view = Drequire("game.FestivalActivities.luckyDraw.FestivalLuckyDrawPreview").create(self.actId)
	PopupViewController:addPopupView(view)
end

---每次点击进来进行刷新
function WelfareLuckyDrawNode:showFunc()
	self:updateUI()
end

return WelfareLuckyDrawNode