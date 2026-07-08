
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local superClass =  require("game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideBaseIcon")
--主线按钮
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()

--ThemeGuideMainIcon32------------------------------
local ThemeGuideMainIcon3= class("ThemeGuideMainIcon3",superClass)

function ThemeGuideMainIcon3:ctor()
	self.super:ctor()
end 

function ThemeGuideMainIcon3:create(subConfig,pNode)
	local view = ThemeGuideMainIcon3.new()
	local ccbiName = "ThemeGuideMainIcon"..subConfig.type
	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{})
	if view:initNode(subConfig,pNode) then return view end
end

function ThemeGuideMainIcon3:initNode(subConfig,pNode)
	self.subConfig = subConfig
	self.pNode = pNode
	self:registerTouch()

	self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", subConfig.activity_icon..".png"))
	if self.ui.m_iconName then
		self.ui.m_iconName:setString(getLang(subConfig.activity_name))
	end

    local state,time = ThemeGuideCtl:getConfigState(self.subConfig)
	if self.ui.BubbleSprite and state ~=2 then
		-- body
		ThemeGuideResController:playNodeShakeState(self.ui.BubbleSprite)
	end

	if self.ui.m_pClippingRectangleNode1 then
		-- body
		tolua.cast(self.ui.m_pClippingRectangleNode1, "cc.ClippingRectangleNode")
	end

	self:refreshIcon(subConfig)
	
	self.ui.spineFogs:setVisible(false)
	self:initFogsSpine()
	self:requestEvent()
	return true
end

function ThemeGuideMainIcon3:updateResSprite(pngName)
 -- body
 self.ui.m_pNodeResIcon:removeAllChildren()
 local sprite = ThemeGuideResController:getResSprite(pngName)
 if sprite then
	 -- body
	 sprite:setScale(0.5)
	 self.ui.m_pNodeResIcon:addChild(sprite)
 end

end
function ThemeGuideMainIcon3:updateCollectByState()
 -- body
 
	local collectState , collect=  ThemeGuideResController:getCollectState(self.subConfig.gotype_para)
	
	self.ui.m_iconLock:setVisible(false)
	self.ui.m_duihao:setVisible(false)
	self.ui.m_timeNode:setVisible(false)
	self.ui.m_redPoint:setVisible(false)
	self.ui.m_sprIcon:setScale(0.7)
	
	
	local isVisible = self.ui.spineFogs:isVisible()
	local isVisible1 = false
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, false)
	if collectState == ThemeGuideResController.COLLOECT_STATE.ERROR then return end

	if collectState == ThemeGuideResController.COLLOECT_STATE.LOCK then
		
		-- self.ui.BubbleSprite:setVisible(true)
		self.ui.m_iconLock:setVisible(true)
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprIcon, true)
		--self:updateResSprite("dunhuang_suo.png")

	elseif collectState == ThemeGuideResController.COLLOECT_STATE.UNLOCKING then

		isVisible1 = true
		self:updateResSprite("dunhuang_duihao.png")
	elseif collectState == ThemeGuideResController.COLLOECT_STATE.NOT_COLLECTABLE then

	elseif collectState == ThemeGuideResController.COLLOECT_STATE.COLLECTABLE then
		isVisible1 = true
		local  pngName = CCCommonUtilsForLua:call("getIcon", tostring(collect.resource_item))
		--self:updateResSprite("dunhuang_duihao.png")
		self:updateResSprite(pngName)
	end

	local state,time = ThemeGuideCtl:getConfigState(self.subConfig)
	self.ui.BubbleSprite:setVisible(isVisible1 and  (not isVisible) and state ~=2 )
    
	self.resType = collectState
end

function ThemeGuideMainIcon3:refreshIcon(subConfig)
 --状态
 local state,time = ThemeGuideCtl:getConfigState(subConfig)
 
 if time ~= nil  and getTimeStamp() < time then
	 utils.attachCDForLabel( self.ui.m_lbTime, tonumber(time),{{func = function ()
		   self:refreshIcon(subConfig)
	 end}})
 end
	self:updateCollectByState()
