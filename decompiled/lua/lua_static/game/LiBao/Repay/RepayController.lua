function RepayController.getInstance()
	return RepayController:call("getInstance")
end

function RepayController:purge()
	dump("RepayController purge data ~~~~~~~~")
end

function RepayController:getAddPointEvent()
    local addPtsEvent = self.m_addPtsEvent
    if not addPtsEvent then
        addPtsEvent = utils.getEventClass():create()
        self.m_addPtsEvent = addPtsEvent
    end
    return addPtsEvent
end

function RepayController:fireEvent(key, dict)
	dump("RepayController fireEvent key["..tostring(key).." dict is: "..tostring(dict))
	if key == "initRepayInfo" then
        local tbl = dictToLuaTable(dict)
		self:initRepayInfo(tbl)
	elseif key == "RepayViewCreate" then
        local path = "game.LiBao.Repay.RepayView"
        if CCCommonUtilsForLua:isFunOpenByKey("new_repay_view_switch") then 
		  path = "game.LiBao.Repay.RepayViewEx"
        end
		package.loaded[path] = nil
		local view = require(path):create()
		PopupViewController:addPopupView(view)
    elseif key == "addPoint" then
        local addv = dict:getValue()
        self.m_newPayPoint = tonumber(addv)
        self:getAddPointEvent():emit(self.m_newPayPoint)
	end
end
-- "initRepayInfo data is: " = {
--     "endTime"    = "1483704000000"
--     "payPoint"   = "107100"
--     "payRewards" = {
--         1 = {
--             "point"  = "500"
--             "reward" = {
				-- 1 = {
			 --         "type"  = "5"
			 --         "value" = "800"
			 --     }
			 --     2 = {
			 --         "type"  = "7"
			 --         "value" = {
			 --             "id"  = "200001"
			 --             "num" = "3"
			 --         }
			 --     }
			 --     3 = {
			 --         "type"  = "7"
			 --         "value" = {
			 --             "id"  = "200687"
			 --             "num" = "1"
			 --         }
			 --     }
			 -- }
--         }
--         2 = {
--             "point"  = "1700"
--             "reward" = *MAX NESTING*
--         }
-- 		   ...
--     }
--     "startTime"  = "1482926400000"
-- }
function RepayController:initRepayInfo(tbl)
	-- dump(tbl, "initRepayInfo data is: ", 10)

	self.m_startTime = 0
    self.m_endTime = 0
    self.repayRewards = {}
    if table_is_empty(tbl) then
    	return
    end

    self.m_startTime = tonumber(tbl.startTime) / 1000
    self.m_endTime = tonumber(tbl.endTime) / 1000
    self.m_newPayPoint = tonumber(tbl.payPoint)
    self.m_oldPayPoint = self.m_newPayPoint
    self.m_giftType = tonumber(tbl.giftType)

    for key, payRewards in pairs(tbl.payRewards) do
    	local tmp = {}
    	tmp.point = tonumber(payRewards.point)
    	tmp.rewards = {}
        tmp.important = payRewards.important --需要添加特效的行等信息
    	for _, reward in pairs(payRewards.reward) do
    		local struct1 = {}
    		local type = tonumber(reward.type)
            struct1.type = type
    		if type == RewardTypeConfig.R_EXP then
                struct1.count = tonumber(reward.value)
                struct1.itemid = reward.type
                struct1.orderid = 5
            elseif type == RewardTypeConfig.R_POWER then
                struct1.count = tonumber(reward.value)
                struct1.itemid = struct1.type
                struct1.orderid = 4
			elseif type == RewardTypeConfig.R_GOODS then
                struct1.itemid = reward.value.id
                struct1.count = tonumber(reward.value.num)
                struct1.orderid = 1
			elseif type == RewardTypeConfig.R_EQUIP then
				struct1.itemid = reward.value.id
                struct1.count = tonumber(reward.value.num)
                struct1.orderid = 2
            elseif type == RewardTypeConfig.R_DRAGON_SKILL_ID then
                struct1.itemid = reward.value.id
                struct1.count = tonumber(reward.value.num)
                struct1.orderid = 6
            elseif type == RewardTypeConfig.R_WOOD 
                or type == RewardTypeConfig.R_STONE
                or type == RewardTypeConfig.R_IRON
                or type == RewardTypeConfig.R_FOOD
                or type == RewardTypeConfig.R_SILVER
                or type == RewardTypeConfig.R_GOLD
                or type == RewardTypeConfig.R_CHIP
                or type == RewardTypeConfig.R_DIAMOND
                or type == RewardTypeConfig.R_YINBI
                or type == RewardTypeConfig.R_SANDSTONE
                or type == RewardTypeConfig.R_CARBITE
                or type == RewardTypeConfig.R_MARBLE
                or type == RewardTypeConfig.R_GRANITE
                or type == RewardTypeConfig.R_LIMESTONE
                then
                struct1.count = tonumber(reward.value)
                struct1.itemid = reward.type
                struct1.orderid = 3
            else
            	struct1 = nil
            end

            tmp.rewards[#tmp.rewards + 1] = struct1
    	end

    	self.repayRewards[#self.repayRewards + 1] = tmp
    end
    self.m_faceInfo = tbl.faceInfo

    -- dump(self.repayRewards, " self.repayRewards is: ", 10)
end

function RepayController:isBegin()
    if GlobalDataCtr.getAnalyticID() == "common" then
        return false
    end
    
    self.m_startTime = self.m_startTime or 0
    self.m_endTime = self.m_endTime or 0
    if self.m_startTime > 0 and self.m_endTime > 0 then
        local time = getWorldTime()
        local sT = GlobalDataCtr.changeTime(self.m_startTime)
        local eT = GlobalDataCtr.changeTime(self.m_endTime)
        local tmp = time - sT
        local tmp1 = eT - time
        if tmp>0 and tmp1>0 then
            return true
        end
    end
    
    return false;
end

function RepayController:isOpen()
    return self:isBegin()
end

function RepayController:getActId()
    return "57426"
end