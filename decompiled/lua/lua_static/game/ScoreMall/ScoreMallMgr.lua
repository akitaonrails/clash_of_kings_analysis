-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分商城 管理类
local ScoreMallMgr = class("ScoreMallMgr")
local _ScoreMallMgr = _ScoreMallMgr or nil

local shopType = 125
function ScoreMallMgr.getInstance()
    if not _ScoreMallMgr then 
        _ScoreMallMgr = ScoreMallMgr.new() 
    end
    return _ScoreMallMgr
end

function ScoreMallMgr:isOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("reward_point_mall")
end

function ScoreMallMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function ScoreMallMgr:getShopCtl()
    local shopCtl = self.shopCtl
    if not shopCtl then
        shopCtl = Drequire("game.shop.ShopMallController").new(shopType)
        self.shopCtl = shopCtl
    end
    return shopCtl
end

function ScoreMallMgr:reqDetailData( )
    utils.requestServer("mall.data2",
    {{"mallId", CCString:create(shopType)}, },nil,function ( tbl )
        self:getEvent('refreshDetailView'):emit(tbl)
    end)
end

function ScoreMallMgr:reqRwdData( taskId )
    utils.requestServer("mall.reward",{{"mallId", CCString:create(shopType)}, 
    {"taskId", CCString:create(taskId)}},nil,function ( tbl )
        self:sortTaskData(tbl.taskArr)
        self.m_curData.taskArr = tbl.taskArr
        self.m_curData.monthIntegral = tbl.monthIntegral
        createTableFlyReward(tbl.rewardInfo)
        self:getEvent('refreshSignInView'):emit(self.m_curData)
        self:getEvent('refreshShopView'):emit(self.m_curData)
    end)
end

function ScoreMallMgr:parseData(data)
    if table.isNilOrEmpty(data) then
        return 
    end
    self.m_curData = data
    self.m_allRewardList = self.m_allRewardList or {}
    if not table.isNilOrEmpty(data.taskArr) then
        self:sortTaskData(data.taskArr)
        for _,v in ipairs(data.taskArr) do
            table.insert(self.m_allRewardList, v.rewardId)
        end
    end
    self:reqRewards()
end

function ScoreMallMgr:sortTaskData(taskArr)
    if not table.isNilOrEmpty(taskArr) then
        table.sort(taskArr, function(a, b)
            if atoi(a.status) < atoi(b.status) then
                return true
            else
                return atoi(a.taskId) < atoi(b.taskId)
            end
        end)
    end
end

function ScoreMallMgr:getTaskNameById(task_id)
    -- integral_mall_task
    local taskTextStr = luaXmlController:getPropByIdGroup("integral_mall_task", task_id, "task_dialog")
    return taskTextStr
end

function ScoreMallMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
        if not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    else
        self:getEvent('refreshView'):emit(self.m_curData)
    end
end

function ScoreMallMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function ScoreMallMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshView'):emit(self.m_curData)
end

function ScoreMallMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function ScoreMallMgr:OpenView()
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
	if not self:isOpen() then
		return
	end
	if CCCommonUtilsForLua:isFunOpenByKey("integral_mall") then
		if not self:isResReady() then
			self:getResNoticer():showNotice()
			return
		end
        local view = Drequire("game.ScoreMall.ScoreMallView"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.activity.web.WebActivityView"):create(nil, "ScoreMall")
        PopupViewController:addPopupInView(view)
	end
end

function ScoreMallMgr:getCurStar()
    return atoi(self.m_curData.curStar) + 1
end

function ScoreMallMgr:isResReady()
    CCLoadSprite:call("loadDynamicResourceByName", "commercial_face")
    return CCLoadSprite:call("loadDynamicResourceByName", "ScoreMall_face")
end

function ScoreMallMgr:getResNoticer(  )
    local noticer = self.m_noticer
    if not noticer then
        noticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_noticer = noticer
    end
    return noticer
end

return ScoreMallMgr