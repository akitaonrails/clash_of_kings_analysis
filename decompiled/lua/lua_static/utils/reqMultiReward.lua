-- @Author: tangwen
-- @Date:   2019-06-10 15:49:21
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 17:19:57


local utils = utils

local reqMultiRewardImpl = class("utils.reqMultiRewardImpl",cc.Node)

utils.reqMultiRewardImpl = reqMultiRewardImpl
utils.reqMultiReward = class("utils.reqMultiRewardImpl",PopupBaseView,reqMultiRewardImpl)


function reqMultiRewardImpl:ctor(  )
	self.m_retainCount = 1
	self:retain()
end

function reqMultiRewardImpl:create( ids )
	-- dump(ids,"reqMultiRewardImpl:create")
	self.m_initIds = ids
end

function reqMultiRewardImpl:startReqIds( ids )
	if not ids then
		return
	end
	if type(ids) == "string" then
		ids = {ids}
	end

	local ids_ = {}
	for _,v in ipairs(ids) do
		if v ~= "" then
			table.insertUnique(ids_,v)
		end
	end

	ids = ids_

	-- dump(ids,"reqMultiRewardImpl:startReqIds")

	self.m_onRespDataEvent = utils.getEventClass():new()

	local rewardIdList = {}
	self.m_rewardIdList = rewardIdList

	local prev_data = {}
	self.m_nowHave = prev_data

	for _,id in ipairs(ids) do
		local rwd = GlobalData:call("getCachedRewardData", id)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then 
            table.insert(rewardIdList, id)
        else
        	table.insertWithSort(prev_data,{id=id,data=rwdData},function ( f,s )
        		return tonumber(f.id) < tonumber(s.id)
        	end)
        end
	end

	
	self:attachListen()

	if #rewardIdList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
    end

    -- dump(rewardIdList,"need reqMultiRewardImpl:startReqIds")
    -- dump(prev_data,"need prev_data")
end

function reqMultiRewardImpl:getRespDataEvent(  )
	return self.m_onRespDataEvent
end

function reqMultiRewardImpl:onEnter(  )
	if self.m_initIds then
		local ids = self.m_initIds
		self.m_initIds = nil
		self:startReqIds(ids)
	else
		self:attachListen()
	end
end

function reqMultiRewardImpl:__onGetRewardDetailBack( ref )
    local rewardId = ""
    if ref then rewardId = tostring(ref:getCString()) end

    if table.contains(self.m_rewardIdList,rewardId) then
    	local reward = GlobalData:call("getCachedRewardData", rewardId)
    	local rewardData = arrayToLuaTable(reward)
		table.removebyvalue(self.m_rewardIdList,rewardId)
		-- cclog("onEmit herer %s",rewardId)
		-- dump(self.m_rewardIdList,"onEmit herer")
		table.insertWithSort(self.m_nowHave,{id=rewardId,data=rewardData},function ( f,s )
    		return tonumber(f.id) < tonumber(s.id)
    	end)
    	if table.isNilOrEmpty(self.m_rewardIdList) then
    		if self.onGetRewardDetailBack then
				self:onGetRewardDetailBack(self.m_nowHave,1)
			end
			self.m_onRespDataEvent:emit(self.m_nowHave,2)
			self:removeListen()
		end
    end
end

function reqMultiRewardImpl:attachListen(  )
	-- cclog("reqMultiRewardImpl:attachListen(  )")
	-- local function onGetRewardDetailBack(ref)
 --        local rewardId = ""
 --        if ref then rewardId = tostring(ref:getCString()) end

 --        if table.contains(self.m_rewardIdList,rewardId) then
 --        	local reward = GlobalData:call("getCachedRewardData", rewardId)
 --        	local rewardData = arrayToLuaTable(reward)
 --    		table.removebyvalue(self.m_rewardIdList,rewardId)
 --    		-- cclog("onEmit herer %s",rewardId)
 --    		-- dump(self.m_rewardIdList,"onEmit herer")
 --    		table.insertWithSort(self.m_nowHave,{id=rewardId,data=rewardData},function ( f,s )
 --        		return tonumber(f.id) < tonumber(s.id)
 --        	end)
 --        	if table.isNilOrEmpty(self.m_rewardIdList) then
 --        		if self.onGetRewardDetailBack then
	-- 				self:onGetRewardDetailBack(self.m_nowHave,1)
	-- 			end
 --    			self.m_onRespDataEvent:emit(self.m_nowHave,2)
 --    			self:removeListen()
 --    		end
 --        end
 --    end
 	
 	if not table.isNilOrEmpty(self.m_rewardIdList) then
	    registerScriptObserver(self, self.__onGetRewardDetailBack, "MSG_GET_REWARD_DETAIL_BACK")
    end
	
	
	if (not table.isNilOrEmpty(self.m_nowHave)) then
		-- self.onGetRewardDetailBack(self.m_nowHave,1)
		-- dump(self.m_nowHave,"m_nowHave 1")
		if self.onGetRewardDetailBack then
			self:onGetRewardDetailBack(self.m_nowHave,1)
		end
		self.m_onRespDataEvent:emit(self.m_nowHave,1)
	end

	-- cclog("reqMultiRewardImpl:attachListen")
end

function reqMultiRewardImpl:onExit(  )
	self:removeListen()
end

function reqMultiRewardImpl:removeListen(  )
	unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	if self.m_retainCount == 1 then
		self.m_retainCount = 0
		self:release()
	end
end