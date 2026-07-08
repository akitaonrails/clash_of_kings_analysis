---任务面板
local KnightTaskLayer = class("KnightTaskLayer", cc.Layer)


--data.task = {id = tostring(i),rewardId = "255430",task_go = "11",task_go_type = "7",state = "0",dialog = "681712",dialogParam = {1},progress = "1",target = "2"}
---data.msg = ""
function KnightTaskLayer:ctor(viewSize,data) 
	Drequire("game.knightActivity.task.KnightTaskLayer_ui"):create(self, 0,viewSize)
    self.data = data
end

function KnightTaskLayer:create(viewSize,data)
	local node = KnightTaskLayer.new(viewSize,data)
	if node:initNode() then return node end
end

function KnightTaskLayer:initNode( )
	if not self.data then
		return false
	end
	self:getRewardDataBack()
	return true
end

function KnightTaskLayer:sortTask(taskTbl)
	-- body
   local function getState( item )
  	-- body
	  	---state 0 可领奖  1 不能领奖  2 已领奖
	  	local state = 0
	  	if item.progress and item.target and item.state then
	  		if item.state == "1" then
	  			state = 2
	  		elseif item.state == "0" and tonumber(item.progress) < tonumber(item.target ) then
	             state = 1
	  		end
	  		
	  	end
	  	return state
	end
	table.sort(taskTbl,function (a,b)
		local stateA = getState(a)
		local stateB = getState(b)
		if stateA ==  stateB then
			return tonumber(a.id) < tonumber(b.id)
		else
			return stateA < stateB
		end
	end)
end

function KnightTaskLayer:getRewardDataBack( )
--- 背景图
	if not self.data then return end
	local list = {}
  
    for k,v in pairs(self.data.task) do
		local rwdData = GlobalData:call("getCachedRewardData",v.rewardId)
		rwdData = arrayToLuaTable(rwdData)  
        
        if next(rwdData) == nil then
            table.insert(list,v.rewardId)
        else
        	v.items = rwdData
        end
	end
  
	if next(list) ~= nil then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
	end
	self:sortTask(self.data.task)
	self.ui:setTableViewDataSource("m_tbTask", self.data.task)

end


function KnightTaskLayer:refreshUI( data)
   if data then
		self.data = data
        self:getRewardDataBack()
    end
end

function KnightTaskLayer:onEnter( )	
    if self.data.msg then
        registerScriptObserver(self, self.refreshUI, self.data.msg)
    end
    registerScriptObserver(self,self.getRewardDataBack,"MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function KnightTaskLayer:onExit( )
  	if self.data.msg then
		unregisterScriptObserver(self, self.data.msg)
	end
	unregisterScriptObserver(self,"MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

return KnightTaskLayer