end

function ThemeGuideMainIcon3:refreshRedP()

end

function ThemeGuideMainIcon3:nodeFadeOut()
	-- body
	self.ui.m_nodeRoot:setScale(0)
	local func =  cc.CallFunc:create(function ()
		self.fogsAction = false
		self:refreshIcon(self.subConfig)
	end)
	local scaleto = cc.ScaleTo:create(1,1)
	self.ui.m_nodeRoot:runAction(cc.Sequence:create(scaleto,func))

end
-- function ThemeGuideMainIcon3:initFogsSpine()
--  -- body
--   local spineName =   self.subConfig.cover_style
	
-- 	if not spineName then
-- 		-- body
-- 		self:UpdateZOrder()
-- 		return 
-- 	end
-- 	if not self.fogsSpine then --初始化迷雾
-- 		-- body
-- 		self.fogsSpine = ThemeGuideResController:getSpineByName(spineName)

-- 		if self.fogsSpine  then
-- 			-- body
-- 			self.fogsSpine:setAnimation(0, "lock", true)
-- 			self.fogsSpine:setZOrder(10)
-- 			self.fogsSpine:setScale(0.8)
-- 			self.ui.spineFogs:addChild(self.fogsSpine)
-- 		end
		
-- 	end
 

-- 	self.ui.m_TouchNode:setZOrder(11)
-- 	local touchSize = FOGS_TOUCH_SIZE[spineName]
-- 	self.ui.m_TouchNode:setContentSize(cc.size(touchSize[1],touchSize[2]))
-- 	self.ui.m_TouchNode:setPosition(ccp(-touchSize[1]/2,-touchSize[2]/2))
-- 	self.ui.m_TouchNode:setOpacity(0)
-- 	self.fogsSpineState = 2 -- 未解锁 
-- 	self.ui.spineFogs:setVisible(false)

-- end

function ThemeGuideMainIcon3:updateFogsSpine(state)
 -- body

        local isVisible =  (state ==1 or state == -1)
		if not self.fogsSpine then
			-- body
			self.ui.m_nodeRoot:setVisible(true) --米有迷雾直接显示

			return
		end
		


		self.ui.spineFogs:setVisible(isVisible)
		self.ui.m_nodeRoot:setVisible( (not isVisible or self.subConfig.typeBubbleSprite == ThemeGuideCtl.ICON_TYPE.kuang) )

		
		self.fogsSpineState = state
		if self.fogsSpine then
			if state == 1 then
				self.fogsSpine:setAnimation(0, "unlcok", true)
				self:runTipAction()
			end
		end
		self:refreshIcon(self.subConfig)
        
		if not  isVisible then
			self:UpdateZOrder()
		end
		
end


function ThemeGuideMainIcon3:touchIcon()
 --状态
 local subConfig = self.subConfig
 local state,time = ThemeGuideCtl:getConfigState(subConfig)

	if state == 0 then
		--弹出倒计时
		ThemeGuideCtl:showCountDown({endTime = time,name = subConfig.activity_name,desc = subConfig.activity_desc})
	elseif state == 1 then
		--进行中
		--   当前版本小于目标版本
		if   subConfig.version and subConfig.version~= ""   and  (not ThemeGuideCtl:isAppVersionBigThan(subConfig.version))  then
			
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("145035"))
			return 
		end 


			ThemeGuideResController:touchCollectIcon(subConfig)

	elseif state == 2 then

			ThemeGuideCtl:JumpChangeViewEnd(subConfig.id)
			-- body
	end
end



function ThemeGuideMainIcon3:onTouchBegan( x,y )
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

