
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local superClass =  require("game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideBaseIcon")
--主线按钮
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()
--ThemeGuideMainIcon2------------------------------
local ThemeGuideMainIcon2 = class("ThemeGuideMainIcon2",superClass)

function ThemeGuideMainIcon2:ctor()
	self.super:ctor()
end 


function ThemeGuideMainIcon2:create(subConfig,pNode)
	local view = ThemeGuideMainIcon2.new()
	local ccbiName = "ThemeGuideMainIcon"..subConfig.type
	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{})
	if view:initNode(subConfig,pNode) then return view end
end

function ThemeGuideMainIcon2:initNode(subConfig,pNode)
	self.subConfig = subConfig
	self.pNode = pNode
	self.subHourDisOpen = subConfig.hour_distance_open
	self:registerTouch()

	self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", subConfig.activity_icon..".png"))
	if self.ui.m_iconName then
		self.ui.m_iconName:setString(getLang(subConfig.activity_name))
	end

	if string.isNilOrEmpty(self.subConfig.touchSize) == false and not self.iconLockAni then
		self.iconLockAni = utils.createSpineAnimation("sk_theme_9th_icon_suo.atlas","theme_9th_icon_suo.json")
		self.iconLockAni:setScale(0.37)
		self.ui.m_iconLockSp:addChild(self.iconLockAni)
	end

	self:refreshIcon(subConfig)
	
	self.ui.spineFogs:setVisible(false)
	self:initFogsSpine()
	self:requestEvent()
	return true
end

function ThemeGuideMainIcon2:refreshIcon(subConfig)
 	--状态
 	local state,time = ThemeGuideCtl:getConfigState(subConfig)
	if time ~= nil  and getTimeStamp() < time then
		if state == 0 and not string.isNilOrEmpty(self.subHourDisOpen) then
			self.leftTime = time - getTimeStamp()
		else
			utils.attachCDForLabel( self.ui.m_lbTime, tonumber(time),{{func = function ()
				self:refreshIcon(subConfig)
		  	end}})
		end
	end
	if self.leftTime then
		self.ui.m_lbTime:setAnchorPoint(self.leftTime > 0 and ccp(0.5, 0.5) or ccp(0, 0.5))
		self.ui.m_lbTime:setPositionX(self.leftTime > 0 and 35 or -9)
	end
	 self.ui.m_timeNode:setVisible(time ~= nil)
	 self.ui.m_iconLock:setVisible(state == 0)
	 self.ui.m_duihao:setVisible(false)
	 self.ui.m_sprIcon:setUseTouchScale(state < 2)
	 self.ui.m_sprIcon:setScale(0.7)
	
	 if state == 0 then --按钮变灰色
		 CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, true)
		 self.ui.m_lbTime:setColor(cc.c3b(251,255,155))
	 elseif  state == 1  then 
 
		 CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, false)
		 self.ui.m_lbTime:setColor(cc.c3b(238,240,179))-- 48,28,28
	 else 
		 CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, true)
		 self.ui.m_lbTime:setColor(cc.c3b(251,255,155))
	 end
	 self.ui.timeBg1:setVisible(state == 1)
	 self.ui.timeBg:setVisible(state == 0 or state == 2)

	self:setIconParam(subConfig, state)
end

function ThemeGuideMainIcon2:refreshRedP()

	local subConfig = self.subConfig
	local isVisible = false
	local state,time = ThemeGuideCtl:getConfigState(subConfig)

	isVisible = state == 1 and not ThemeGuideCtl:getLocalZhixianRed(subConfig.id)
	local  isVisible1 = subConfig.end_story  and (not ThemeGuideCtl:getPlotJump(subConfig.id,2)) and (state == 2)

	isVisible = isVisible or isVisible1
 
	self.ui.m_redPoint:setVisible(isVisible) 

 
end

