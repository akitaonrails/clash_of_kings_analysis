local FestivalActCakeWarNode = class("FestivalActCakeWarNode", cc.Layer)

function FestivalActCakeWarNode:ctor(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName","ThrowCake_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActCakeWarNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActCakeWarCtr").getInstance()
	self.actId = actId
	
end

function FestivalActCakeWarNode:create(actId, ccb_ui)
	local node = FestivalActCakeWarNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActCakeWarNode:initNode( )
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnEatCake, getLang("650291"))     
    self.controller:reqData(self.actId)
     

	return true
end

function FestivalActCakeWarNode:refreshUI()
    self.ui.m_btnEatCake:setVisible(self.controller.state > 0)
    self.ui.m_btnEatCake:setEnabled(self.controller.state == 1)
	self.ui.m_lbTip:setVisible(self.controller.leftTime > 1)
	self.ui.m_sprTextBg:setVisible(self.controller.leftTime > 1)

    local leftTimes = math.max(self.controller.eatLimit - self.controller.eatCount,0)
	self.ui.m_lbLeftTimes:setString(getLang("650290",leftTimes))
    self.ui.m_lbCakeNum:setString("x"..self.controller.bulletAllCount)

	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	
	---蛋糕状态
	self.ui.m_nodeBg:removeAllChildren()
	local bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "bg_pic")
	local cakePic =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "cake_pic")
	local bg = nil
	if  CCLoadSprite:call("getSF", bgPic)  then
        bg = CCLoadSprite:createSprite(bgPic)     
	else
         bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
         bg:setScale(0.85)  
	end


	self.ui.m_nodeBg:addChild(bg)

	---蛋糕
	local cake = CCLoadSprite:createSprite(cakePic)  
	local  pos = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "para4"),",")
    if #pos > 1 then
       cake:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
    end
	
	self.ui.m_nodeBg:addChild(cake)

	--蛋糕准备阶段，可以品尝阶段都需要定时器在时间结束点请求刷新		
	CCCommonUtilsForLua:call("setSpriteGray", cake, self.controller.state == 0)--蛋糕置灰
	self.ui.m_lbTip:setPositionY(self.controller.state == 0 and 0 or 65)
	self.ui.m_sprTextBg:setPositionY(self.controller.state == 0 and 0 or 65)

	--有结束时间点就注册定时器
	if self.controller.leftTime > 0 then
		--倒计时
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:onUpdateTime(dt) end, 1, false))
		self:onUpdateTime(0)
	end

    local progress = math.min(self.controller.eatCount / self.controller.eatLimit,1)
	self.ui.m_barPro:setScaleX(progress)
end


function FestivalActCakeWarNode:onUpdateTime(dt)
	if self.controller.leftTime > 0 then
		self.controller.leftTime  = self.controller.leftTime - dt
		if self.controller.state == 0 then
			self.ui.m_lbTip:setString(getLang("650289",CC_SECTOA(self.controller.leftTime)))
		else
			self.ui.m_lbTip:setString(CC_SECTOA(self.controller.leftTime))
		end
	else
		self.ui.m_lbTip:setString("")
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		---1延时1秒钟  刷新状态
		runTimeDelayFunc(self, function()
			self.controller:reqData(self.actId)
		end, 0.5)
		end
	end

end


function FestivalActCakeWarNode:onEnter( )
     registerScriptObserver(self, self.refreshUI, "FestivalActCakeWar_refresh")
end



function FestivalActCakeWarNode:onExit( )
     unregisterScriptObserver(self, "FestivalActCakeWar_refresh")

        if self.entry then
           self:getScheduler():unscheduleScriptEntry(self.entry)
           self.entry = nil
        end
end
function FestivalActCakeWarNode:onClickEatCakeBtn( ... )
	self.ui.m_btnEatCake:setEnabled(false)
	self.controller:reqEatData(self.actId)
	  
end

function FestivalActCakeWarNode:onClickDetailBtn( ... )
	local params = {}
	local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",self.actId, "para5")
	params = string.split(para5,";")
	for i=1,5 do
		params[i] = params[i] ~= "" and params[i] or ""
	end
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("650458",params[1],params[2],params[3],params[4],params[5]))
	PopupViewController:addPopupView(view)
end


return FestivalActCakeWarNode