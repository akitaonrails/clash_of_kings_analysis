--新服金币转盘,转盘index 从1开始

local NewServerSpinRoulette = class("NewServerSpinRoulette",function()
    return cc.Layer:create()
end)

local oneCircleDegree = 360
local PLATE_TURN_STEP_0 = 0
local PLATE_TURN_STEP_1 = 1
local PLATE_TURN_STEP_2 = 2
local PLATE_TURN_STEP_3 = 3
local PLATE_TURN_STEP_4 = 4
local PLATE_TURN_STEP_END = 5
local PLATE_TURN_STEP_MOVING = 6
local moveLimitSpeed = 100
function NewServerSpinRoulette:create(param)
	local view = NewServerSpinRoulette.new(param)
	return view
end
function NewServerSpinRoulette:ctor( param )
	self.m_rouletteCenter = param.rouletteCenter
	self.m_touchNode = param.touchNode
	self.m_cellArr = param.cellArr
	self.oneCircleRadius = param.oneCircleRadius or 260
   
	self.maxPlateNum = #self.m_cellArr
	self.plateState = PLATE_TURN_STEP_0
	self.curRotation = 0
    
    self.spinDirection= param.spinDirection or 1
	self.spinType = param.spinType or 1
	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	local touchLayer = cc.Layer:create()
    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer
    -- self.m_updateEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( handler(self,self.updateRoll),0,false )
end

function NewServerSpinRoulette:onEnter()
	self.m_updateEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( handler(self,self.updateRoll),0,false )
end

function NewServerSpinRoulette:onExit()
	self:tryCleanUpdateEntry()
end

function NewServerSpinRoulette:tryCleanUpdateEntry()
	if self.m_updateEntry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_updateEntry)
		self.m_updateEntry = nil
	end
end

function NewServerSpinRoulette:startSpin( )
	self.plateState = PLATE_TURN_STEP_1
	self.m_speed = 0
end

function NewServerSpinRoulette:stopSpinWithRwdIndex( s_id, callback, isQuickly )
	if s_id then
		
		self.selectPlateAngle = oneCircleDegree - oneCircleDegree/self.maxPlateNum * ( s_id - 1 ) 
		
		self.getResult = true
		self.m_callback = callback
		if isQuickly then
			self:showPlateResult()
		end
	end
end

function NewServerSpinRoulette:setPlateRotation(rotation)
	if rotation > oneCircleDegree then
		rotation = math.mod(rotation, oneCircleDegree)
	elseif rotation < oneCircleDegree then
		while (rotation < 0) do
			rotation = rotation + oneCircleDegree
		end
	end

	self.m_rouletteCenter:setRotation(rotation)
	
		for i = 1, self.maxPlateNum do
			local leaf = self.m_cellArr[i] 
			if leaf then
				if self.spinType == 1 then
				   leaf:setRotation(-rotation)
				elseif self.spinType == 2 then

					local angle = rotation + (i-1)*(oneCircleDegree/self.maxPlateNum) 
                    leaf:setRotationFunc(angle)
				end
			end
			
			
		end
	

	self.curRotation = rotation
end

function NewServerSpinRoulette:updatePlateTurn(dt)
	self:setPlateRotation(self.m_rouletteCenter:getRotation())
	local maxSpeed = 260 * 2
	local maxSpeed =180
	if self.plateState == PLATE_TURN_STEP_1 then
		if self.m_speed < maxSpeed then
			self.m_speed = self.m_speed + 10 * dt * maxSpeed
		else
			self.m_speed = maxSpeed
			self.plateState = PLATE_TURN_STEP_2
			self.turnDelayTime = 0
		end
	elseif self.plateState == PLATE_TURN_STEP_2 then
		if self.turnDelayTime > 0.1 then
			if self.getResult == true then
				self.plateState = PLATE_TURN_STEP_3
			elseif self.turnDelayTime > 10 then
				-- 超时处理
				self:turnEnded()
				LuaController:flyHint("", "", getLang("E100168"))
			end
		end
		self.turnDelayTime = self.turnDelayTime + dt
	elseif self.plateState == PLATE_TURN_STEP_3 then
		-- 自己计算速度
		-- local curRotation = self.m_rouletteCenter:getRotation()
		local deltaMove = (self.selectPlateAngle - self.m_rouletteCenter:getRotation())*self.spinDirection
		if deltaMove < 0 then
			deltaMove = deltaMove + 360
		end
		local distance = oneCircleDegree*2 + deltaMove
		self.speed_offset = distance/2
		self.m_speed = distance
		self.plateState = PLATE_TURN_STEP_4
	elseif self.plateState == PLATE_TURN_STEP_4 then
		if self.m_speed > moveLimitSpeed then
			self.m_speed = self.m_speed - self.speed_offset * dt
		elseif self.m_speed > 0 then--action
			self.plateState = PLATE_TURN_STEP_END
		end
	elseif self.plateState == PLATE_TURN_STEP_END then--move func
		local rotation = self.m_rouletteCenter:getRotation()
		rotation = rotation + self.m_speed * 3 * dt 
		
		self:setPlateRotation(rotation)
	    local deltaMove = (self.selectPlateAngle - self.m_rouletteCenter:getRotation())*self.spinDirection
		if deltaMove < 0 then
			deltaMove = deltaMove + 360
		end
	
	  
        local time = math.abs(deltaMove)/moveLimitSpeed
		local rotate = cc.RotateBy:create( 1, deltaMove*self.spinDirection)
		local function turnEnded1()
			self:showPlateResult()
		end
		local fun2 = cc.CallFunc:create(turnEnded1)
		local action = cc.Sequence:create(rotate, fun2)
	    self.m_rouletteCenter:runAction(action)
	    self.plateState = PLATE_TURN_STEP_MOVING
	else
		return
	end
	local rotation = self.m_rouletteCenter:getRotation()
    rotation = rotation + self.m_speed * dt * self.spinDirection
	
	
	
	self:setPlateRotation(rotation)