function ThemeGuideMainIcon2:nodeFadeOut()
	local func =  cc.CallFunc:create(function ()
		--self.ui.m_nodeRoot:setVisible(true)
		self.fogsAction = false
		self:refreshIcon(self.subConfig)

		if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
			--ThemeGuidePowerView
			gNotifierCenter:trigger("ThemeGuidePowerView")
		end 
	end)

	if string.isNilOrEmpty(self.subConfig.touchSize) == false then
		local aniFunc =  cc.CallFunc:create(function ()
			local state,time = ThemeGuideCtl:getConfigState(self.subConfig)
			if state == 1 then
				self.iconLockAni:setAnimation(0, "animation", false)
			end
		end)
		self.ui.m_nodeRoot:runAction(cc.Sequence:create(aniFunc, cc.DelayTime:create(0.8),func))
		return -- 周年庆已显示
	end
	-- body
	self.ui.m_nodeRoot:setScale(0)
	--self.ui.m_nodeRoot:setOpacity(0)
	local scaleto = cc.ScaleTo:create(1,1)
	self.ui.m_nodeRoot:runAction(cc.Sequence:create(scaleto,func))
end

function ThemeGuideMainIcon2:initFogsSpine()
 -- body
  local spineName =   self.subConfig.cover_style
	
	if not spineName then
		-- body
		self:UpdateZOrder()
		return 
	end
	if not self.fogsSpine then --初始化迷雾
		-- body
		self.fogsSpine = ThemeGuideResController:getSpineByName(spineName)

		if self.fogsSpine  then
			-- body
			self.fogsSpine:setAnimation(0, "lock", true)
			self.fogsSpine:setZOrder(10)
			self.fogsSpine:setScale(0.8)
			self.ui.spineFogs:addChild(self.fogsSpine)
		end
		
	end
 

	self.ui.m_TouchNode:setZOrder(11)
	local touchSize = ThemeGuideCtl.FOGS_TOUCH_SIZE[spineName]
	if string.isNilOrEmpty(self.subConfig.touchSize) == false then
		touchSize = string.split(self.subConfig.touchSize,";")
		self.fogsSpine:setVisible(false) 
	end
	self.ui.m_TouchNode:setContentSize(cc.size(touchSize[1],touchSize[2]))
	self.ui.m_TouchNode:setPosition(ccp(-touchSize[1]/2,-touchSize[2]/2))
	self.ui.m_TouchNode:setOpacity(0)
	self.fogsSpineState = 2 -- 未解锁 
	self.ui.spineFogs:setVisible(false)

end

function ThemeGuideMainIcon2:updateFogsSpine(state)
        local isVisible =  (state ==1 or state == -1)
		if not self.fogsSpine then
			self.ui.m_nodeRoot:setVisible(true) --米有迷雾直接显示
			return
		end

		self.ui.spineFogs:setVisible(isVisible)
		self.ui.m_nodeRoot:setVisible( (not isVisible or self.subConfig.typeBubbleSprite == ThemeGuideCtl.ICON_TYPE.kuang) or string.isNilOrEmpty(self.subConfig.touchSize) == false)

		
		self.fogsSpineState = state
		if self.fogsSpine then
			-- body
			if state == 1 then
				self.fogsSpine:setAnimation(0, "unlcok", true)
				self:runTipAction()
			end
		end
		self:refreshIcon(self.subConfig)
        
		if not  isVisible then
			-- body
			self:UpdateZOrder()

			if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
				gNotifierCenter:trigger("ThemeGuidePowerView")
			end 
		end
		
end

function ThemeGuideMainIcon2:UpdateZOrder()
  
	 if self.pNode then
		-- body
		self.pNode:setZOrder(99)
	 end
end

function ThemeGuideMainIcon2:touchIcon()
 --状态
 local subConfig = self.subConfig
 local state,time = ThemeGuideCtl:getConfigState(subConfig)

 	if state == 0 then
		if subConfig.activity_opentip then 
			CCCommonUtilsForLua:call("flyHint", "", "", getLang(subConfig.activity_opentip))
			return
		end
	 	--弹出倒计时
	 	ThemeGuideCtl:showCountDown({endTime = time,name = subConfig.activity_name,desc = subConfig.activity_desc})
 elseif state == 1 then
	 --进行中
	 --   当前版本小于目标版本
	 if   subConfig.version and subConfig.version~= ""   and  (not ThemeGuideCtl:isAppVersionBigThan(subConfig.version))  then
		 
		 CCCommonUtilsForLua:call("flyHint", "", "", getLang("145035"))
		 return 
	  end 
	  
	 -- self:nodeFadeOut()
	 if subConfig.type == ThemeGuideCtl.ICON_TYPE.kuang then -- 可解锁先解锁  有采集先采集 没有责跳转
		 
		 --self:collectUnlock(self.subConfig.id)
		 ThemeGuideResController:touchCollectIcon(subConfig)
	 else
		 ThemeGuideCtl:JumpChangeView(subConfig.id,true)
	 end 
		 -- body
	   -- CCCommonUtilsForLua.jumpToTarget("1001",subConfig.id)
	 if subConfig.type ~= ThemeGuideCtl.ICON_TYPE.zhuxian then  
		 -- body
		 self:refreshRedP(subConfig.type)
	 end
	 
 elseif state == 2 then

		 ThemeGuideCtl:JumpChangeViewEnd(subConfig.id)
		 -- body
 end
