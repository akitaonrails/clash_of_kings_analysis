-- @Author:fenghaibin 
-- @Date: 2021-06-11
-- @Description: 新服累充英雄向 管理类

local superClass = require("game.controller.KpiActMgr")
local RepayNSHeroMgr = class("RepayNSHeroMgr",superClass)

local _instance = nil
function RepayNSHeroMgr.getInstance()
    if _instance == nil then
        _instance = RepayNSHeroMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RepayNSHeroMgr:ctor()
    superClass.ctor(self,"57625","RepayNSHero_face","total_hero_recharge")
    require("game.LiBao.Repay.RepayController")
    RepayController.getInstance():getAddPointEvent():add(self.onPointAdd,self)
end

function RepayNSHeroMgr:onPointAdd(newPts)
    self.m_newPayPoint = newPts
end

function RepayNSHeroMgr:initRepayInfo(tbl)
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
end

function RepayNSHeroMgr:isBegin()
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

function RepayNSHeroMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function RepayNSHeroMgr:requestInfo(  )
	utils.requestServer( 'newRepayinfo', 
    {{"activityId",CCString:create(self:getActId())}}, nil, function ( tbl )
		self.m_curData = tbl
        self:initRepayInfo(tbl)
        self:getEvent('refreshView'):emit(self.m_curData)
	end )
end

function RepayNSHeroMgr:showMainView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local path = "game.LiBao.Repay.RepayNSHero.RepayNSHeroView"
        local view = Drequire(path):create(self:getActId())
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function RepayNSHeroMgr:getCurLibaoData(  )
    if table.isNilOrEmpty(self.m_curData) or string.isNilOrEmpty(self.m_curData.exchangeList) then
        return
    end
    local libaoIdTbl = string.split(self.m_curData.exchangeList,';')
    for _,v in ipairs(libaoIdTbl) do
        local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(v)
        if not table.isNilOrEmpty(exchangeData) then
            return exchangeData
        end
    end
end

return RepayNSHeroMgr