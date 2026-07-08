NewKingdomWarController = NewKingdomWarController or {}

function NewKingdomWarController:initConfigData( dict )
	local params = dict:objectForKey("new_wonder_rule_v2")
	if params then 
		local data = dictToLuaTable(params)
		if data.k1 then 
	        self.m_timeSelectStr = tostring(data.k1)
	    end
	    self.m_pointGoal = 100
	    if data.k3 then 
	    	self.m_pointGoal = data.k3
	    	MyPrint("NewKingdomWarController:initConfigData", self.m_timeSelectStr,self.m_pointGoal)
	    end
	end
end

function NewKingdomWarController:getBattleTimeStr(index)
	local tmp = string.split(self.m_timeSelectStr, "|")
	if tmp[index+1] then 
		return tmp[index+1]
	else
		return nil
	end
end