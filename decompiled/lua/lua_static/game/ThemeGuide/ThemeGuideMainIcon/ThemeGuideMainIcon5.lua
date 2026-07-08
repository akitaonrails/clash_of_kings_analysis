 --基础Icon
local FOGS_TOUCH_SIZE = {

 ["theme_cover_big"] = {300,200},
 ["theme_cover_mid"] = {250,150},
 ["theme_cover_small"] = {200,150},
}


local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()



local superClass =  require("game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideBaseIcon")
--主线按钮

--ThemeGuideMainIcon5------------------------------
local ThemeGuideMainIcon5 = class("ThemeGuideMainIcon4",superClass)

function ThemeGuideMainIcon5:ctor()
	self.super:ctor()
end 
--ThemeGuideMainIcon5------------------------------
function ThemeGuideMainIcon5:create(subConfig,pNode)
	local view = ThemeGuideMainIcon5.new()
	ThemeGuideCtl.storyid = 0
	local ccbiName = "ThemeGuideMainIcon"..subConfig.type
	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{"onControlClose"})
	self.canTouh = fasle
	if view:initNode(subConfig,pNode) then return view end
end

function ThemeGuideMainIcon5:onControlClose(nextConfigId)
     
	self.ui.m_pNodeStory:setVisible(false)
	ThemeGuideCtl:setStorySign(self.subConfig.id,true)
	self.pNode:setZOrder(99 - tonumber(self.specialConfig.story_num))
	ThemeGuideCtl:updateNextStoryCondifig()	
end 
function ThemeGuideMainIcon5:updateStory(nextConfigId)

	if self.subConfig.id == nextConfigId then 
        self.pNode:setZOrder(99)
		self.ui.m_pNodeStory:setVisible(true)
		
		local story = getLang(self.specialConfig.des)
		self.ui.m_pLabelStory:setString(story)

		local textHeight = self.ui.m_pLabelStory:getContentSize().height
		local textWidth =  self.ui.m_pLabelStory:getContentSize().width
		self.ui.m_pLayerSt:setContentSize(cc.size(textWidth,textHeight))
		self.ui.m_pLayerSt:setPositionY(-100)
	--	self.ui.m_pLabelStory:setPosition(ccp(0,0))
	    local dsMax = 0
	     if textHeight <= 100 then 
			dsMax = 0
		 else 
			dsMax  =   textHeight -100
		 end 
       
		if not self.v_scheduleStoryId then

			local  update = function()
				 local  offset = self.ui.m_pLayerSt:getPositionY() + 0.75
				 self.ui.m_pLayerSt:setPositionY(offset)
				if  offset > dsMax then 
					self.canTouh = true
					self:getScheduler():unscheduleScriptEntry(self.v_scheduleStoryId)
					self.v_scheduleStoryId = nil
				end  
			end 
			self.v_scheduleStoryId = self:getScheduler():scheduleScriptFunc(update, 0.002, false)
		end
	end 
end 




