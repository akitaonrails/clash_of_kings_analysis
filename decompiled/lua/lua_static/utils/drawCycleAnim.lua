-- @Author:fenghaibin 
-- @Date: 2020-08-18
-- @Description: 节点循环高亮播放

local drawCycleAnim = class("drawCycleAnim")

function drawCycleAnim:tryClean()
	if self.schAni then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.schAni)
		self.schAni = nil
	end
end

function drawCycleAnim:startAniOfDraw(nodes, thatHasResult, finishCB)
	local state = 0

	local interval = 0
	local frame = 0
	local order = 0

	local tick = 0.05
	local timeout = math.floor( 1 / tick )
    
    local maxWait = math.floor( 5 / tick )
    
	local intervalSpeed = 0.5
	local result = nil

	local rotating = true

	local endingWaitFor = 5
	
	local openArrayIndex = 1
	function getIndexByOrder(_order)
		local index = (_order - 1) % #(nodes) + 1
		return index
	end
	function getNodeByOrder(_order)
		local index = getIndexByOrder(_order)
		return nodes[index]
	end
	function openOne(index)
		if index < 1 then
			return 
		end
		local node = getNodeByOrder(index)
		node:doLighting(true)
	end
	function closeOne(index)
		if index < 1 then
			return 
		end
		local node = getNodeByOrder(index)
		node:doLighting(false)
	end
	function selectOne(index)
		if index < 1 then
			return 
		end
		local node = getNodeByOrder(index)
		node:doSelected(true)

		local count = node.m_count
		if not count then
			count = 1
		else
			count = count + 1
		end
		node:setCountLabel(count)
	end
	function unselectOne(index)
		if index < 1 then
			return 
		end
		local node = getNodeByOrder(index)
		node:doSelected(false)
		node:setCountLabel(0)
	end
	function changeState(_new_state)
		local oldState = stare
		state = _new_state
		if state == -1 then
			if self.schAni then
				cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.schAni)
				self.schAni = nil
			end
			closeOne(order)
			finishCB("timeout")
		elseif state == 1 then
			interval = 3
			frame = 0
			order = 0
		elseif state == 2 then
			interval = 1
		elseif state == 7 then
			interval = 2
			openArrayIndex = 1
			rotating = false
		elseif state == 10 then
			rotating = false
			interval = 1
		elseif state == 20 then
            rotating = false
            if self.schAni then
                cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.schAni)
                self.schAni = nil
            end
			finishCB()
		end
	end
	function changeNextOrder()
		if rotating then
			closeOne(order)
			order = order + 1
			openOne(order)
		end
	end

	for k = 1, #nodes do
		closeOne(k)
		unselectOne(k)
	end
	self.schAni = cc.Director:getInstance():getScheduler():scheduleScriptFunc(
		function(dt)
			if interval < 1 or frame % math.floor( interval ) == 0 then
				changeNextOrder()
				if state == 1 then
					if interval > 1 then
						interval = interval - intervalSpeed
					else
						changeState(2)
					end
				elseif state == 2 then
					maxWait = maxWait - 1
					if timeout > 0 then
						timeout = timeout - 1
					else
						result = thatHasResult()
						if result then
							if type(result) == "table" then
								if #result > 0 then
									changeState(5)
								else
									changeState(-1)
								end
							else
								changeState(-1)
							end
						elseif maxWait <= 0 then
							changeState(-1)
						end
					end
				elseif state == 5 then
					if getIndexByOrder(order + 9) == result[1] then
						changeState(6)
					end
				elseif state == 6 then
					if getIndexByOrder(order) == result[1] then
						changeState(7)
					else
						interval = interval + intervalSpeed
					end
				elseif state == 7 then
					if openArrayIndex <= #result then
						openOne(result[openArrayIndex])
						selectOne(result[openArrayIndex])
						openArrayIndex = openArrayIndex + 1
					else
						changeState(10)
					end
				elseif state == 10 then
					if endingWaitFor > 0 then
						endingWaitFor = endingWaitFor - 1
					else
						changeState(20)
					end
				end
			end
			frame = frame + 1
		end,
		tick,
		false
	)
	changeState(1)
end

return drawCycleAnim