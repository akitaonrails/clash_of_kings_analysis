-- @Author:fenghaibin 
-- @Date: 2021-09-29
-- @Description: 山姆会员活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local SamMemberMgr = class("SamMemberMgr",superClass)

local _instance = nil
function SamMemberMgr.getInstance()
    if _instance == nil then
        _instance = SamMemberMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SamMemberMgr:ctor()
    superClass.ctor(self,"57642","SamMember_face","sam_shop")
end

function SamMemberMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function SamMemberMgr:reqData( )
    utils.requestServer("sam_shop.ui",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if self.rewardList then
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        else
            self:reqRewards()
        end
    end)
end

function SamMemberMgr:reqBuyVip( shopId )
    utils.requestServer("sam_shop.buy_vip",
    {{"shopId", CCString:create(shopId)}},nil,function ( tbl )
        local shopData = self:getShopDataById(shopId)
        shopData.hasBuy = '1'
        shopData.nextSignTime = tbl.nextSignTime
        shopData.shopEndTime = tbl.shopEndTime
        createTableFlyReward(tbl.rewardArr)
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SamMemberMgr:reqRwdData( shopId )
    utils.requestServer("sam_shop.sign_vip",
    {{"shopId", CCString:create(shopId)}},nil,function ( tbl )
        local shopData = self:getShopDataById(shopId)
        shopData.nextSignTime = tbl.nextSignTime
        createTableFlyReward(tbl.rewardArr)
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SamMemberMgr:reqBuyItem( shopId, id )
    utils.requestServer("sam_shop.buy_item",
    {{"shopId", CCString:create(shopId)},{"id", CCString:create(id)}},nil,function ( tbl )
        local shopData = self:getShopDataById(shopId)
        local info = table.find(shopData.shopItemList, function(cur)
            return cur.id == id
        end)
        if not table.isNilOrEmpty(info) then
            info.remainNum = tostring(atoi(info.remainNum) - 1)
        end
        createTableFlyReward(tbl.rewardArr)
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SamMemberMgr:reqQuickBuy( shopId )
    utils.requestServer("sam_shop.quick_buy_item",
    {{"shopId", CCString:create(shopId)}},nil,function ( tbl )
        local shopData = self:getShopDataById(shopId)
        for k,v in ipairs(shopData.shopItemList) do
            v.remainNum = tostring(atoi(v.remainNum) - 1)
        end
        createTableFlyReward(tbl.rewardArr)
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SamMemberMgr:reqRefreshShop( shopId )
    utils.requestServer("sam_shop.refresh_shop",
    {{"shopId", CCString:create(shopId)}},nil,function ( tbl )
        local shopData = self:getShopDataById(shopId)
        shopData.shopItemList = tbl.shopItemList
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SamMemberMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local userShopDataList = self.m_curData.userShopDataList
    if table.isNilOrEmpty(userShopDataList) then
        return
    end
    table.sort(userShopDataList, function(a,b)
        return atoi(a.shopId) < atoi(b.shopId)
    end)
    local allRewardList = self.m_allRewardList or {}
    if table.isNilOrEmpty(allRewardList) then
        for _,shopData in ipairs(userShopDataList) do
            if shopData.signReward ~= '-1' and not table.findVar(allRewardList, shopData.signReward) then
                table.insert(allRewardList, shopData.signReward)
            end
            local shopItemList = shopData.shopItemList
            if not table.isNilOrEmpty(shopItemList) then
                for k,v in ipairs(shopItemList) do
                    if not table.findVar(allRewardList, v.rewardId) then
                        table.insert(allRewardList, v.rewardId)
                    end
                end
            end
        end
    end
    self.m_allRewardList = allRewardList
end

function SamMemberMgr:getLocalShopData()
    local groupData = self.m_allLocalShopData
    if not groupData then
        local tmpData = luaXmlController:getGroupByKey("sam_shop_item")
        groupData = {}
        for k,v in pairs(tmpData) do
            table.insert(groupData, v)
        end
        table.sort(groupData, function(a, b)
            if a.shop_id ~= b.shop_id then
                return atoi(a.shop_id) < atoi(b.shop_id)
            else
                return atoi(a.power) < atoi(b.power)
            end
        end)
        self.m_allLocalShopData = groupData
    end
    return groupData
end

function SamMemberMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
        if not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function SamMemberMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function SamMemberMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshViewEvent'):emit(self.m_curData)
end

function SamMemberMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function SamMemberMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function SamMemberMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.SamMember.SamMemberView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function SamMemberMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function SamMemberMgr:getShopDataByIndex(idx)
    local userShopDataList = self:getCurDataMem('userShopDataList')
    return userShopDataList and userShopDataList[idx] or {}
end

function SamMemberMgr:getShopDataById( shop_id )
    local userShopDataList = self:getCurDataMem('userShopDataList')
    local shopData = table.find(userShopDataList, function(cur)
        return cur.shopId == shop_id
    end)
    return shopData or {}
end

return SamMemberMgr