function ThemeGuideMainIcon5:initNode(subConfig,pNode)
	self.subConfig = subConfig
	self.specialConfig  =  ThemeGuideCtl:getSpecialModel(subConfig.sub_info)
	self.pNode = pNode
	
	self:registerTouch()
    self.ui.m_pNodeInfoBox:setVisible(false)
	self.ui.m_pNodeStory:setVisible(false)
	self.pNode:setZOrder(99-tonumber(self.specialConfig.story_num))
	if self.specialConfig.spineName then 
		local  atlas = "sk_"..self.specialConfig.spineName..".atlas"
		local  json =  self.specialConfig.spineName..".json"

		--self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", self.specialConfig.icon..".png"))
		
		self.spine =  utils.createSpineAnimation(atlas,json)

		if self.spine then 
			self.spine:setPosition(ccp(0,75))
			self.spine:setAnimation(0, "animation", true)
			self.ui.m_sprIcon:addChild(self.spine)
		end 
		
	end 
	if self.ui.m_iconName then
		self.ui.m_iconName:setString(getLang(self.specialConfig.name))
	end
	--  Dprint("@@@@@", getLang(self.specialConfig.des) )   
	if  self.specialConfig.tittleOffset and self.specialConfig.tittleOffset ~= "" then 
		local posArray = string.split(self.specialConfig.tittleOffset,"|")
		local x =   tonumber(posArray[1])
		local y =   tonumber(posArray[2])
		self.ui.m_pNodeInfoBox:setPosition(ccp(x,y))
	--月亮 20|20 房子 170｜120 灯 170｜120 大锅饭  0｜-50 马  鹰 10｜75
	 --   self.ui.m_pNodeInfoBox:setPosition(ccp(80,80))
	end 
	 
	
	self:refreshIcon(subConfig)
	
	self.ui.spineFogs:setVisible(false)
	self:initFogsSpine()
	self:requestEvent()

	if  self.specialConfig.touchsize and self.specialConfig.touchsize ~= "" then 
		local posArray = string.split(self.specialConfig.touchsize,"|")
		local x =   tonumber(posArray[1])
		local y =   tonumber(posArray[2])
		self.ui.m_TouchEvent:setPosition(ccp(-x/2,0))
		self.ui.m_TouchEvent:setContentSize(cc.size(x,y))
	end 

	if  self.specialConfig.storyNodeOffest and self.specialConfig.storyNodeOffest ~= "" then 
		local posArray = string.split(self.specialConfig.storyNodeOffest,"|")
		local x =   tonumber(posArray[1])
		local y =   tonumber(posArray[2])

		--灯 0｜100  商店 100｜150  手抓饭 0｜150 鹰 -220｜150 鼓 0｜150
		--self.ui.m_pNodeStory:setPosition(ccp(0,150))
		self.ui.m_pNodeStory:setPosition(ccp(x,y))
	end 

	self.ui.m_TouchEvent:setOpacity(0)


	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(0,0)) 
			particle:setScale(0.35)
			self.ui.m_pNodePr:addChild(particle)
		end
	end

	return true
end

function ThemeGuideMainIcon5:updateResSprite(pngName)
 -- body
 self.ui.m_pNodeResIcon:removeAllChildren()
 local sprite = ThemeGuideResController:getResSprite(pngName)
 if sprite then
	 -- body
	 sprite:setScale(0.5)
	 self.ui.m_pNodeResIcon:addChild(sprite)
 end

end

	
function ThemeGuideMainIcon5:refreshIcon(subConfig)
 --状态


 local state,time = ThemeGuideCtl:getConfigState(subConfig)
 self.state  = state
-- self.endTime = time
 self.endTime = time
--  if time ~= nil  and getTimeStamp() < time then
-- 	 utils.attachCDForLabel( self.ui.m_lbTime, tonumber(time),{{func = function ()
-- 		   self:refreshIcon(subConfig)
-- 	 end}})
--  end
	self.ui.m_timeNode:setVisible(time ~= nil)
	self.ui.m_iconLock:setVisible(state == 0)
	self.ui.m_duihao:setVisible(false)

    if state ~= 2  then
		-- body
		if not self.v_scheduleUpTimeId and self.endTime > getTimeStamp() then
			self:updateTimeDown(1)
			self.v_scheduleUpTimeId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTimeDown(dt) end, 1, false)
	   end
	else 
		self.ui.m_timeNode:setVisible(true)
		self.ui.m_lbTime:setString(getLang("4249604"))
	end


    if self.spine then 
	 	self.spine:setVisible(state == 1)
		-- self.spine:setVisible(not (state == 1))
	end 

end

function ThemeGuideMainIcon5:refreshRedP()

end

function ThemeGuideMainIcon5:nodeFadeOut()
	-- body
	self.ui.m_nodeRoot:setScale(0)
	--self.ui.m_nodeRoot:setOpacity(0)
	local func =  cc.CallFunc:create(function ()
		--self.ui.m_nodeRoot:setVisible(true)
		self.fogsAction = false
		self:refreshIcon(self.subConfig)

		if self.subConfig.gotype == ThemeGuideCtl.GO_TYPE.GO_TYPE_140 then
			--ThemeGuidePowerView
			gNotifierCenter:trigger("ThemeGuidePowerView")
		end 
	end)
	local scaleto = cc.ScaleTo:create(1,1)
	self.ui.m_nodeRoot:runAction(cc.Sequence:create(scaleto,func))
