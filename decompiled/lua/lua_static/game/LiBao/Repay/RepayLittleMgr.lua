-- @Author: tangwen
-- @Desc:   小累充&小累消管理类
-- @Note:   None

local superClass = require("game.controller.KpiActMgr")
local RepayLittleMgr = class("RepayLittleMgr",superClass)

local _instance = nil
function RepayLittleMgr.getInstance()
    if _instance == nil then
        _instance = RepayLittleMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RepayLittleMgr:ctor()
    superClass.ctor(self,"57569","new_continued_cost")
    require("game.LiBao.Repay.RepayController")
    RepayController.getInstance():getAddPointEvent():add(self.onPointAdd,self)
end

function RepayLittleMgr:onPointAdd(newPts)
    self.m_newPayPoint = newPts
end

function RepayLittleMgr:initRepayInfo(tbl)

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

function RepayLittleMgr:isBegin()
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
    
    return false
end

function RepayLittleMgr:requestInfo(  )
	utils.requestServer( 'newRepayinfo', nil, nil, function ( tbl )
		self.m_curData = tbl
        self:initRepayInfo(tbl)
        self:showMainView()
	end )
end

function RepayLittleMgr:showMainView(  )
    local path = "game.LiBao.Repay.RepayViewExLittle"
    local view = Drequire(path):create(self:getActId())
    PopupViewController:addPopupView(view)
end

function RepayLittleMgr:reset(  )
	superClass.reset(self)
    self.m_curData = nil
end

return RepayLittleMgr