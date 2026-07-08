-- @Author: tangwen
-- @Desc:   使某个结点成为一个可转动组件
-- @Note:   分隔的扇形从0开始,逆时针排列
local spinWheel = class('spinWheel')
utils.spinWheel = spinWheel

-- direction: -1 顺时针 1逆时针
function spinWheel:ctor( node,wheelSlices,direction )
	self.m_owner = node

	self.m_wheelSlices = wheelSlices or 1
	self.m_resHead = resHead
	self.m_direction = direction or -1
	self.m_startBetweenSlices = false

	self.m_isSpinning = false
	self.m_elapsedTime = 0
	self.m_speed = 0
	self.m_rotationInRadians = 0

	self.m_wheelSliceRads = math.pim2 / self.m_wheelSlices
end

function spinWheel:getOwner(  )
	return self.m_owner
end

function spinWheel:spinWheel( stopIndex,cb )
	self.m_elapsedTime = 0
	self.m_speed = 0

	self.m_prevStopIndex = self.m_stopIndex or 0

	self.m_stopIndex = stopIndex
	local adj_index = (self.m_prevStopIndex == 0 and 0 or self.m_wheelSlices - self.m_prevStopIndex)
	self.m_whenToStop = self:caculateWhenToStop(self.m_rotationInRadians,stopIndex + adj_index,self.m_direction)
	self.m_isSpinning = true
	self.m_callback = cb

	self:tryCleanUpdateEntry()
	self.m_updateEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( handler(self,self.updateRoll),0,false )
end

function spinWheel:tryCleanUpdateEntry(  )
	if self.m_updateEntry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_updateEntry)
		self.m_updateEntry = nil
	end
end

function spinWheel:updateRoll( dt )
	dt = dt * 2
	local exdt,pres = dt,0
	self.m_elapsedTime = self.m_elapsedTime + dt
	self.m_speed,exdt,pres = self:calculateRotationOffset(self.m_whenToStop,self.m_speed,dt)
	self.m_rotationInRadians = self:normalizeRadians(self.m_rotationInRadians - self.m_speed * self.m_direction * exdt - self.m_direction*pres )
	
	self:getOwner():setRotation(self.m_rotationInRadians * 57.29578)
	if self.m_speed == 0 then
		self.m_rotationInRadians = self.m_wheelSliceRads * (self.m_stopIndex == 0 and 0 or self.m_wheelSlices - self.m_stopIndex)
		self:getOwner():setRotation(self.m_rotationInRadians * 57.29578)
		self.m_isSpinning = false
		self:tryCleanUpdateEntry()
		if self.m_callback then
			self.m_callback()
		end
	end
end

function spinWheel:calculateRotationOffset( whenToStop,speed,dt )
	local flag = (whenToStop - self.m_elapsedTime) <= 0
	local preSpeed = speed
	local exdt1 = dt
	local pres = 0

	if flag then
		local lastElapsedTime = self.m_elapsedTime - dt
		if (whenToStop - lastElapsedTime )*(whenToStop - self.m_elapsedTime) < 0 then
			exdt1 = self.m_elapsedTime - whenToStop
			local pret = dt - exdt1
			pres = preSpeed * pret
		end
		speed = speed - 0.64 * exdt1
	else
		speed = speed + 2.4 * dt
	end

	
	if speed < 0 then
		speed = 0
	elseif speed > 4 then
		if (preSpeed-4)*(speed-4) < 0 then
			exdt1 = (speed - 4)/2.4
			local pret = dt - exdt1
			pres = (preSpeed + 4)*pret/2
			
		end
		speed = 4
	end

	return speed,exdt1,pres
end

function spinWheel:caculateWhenToStop( currentRotation,endIndex,direction )
	direction = direction or 1

	local num = -1
	for i = 0 ,endIndex do
		num = num + 1
	end

	local num2 = 1
	local num3 = (num + num2/2) * self.m_wheelSliceRads
	local num4 = self:normalizeRadians( 6.28318548 - num3 )

	if not self.m_startBetweenSlices then
		num4 = num4 + self.m_wheelSliceRads /2
	end
	
	local num5 = math.abs(num4)
	if direction == 1 then
		num3 = (num + (-1*direction) + num2/2)*self.m_wheelSliceRads
		num4 = num3
		if not self.m_startBetweenSlices then
			num4 = num4 + self.m_wheelSliceRads/2
		end

		num5 = self:normalizeRadians(num4 + 6.28318548 )
	end
	

	while num5 - 3.33333325 - 12.5 <=0 do
		num5 = num5 + 6.28318548
	end

	local num6 = num5 - 3.33333325 - 12.5
	local num7 = num6 / 4
	
	return num7 + 1.66666663
end

function spinWheel:normalizeRadians( rads )
	if rads < 0 then
		while rads < 0 do
			rads = rads + 6.28318548
		end
	elseif rads > 0 then
		while rads >= 6.28318548 do
			rads = rads - 6.28318548
		end
	end
	return rads
end

function spinWheel:resetWheel(  )
	self.m_isSpinning = false
	self.m_elapsedTime = 0
	self.m_speed = 0
	self.m_rotationInRadians = 0
	self:getOwner():setRotation(self.m_rotationInRadians * 57.29578)
end

return spinWheel