end



function ThemeGuideMainIcon2:onTouchBegan( x,y )
 --可解锁
 if self.ui.m_TouchNode and isTouchInsideVis(self.m_TouchNode, x, y) then --检测晕
	 -- body
	 if self.fogsSpineState == -1 then --不可解锁
		 -- body
		 self.touchPos = ccp(x,y)
		 return false 
	 
	 elseif self.fogsSpineState ==  1 then
		 -- body
		 self.touchPos = ccp(x,y)
		 return true 
	 end	
	 
 end

 if  self:isVisible(true) and (touchInside(self.ui.m_sprIcon, x, y) or isTouchInsideVis(self.ui.BubbleSprite,x,y)) then
	 self.ui.m_sprIcon:setTouchScaled(true)
	 self.touchPos = ccp(x,y)
	 return true
 end
 self.touchPos = ccp(x,y)
 return false

end


function ThemeGuideMainIcon2:onTouchEnded(x, y)
   

  local  dx = math.abs(self.touchPos.x  - x ) 
  local  dy = math.abs(self.touchPos.y  - y ) 

  if dx > 10 or dy > 10 then
	 -- body
	 return  
  end

  if self.fogsSpineState ==  1 then
	
	if self.fogsAction and self.fogsAction == true then return end

	 ThemeGuideCtl:requestCoverUnlock(self.subConfig.id) 
  else 

	 if self.fogsSpine and  self.ui.spineFogs:isVisible()  then --有云的情况下不相应按键
		 -- body
		 return
	 end
	 self:touchIcon()
	 self.ui.m_sprIcon:setTouchScaled(false)
  end 
 

end
function ThemeGuideMainIcon2:fogsUnlock(fogsId) 
 -- body
	 
	if self.fogsAction and self.fogsAction == true then
		-- body
		return 
	end
	 if self.subConfig.id == fogsId then
	 -- body
		 local function playEnd()
			 self.ui.spineFogs:setVisible(false)
			 self.ui.m_nodeRoot:setVisible(true)
			 self.fogsSpineState =  2
			 
		
			 self:nodeFadeOut()
             self:refreshRedP() 
			 self:UpdateZOrder()
			 
		 end
		 --延时弹出倒计时
		 self.fogsAction = true
		 self.fogsSpine:setAnimation(0, "fadeout", false)

		 self.ui.m_nodeTip:stopAllActions()
		 self.ui.m_nodeTip:setVisible(false)
		 local dTime = 1.5
		 if self.fogsSpine and self.fogsSpine:isVisible() == false then
			dTime = 0.5
		 end
		 runTimeDelayFunc(self, playEnd, dTime)
	end 
end


function ThemeGuideMainIcon2:collectUnlock(id) 
 -- body
	
  if self.subConfig.id == id then  -- 解锁成功动画
	  
	 self.ui.BubbleSprite:setVisible(false)
	 
	 local rect = self.ui.m_pClippingRectangleNode1:getClippingRegion()
	 local witdth = rect.width 
	 rect.width  = 0
	 self.ui.m_pClippingRectangleNode1:setClippingRegion(rect) 
	 local speed = witdth/20
	 local times = 1
	 local function updateTime()
		 -- body
		 
		  rect.width = speed *  times
		  self.ui.m_pClippingRectangleNode1:setClippingRegion(rect) 
		  times = times + 1;
		  if rect.width >= witdth then
			 -- body
			 self.ui.m_pNodeTime:setVisible(false)
			 self:closeSchedule()
			 CCCommonUtilsForLua:call("flyHint", "", "", getLang("684339"))

		  end
	 end

	 if not self.v_scheduleId then
		 self.ui.m_pNodeTime:setVisible(true)
		 self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) updateTime(dt) end, 0.05, false)
	 end
	 	 
  end 
end