function ThemeGuideMainIcon3:fogsUnlock(fogsId) 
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
			 self:updateCollectByState()
             self:refreshRedP() 
			 self:UpdateZOrder()
			 
		 end
		 --延时弹出倒计时
		 self.fogsAction = true
		 self.fogsSpine:setAnimation(0, "fadeout", false)

		 self.ui.m_nodeTip:stopAllActions()
		 self.ui.m_nodeTip:setVisible(false)
		 runTimeDelayFunc(self, playEnd, 1.5)
	end 
end


function ThemeGuideMainIcon3:collectUnlock(id) 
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
			 self:updateCollectByState()
			 CCCommonUtilsForLua:call("flyHint", "", "", getLang("684339"))

		  end
	 end

	 if not self.v_scheduleId then
		 self.ui.m_pNodeTime:setVisible(true)
		 self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) updateTime(dt) end, 0.05, false)
	 end
	 	 
  end 
end

function ThemeGuideMainIcon3:getParentPos()

	local posx  =  self:getParent():getPositionX()
	local posy  = self:getParent():getPositionY()
	
	return ccp(posx,posy)
end 

function ThemeGuideMainIcon3:collectUpdate(id)

 --if self.subConfig.id == id then
	 -- body
	 self:updateCollectByState()
 --end

end 

function ThemeGuideMainIcon3:collectCollect(config) --气泡消失

 if self.subConfig.id == config.id then
	 -- body
	 
	 self.ui.BubbleSprite:setVisible(false)

	 local backData = {}
	 backData.pos = self:getParentPos()
	 backData.guideId =  self.subConfig.start_story or "52545723"
	 gNotifierCenter:trigger("msg_resOpen_guide",backData )

 end 

end 

function ThemeGuideMainIcon3:onEnter()
 	self:refreshRedP()
end


--更新矿函数
function ThemeGuideMainIcon3:updateResState()
	
	
	local isVisible = self.ui.spineFogs:isVisible()

	if(isVisible) then return end
    
	if self.resType and self.resType == ThemeGuideResController.COLLOECT_STATE.NOT_COLLECTABLE then
       

		local type = self.subConfig.gotype_para  

		local isView ,collect = ThemeGuideResController:isCollect(type)
    	if not isView then return end
   
		local  pngName = CCCommonUtilsForLua:call("getIcon", tostring(collect.resource_item))
		self:updateResSprite(pngName)
		local state,time = ThemeGuideCtl:getConfigState(self.subConfig)
		self.ui.BubbleSprite:setVisible(state ~= 2)

        self.resType = ThemeGuideResController.COLLOECT_STATE.COLLECTABLE

	end
	
end


function ThemeGuideMainIcon3:requestEvent()

	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.refreshRedP,self)
	gNotifierCenter:listen("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 

	gNotifierCenter:listen("MSG_COLLECT_UNLOCK", self.collectUnlock, self) -- 矿点解锁动画 
	gNotifierCenter:listen("MSG_COLLECT_UPDATE", self.collectUpdate, self) --矿点状态更新
	gNotifierCenter:listen("MSG_COLLECT_COLLECT", self.collectCollect, self) --收集
	self.v_scheduleId1 = self:getScheduler():scheduleScriptFunc(function(dt) self:updateResState(dt) end, 30, false) --一分钟一刷新
end
function ThemeGuideMainIcon3:onCleanup()
 -- body
	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.refreshRedP,self)
	gNotifierCenter:ignore("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 
	gNotifierCenter:ignore("MSG_COLLECT_UNLOCK", self.collectUnlock, self)
	gNotifierCenter:ignore("MSG_COLLECT_UPDATE", self.collectUpdate, self)
	gNotifierCenter:ignore("MSG_COLLECT_COLLECT", self.collectCollect, self) --收集更新矿点
	if self.ui.m_nodeTip then
		self.ui.m_nodeTip:stopAllActions()

	end
	self:closeSchedule()
	self:closeSchedule1()
end
function ThemeGuideMainIcon3:onExit()


 	

end

return ThemeGuideMainIcon3
