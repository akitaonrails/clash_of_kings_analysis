 --基础Icon


local Utils = Drequire('game.formationTrain.utils.Utils')
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()

local  ThemeGuideBaseIcon = class("ThemeGuideBaseIcon", cc.Layer)
--ThemeGuideBaseIcon------------------------------
function  ThemeGuideBaseIcon:ctor()
end 


function ThemeGuideBaseIcon:create(subConfig,pNode)
	-- local view = ThemeGuideBaseIcon.new()
	-- local ccbiName = "ThemeGuideMainIcon"..subConfig.type
	-- utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{})
	-- if view:initNode(subConfig,pNode) then return view end
end

function ThemeGuideBaseIcon:initNode(subConfig,pNode)
	
	return true
end

function ThemeGuideBaseIcon:updateResSprite(pngName)
 -- body
 self.ui.m_pNodeResIcon:removeAllChildren()
 local sprite = ThemeGuideResController:getResSprite(pngName)
 if sprite then
	 -- body
	 sprite:setScale(0.5)
	 self.ui.m_pNodeResIcon:addChild(sprite)
 end

end





function ThemeGuideBaseIcon:refreshRedP()

 
end

function ThemeGuideBaseIcon:nodeFadeOut()
	-- body
	
end
function ThemeGuideBaseIcon:initFogsSpine()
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
	self.ui.m_TouchNode:setContentSize(cc.size(touchSize[1],touchSize[2]))
	self.ui.m_TouchNode:setPosition(ccp(-touchSize[1]/2,-touchSize[2]/2))
	self.ui.m_TouchNode:setOpacity(0)
	self.fogsSpineState = 2 -- 未解锁 
	self.ui.spineFogs:setVisible(false)

end

function ThemeGuideBaseIcon:updateFogsSpine(state)
 -- body

 
end

function ThemeGuideBaseIcon:UpdateZOrder()
  
	 if self.pNode then
		-- body
		self.pNode:setZOrder(99)
	 end
end

function ThemeGuideBaseIcon:touchIcon()
    Dprint("ThemeGuideBaseIcon touchIcon")
end


function ThemeGuideBaseIcon:registerTouch(  )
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
end
function ThemeGuideBaseIcon:onTouchBegan( x,y )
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

 if  self:isVisible(true) and touchInside(self.ui.m_sprIcon, x, y) then
	 self.ui.m_sprIcon:setTouchScaled(true)
	 self.touchPos = ccp(x,y)
	 return true
 end
 self.touchPos = ccp(x,y)
 return false

end
function ThemeGuideBaseIcon:onTouchMoved(x, y)
 
end

function ThemeGuideBaseIcon:onTouchEnded(x, y)
   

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
function ThemeGuideBaseIcon:fogsUnlock(fogsId) 
 -- body
	 
	
end




function ThemeGuideBaseIcon:getParentPos()

	local posx  =  self:getParent():getPositionX()
	local posy  = self:getParent():getPositionY()
	
	return ccp(posx,posy)
end 



function ThemeGuideBaseIcon:onEnter()
 	self:refreshRedP()
end


function ThemeGuideBaseIcon:runTipAction()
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

function ThemeGuideBaseIcon:updateRed(Id)

end


--更新矿函数
function ThemeGuideBaseIcon:updateResState()
		
end


function ThemeGuideBaseIcon:closeSchedule1()
	-- bod

	if self.v_scheduleId1 then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId1)
		self.v_scheduleId1 = nil
	end
end

function ThemeGuideBaseIcon:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end

end

function ThemeGuideBaseIcon:requestEvent()

	

end
function ThemeGuideBaseIcon:onCleanup()
 -- body
	
end
function ThemeGuideBaseIcon:onExit()


 	

end

return ThemeGuideBaseIcon