function ThemeGuideMainIcon2:onEnter()
 	self:refreshRedP()
end


function ThemeGuideMainIcon2:runTipAction()
    -- 指示动画
	self.ui.m_nodeTip:setZOrder(12)
    self.ui.m_nodeTip:stopAllActions()
    self.ui.m_nodeTip:setVisible(true)
  
    local startX = 0
    local startY = 0
	self.ui.m_nodeTip:setPosition(ccp(startX, startY))
    local moveTo1 = cc.MoveTo:create(0.5, ccp(startX+5, startY-15))
    local moveTo2 = cc.MoveTo:create(0.5, ccp(startX, startY))
    local rpt = cc.RepeatForever:create(cc.Sequence:create(moveTo1, moveTo2))
    self.ui.m_nodeTip:runAction(rpt)
end

--更新矿函数

function ThemeGuideMainIcon2:requestEvent()

	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.refreshRedP,self)
	gNotifierCenter:listen("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 
	gNotifierCenter:listen("autoReqCoverUnlock", self.autoReqCoverUnlock, self) 

end
function ThemeGuideMainIcon2:onCleanup()
 -- body
	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.refreshRedP,self)
	gNotifierCenter:ignore("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 
	gNotifierCenter:ignore("autoReqCoverUnlock", self.autoReqCoverUnlock, self) 

	if self.ui.m_nodeTip then
	   self.ui.m_nodeTip:stopAllActions()
	end

	self:closeSchedule()
	self:closeSchedule1()
end
function ThemeGuideMainIcon2:onEnter()
	self:refreshRedP()

	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onUpdateTime(dt)
	end, 1, false))
	self:onUpdateTime(0)
end
function ThemeGuideMainIcon2:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end
function ThemeGuideMainIcon2:onUpdateTime(dt)
	if string.isNilOrEmpty(self.leftTime) then
		return
	end
	if self.leftTime > 0 then
		self.leftTime =  self.leftTime - dt
		local hour = math.floor(self.leftTime / 3600)
		if hour >= atoi(self.subHourDisOpen) then
			local day = math.floor(hour / 24)
			hour = hour - day * 24
			self.ui.m_lbTime:setString(string.format("%dd", day))
		else 
			self.ui.m_lbTime:setString(getLang("52575385"))
		end
	else
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
		self.ui.m_lbTime:setString("")
	end
end
function ThemeGuideMainIcon2:setIconParam(subConfig,state)
	if not string.isNilOrEmpty(subConfig.icon_para) then 
		local paramArr = string.split(subConfig.icon_para,";")
		if paramArr[1] and not string.isNilOrEmpty(paramArr[1])  then 
			self.ui.m_sprIcon:setScale(0.6)
			local scaleNum = tonumber(paramArr[1])
			if scaleNum > 1 then self.ui.m_redPoint:setScale(0.2) end
			self.ui.m_pIconNode:setScale(scaleNum)
		end
		if paramArr[2] then 
			self.ui.m_timeNode:setPositionY(tonumber(paramArr[2]))
		end
		if paramArr[3] then 
			self.ui.m_shadow:setVisible(paramArr[3] == "1")
		end
		if paramArr[4] then 
			-- self.ui.m_iconLockBg:setVisible(state == 0 and paramArr[4] == "1")
			if string.isNilOrEmpty(self.subConfig.touchSize) == false and paramArr[4] == "1" then
				local visibleSp = state == 0 or (state == 1 and self.fogsSpineState ~= 2 ) 
				self.ui.m_iconLockSp:setVisible(visibleSp)
				local grayState = state ~= 1 or (state == 1 and self.fogsSpineState ~= 2)
                CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, grayState)
				self.ui.m_iconLock:setVisible(false)
			end
		end
		if paramArr[5] and not string.isNilOrEmpty(paramArr[5]) then 
			self.ui.m_pIconName:setVisible(tonumber(paramArr[5]) ~= 0)
			self.ui.m_pIconName:setPositionY(tonumber(paramArr[5]))
		end
	end
end
function ThemeGuideMainIcon2:autoReqCoverUnlock(fogsId)
	if self.subConfig.id == fogsId and self.fogsSpineState ==  1 then
		if self.fogsAction and self.fogsAction == true then return end
		ThemeGuideCtl:requestCoverUnlock(self.subConfig.id)
	end
end

return ThemeGuideMainIcon2