end
function ThemeGuideMainIcon5:initFogsSpine()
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
	local touchSize = FOGS_TOUCH_SIZE[spineName]
	self.ui.m_TouchNode:setContentSize(cc.size(touchSize[1],touchSize[2]))
	self.ui.m_TouchNode:setPosition(ccp(-touchSize[1]/2,-touchSize[2]/2))
	self.ui.m_TouchNode:setOpacity(0)
	self.fogsSpineState = 2 -- 未解锁 
	self.ui.spineFogs:setVisible(false)



end

function ThemeGuideMainIcon5:updateFogsSpine(state)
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

function ThemeGuideMainIcon5:UpdateZOrder()
  
	--  if self.pNode then
	-- 	-- body
	-- 	self.pNode:setZOrder(99)
	--  end
end

function ThemeGuideMainIcon5:touchIcon()
 --状态
 local subConfig = self.subConfig
 local state,time = ThemeGuideCtl:getConfigState(subConfig)

	if state == 0 then
		--弹出倒计时
		--ThemeGuideCtl:showCountDown({endTime = time,name = subConfig.activity_name,desc = subConfig.activity_desc})
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
	elseif state == 1 then
		--进行中
		--   当前版本小于目标版本
		if   subConfig.version and subConfig.version~= ""   and  (not ThemeGuideCtl:isAppVersionBigThan(subConfig.version))  then
			
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("145035"))
			return 
		end 
		--CCCommonUtilsForLua:call("flyHint", "", "", getLang("52575269"))
		     
		  if subConfig.Bi_Key_Str and  subConfig.Bi_Key_Str ~= ""  then 
			LogController:postEventLog(subConfig.Bi_Key_Str)
		  end 

		  ThemeGuideCtl:JumpChangeView(subConfig.id,true)
	
	elseif state == 2 then --活动已结束
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("105801"))
					
			-- body
	end
end


function ThemeGuideMainIcon5:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 elseif eventType == "moved" then  
		 return self:onTouchMoved(x, y)  
	 else 
		 return self:onTouchEnded(x, y)  
	 end
  end
  self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self:registerScriptTouchHandler(touchHandle)
  self:setTouchEnabled(true)
  self:setSwallowsTouches(false) 

   local posy = 0 
  local function touchHandle1(eventType, x, y)
	if eventType == "began" then
		local hy = self.ui.m_pLayerSt:getContentSize()
		if   isTouchInsideVis(self.ui.m_pLayerTouch, x, y)  then --检测晕
           
			posy = y ;
			return true 
		end 
		return fasle 
	elseif eventType == "moved" then  
        
		if not self.canTouh then 
           
			return true
		end 
		local ly = self.ui.m_pLayerSt:getPositionY()
		local hy = self.ui.m_pLayerSt:getContentSize().height
		local dy = (y -  posy)/2
		local py = ly + dy 
        local dsMax  = 0
		if hy > 100 then
			dsMax = hy - 100
		end  
		if  py >= 0 and  py <= dsMax then 
			self.ui.m_pLayerSt:setPositionY(py)
		end 

		return true  

	else 
		return 
	end
 end
 self.ui.m_pLayerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
 self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle1)
 self.ui.m_pLayerTouch:setTouchEnabled(true)
 self.ui.m_pLayerTouch:setSwallowsTouches(true) 
 

end
function ThemeGuideMainIcon5:onTouchBegan( x,y )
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
 

 if   touchInside(self.ui.m_TouchEvent, x, y)  then
	 self.ui.m_TouchEvent:setTouchScaled(true)
	 self.touchPos = ccp(x,y)
	 return true
 end
 self.touchPos = ccp(x,y)
 return false

end
function ThemeGuideMainIcon5:onTouchMoved(x, y)
   
	return true
end

function ThemeGuideMainIcon5:onTouchEnded(x, y)
   
	if not ThemeGuideCtl.canTouch then 

		return 
	end 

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
  end 
 

end
function ThemeGuideMainIcon5:fogsUnlock(fogsId) 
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
		 runTimeDelayFunc(self, playEnd, 1.5)
	end 