end

function NewServerSpinRoulette:updateRoll( dt )
	-- 0停止状态，1提速状态，2等待消息状态，3收尾状态
	if self.plateState and self.plateState > PLATE_TURN_STEP_0 then
		self:updatePlateTurn(dt)
	end
end

function NewServerSpinRoulette:turnEnded( )
	self:setPlateRotation(0)
	self.plateState = PLATE_TURN_STEP_0
end

function NewServerSpinRoulette:showPlateResult()
	if self.selectPlateAngle then 
		self:setPlateRotation(self.selectPlateAngle)
		self.selectPlateAngle = nil
	end
    self.plateState = PLATE_TURN_STEP_0
    self.getResult = false
	if self.m_callback then
		self.m_callback()
	end
end

function NewServerSpinRoulette:onTouchBegan(x, y)
	self.touchType = 0
	self.touch_x = x
	self.touch_y = y
	self.touchDirection = -1  	-- 拖动方向值， 1横向， 2纵向
	if touchInside(self.m_touchNode, x, y) then
		if self.plateState > 0 then
			return false
		end
		self.touchSpinDirection = 1   -- 转动方向
		self.touchType = 1
	end
	return true
end

function NewServerSpinRoulette:onTouchMoved(x, y)
	if self.touchType == 1 then
		self:onCheckTouchAngle(x, y)
	end
end

function NewServerSpinRoulette:onTouchEnded(x, y)
	if self.touchType == 1 then
		self.touch_x = nil
		self.touch_Y = nil
		self.touchSpinDirection = 1
	end
end

function NewServerSpinRoulette:onCheckTouchAngle(x, y)
	self.touch_x = self.touch_x or x
	self.touch_y = self.touch_y or y

	local beganPos = self.m_touchNode:convertToNodeSpace(cc.p(self.touch_x, self.touch_y))
	local pos = self.m_touchNode:convertToNodeSpace(cc.p(x,y))
	local contentSize = self.m_touchNode:getContentSize()
	local halfWidth = contentSize.width / 2
	local halfHeight = contentSize.height / 2
	local offsetX = pos.x - beganPos.x 
	local offsetY = pos.y - beganPos.y
	if math.abs(offsetX) > math.abs(offsetY) then
		self.touchDirection = 1
		-- 横向移动, 根据y值判断方向
		if beganPos.y > halfHeight then
			self.touchSpinDirection = 1
		else
			self.touchSpinDirection = -1
		end

	else
		-- 纵向移动, 根据x值判断方向
		self.touchDirection = 2
		if beganPos.x < halfWidth then
			self.touchSpinDirection = 1
		else
			self.touchSpinDirection = -1
		end
	end
	
	self.touchSpinDirection = self.touchSpinDirection *  self.spinDirection
	local offset
	if self.touchDirection == 1 then
		offset = x - self.touch_x
	else
		offset = y - self.touch_y
	end
	-- cclog("%s %s %s %s %s",beganPos.x,beganPos.y,halfHeight,halfWidth,offset)
	local new_angle = (offset * 270 / 640) * self.touchSpinDirection
	local angle = self.curRotation + new_angle

	self:setPlateRotation(angle)
	self.touch_x = x
	self.touch_y = y
end

function NewServerSpinRoulette:setRouletteTouchEnabled(beEnabled)
    self._touchLayer:setTouchEnabled(beEnabled)
end

function NewServerSpinRoulette:isStop()
	return self.plateState == PLATE_TURN_STEP_0 and true or false
end

return NewServerSpinRoulette