end


function ThemeGuideMainIcon5:getParentPos()

	local posx  =  self:getParent():getPositionX()
	local posy  = self:getParent():getPositionY()
	
	return ccp(posx,posy)
end 



function ThemeGuideMainIcon5:collectCollect(config) --气泡消失

 if self.subConfig.id == config.id then
	 -- body
	 
	 self.ui.BubbleSprite:setVisible(false)

	 local backData = {}
	 backData.pos = self:getParentPos()
	 backData.guideId =  self.subConfig.start_story or "52545723"
	 gNotifierCenter:trigger("msg_resOpen_guide",backData )

 end 

end 

function ThemeGuideMainIcon5:onEnter()
 	self:refreshRedP()
end


function ThemeGuideMainIcon5:runTipAction()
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

function ThemeGuideMainIcon5:updateRed(Id)


end

function ThemeGuideMainIcon5:updateStoryEnd()
   

	self.ui.m_pNodeInfoBox:setVisible(true)
	self.ui.m_pNodeStory:setVisible(false)
	self.ui.m_pNodeInfoBox:stopAllActions()

	local x =  self.ui.m_pNodeInfoBox:getPositionX()
	local y =  self.ui.m_pNodeInfoBox:getPositionY()
    
	local posStr = self.specialConfig.infoNodeOffest or "200|0"
	local pos =  string.split(posStr,"|") 
	self.ui.m_pNodeInfoBox:setPosition(ccp(x-tonumber(pos[1]),y))
	local moveto = cc.MoveTo:create(0.5, cc.p(x, y))
	self.ui.m_pNodeInfoBox:runAction(moveto)

end

function ThemeGuideMainIcon5:viewInfoBox()
	self.ui.m_pNodeInfoBox:setVisible(true)
end 

function ThemeGuideMainIcon5:requestEvent()

	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):add(self.refreshRedP,self)
	gNotifierCenter:listen("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 
	gNotifierCenter:listen("UpdateStory", self.updateStory, self) 
	gNotifierCenter:listen("updateStoryEnd", self.updateStoryEnd, self) 
	gNotifierCenter:listen("viewInfoBox", self.viewInfoBox, self) 
end
function ThemeGuideMainIcon5:onCleanup()
 -- body
	ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):remove(self.refreshRedP,self)
	gNotifierCenter:ignore("MSG_FOGS_UNLOCK", self.fogsUnlock, self) 
	gNotifierCenter:ignore("UpdateStory", self.updateStory, self) 
	gNotifierCenter:ignore("updateStoryEnd", self.updateStoryEnd, self) 
	gNotifierCenter:ignore("viewInfoBox", self.viewInfoBox, self) 
	
	self.ui.m_pNodeInfoBox:stopAllActions()

	if self.ui.m_nodeTip then
		self.ui.m_nodeTip:stopAllActions()

	end

	self:closeSchedule()
	self:closeSchedule1()
    self:closeTimeSchedule()
	 	
	if self.v_scheduleStoryId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleStoryId)
		self.v_scheduleStoryId = nil
	end
end


function ThemeGuideMainIcon5:closeTimeSchedule()
	-- body
	if self.v_scheduleUpTimeId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleUpTimeId)
		self.v_scheduleUpTimeId = nil
		self.m_leftTime = 0 
	end
end


function ThemeGuideMainIcon5:updateTimeDown(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt

		local  stateString = (self.state == 0) and "105804" or "105805"
		self.ui.m_lbTime:setString(getLang(stateString, CC_SECTOA(self.m_leftTime)))
        
		if not self.ui.m_lbTime:isVisible() then 
			self.ui.m_lbTime:setVisible(true)
		end 
 		
	end
	if self.m_leftTime <= 0 then
			local now = getTimeStamp()
			if  now < self.endTime then -- 进行中
				self.m_leftTime = self.endTime - now
			elseif  self.endTime <= now then -- 这里要发消息
				self.ui.m_lbTime:setVisible(false)
				self:closeTimeSchedule()
                self:refreshIcon(self.subConfig)
			end
	end
end

function ThemeGuideMainIcon5:onExit()




end

return ThemeGuideMainIcon5
