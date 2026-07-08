-- @Author: tangwen
-- @Date:   2019-07-03 17:08:03
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-07-04 15:48:53
local superClass = require("game.controller.KpiActMgr")
local ConvertHappyFestivalContrller = class("ConvertHappyFestivalContrller", superClass)

local _instance = nil
function ConvertHappyFestivalContrller.getInstance()
    if _instance == nil then
        _instance = ConvertHappyFestivalContrller.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ConvertHappyFestivalContrller:ctor()
    superClass.ctor(self,"57189",nil,nil)
    self.m_redDotCount = 0
    self.m_boxIdDesc = {"freeItemId","payItemId"}
    self.m_lastCountTbl = {}
    self.m_curCountTbl = {}
    self.m_shopMallController = Drequire("game.shop.ShopMallController").new(22)
end

function ConvertHappyFestivalContrller:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("happy_mall")
    -- CCCommonUtilsForLua:isFunOpenByKey(StringTbl.FunOpen)
    return self.m_openFlag
end

function ConvertHappyFestivalContrller:isOpenMultipleColumns()
    return CCCommonUtilsForLua:isFunOpenByKey("happy_mall_new")
    -- return true
end

function ConvertHappyFestivalContrller:isRankOpen(  )
    if self.m_rankOpenFlag then
        return self.m_rankOpenFlag
    end

    self.m_rankOpenFlag = CCCommonUtilsForLua:isFunOpenByKey("happy_mall_local_rank") or CCCommonUtilsForLua:isFunOpenByKey("happy_mall_global_rank")
    -- CCCommonUtilsForLua:isFunOpenByKey("happy_mall_rank")
    return self.m_rankOpenFlag
end

function ConvertHappyFestivalContrller:reset(  )

end

function ConvertHappyFestivalContrller:purge()
    _instance = nil
end

function ConvertHappyFestivalContrller:showShopView( actId )
	local view = nil
	if self:isOpen() then
		view = Drequire("game.activity.FestivalStore.FestivalCarnival"):create({activityId=actId})
    	PopupViewController:addPopupInView(view)
	else
		view = Drequire("game.activity.FestivalStore.FestivalStoreView"):create()
    	PopupViewController:addPopupInView(view)
	end
	return view
end

function ConvertHappyFestivalContrller:getProgressData()
    local nowProgress, maxProcess = 2,7

    local data = {}

    self.boxInfo = {
        {target_id='10000',reward_id='252915',target_score='2',has_got='0'},
        {target_id='10000',reward_id='252915',target_score='4',has_got='0'},
        {target_id='10000',reward_id='252915',target_score='7',has_got='0'}
    }

    local t_inter = {50,100,200}
    for k, v in ipairs(self.boxInfo) do
        local one = {
            -- fetchId = v.target_id,
            reward = v.reward_id, 
            -- state= and "1" or "2", 
            target = v.target_score, 
            curPro = nowProgress, 
            maxPro = maxProcess,
            -- cornerStyle = true,
            -- cornerItem = 215696,
            -- interval = t_inter[k]
        }
        if tonumber(v.has_got) == 0 then
            one.state = "0"
        elseif tonumber(v.has_got) == 1 then
            one.state = "2"
        elseif tonumber(v.has_got) == 2 then
            one.state = "1"
        end
        
        table.insert(data, one)
    end
    
    local function sortfunc(a,b)
        return tonumber(a.target) < tonumber(b.target) 
    end
    if data and #(data) > 0 then
        table.sort(data, sortfunc)
        local len = #(data)
        for i = 1, len do --插入bottom数据
            data[i].getRewardFunc = function()
                EquipUpgradeCarnivalFetchRewardCmd.new(data[i].fetchId, function (result)
                    -- createTableFlyReward(result.reward)
                end):send()
            end
            if i == 1 then
                data[1].bottom = "0"
            else
                data[i].bottom = data[i - 1].target
            end
        end
    end
    return data
end

function ConvertHappyFestivalContrller:getShopController()
    if not self.m_shopMallController then
        self.m_shopMallController = Drequire("game.shop.ShopMallController").new(22)
    end
    return self.m_shopMallController
end

function ConvertHappyFestivalContrller:getRedDotCount()
    if not self.isRedDotCountInit then
        self.isRedDotCountInit = true
        self:initLoginRedDotData()
    end
    return self.m_redDotCount
end

function ConvertHappyFestivalContrller:initLoginRedDotData()
    self.m_shopMallController:getShopItemDataBackEvent():add(self.onShopDataBack,self)
    self:refreshShopData()
end

function ConvertHappyFestivalContrller:refreshShopData()
    if self.m_shopMallController then
        self.m_shopMallController:getSellItem()
    end
end

function ConvertHappyFestivalContrller:onShopDataBack()
    local shopTbl = self.m_shopMallController:getShopItemInfo()
    self.defaultShopData = {}
    self.luxuryShopData = {}
    local infoData = self.m_shopMallController:getLastInfoRespData()
    self.defaultItemID = infoData[self.m_boxIdDesc[1]]
    self.luxuryItemID = infoData[self.m_boxIdDesc[2]]
    self.m_mallEndTime = infoData.mallEndTime
    for _,shopItem in pairs(shopTbl) do
        if shopItem.m_info.currId == self.defaultItemID then
            table.insert(self.defaultShopData, shopItem)
        elseif shopItem.m_info.currId == self.luxuryItemID then
            table.insert(self.luxuryShopData, shopItem)
        end
    end
    if not self.isLoginInitShopData then
        self.isLoginInitShopData = true
        self:refreshRedDotCount()
        self.m_shopMallController:getShopItemDataBackEvent():remove(self.onShopDataBack,self)
    end
end

function ConvertHappyFestivalContrller:isItemAdd(itemId)
    local tinfo = ToolController:call("getToolInfoForLua", atoi(itemId))
    if tinfo then
        local count = tinfo:call("getCNT")
        self.m_curCountTbl[itemId] = count
        if self.m_lastCountTbl[itemId] then
            if count > self.m_lastCountTbl[itemId] then
                self.m_lastCountTbl[itemId] = count
                return true
            end
        else
            self.m_lastCountTbl[itemId] = count
            return true
        end
    end
    return false
end

function ConvertHappyFestivalContrller:isCanBuyItem()
    local defaultItemID = self.defaultItemID
    local luxuryItemID = self.luxuryItemID
    if string.isNilOrEmpty(defaultItemID) or string.isNilOrEmpty(defaultItemID) then
        return false
    end
    local isDefaultItemAdd = self:isItemAdd(defaultItemID)
    local isLuxuryItemAdd = self:isItemAdd(luxuryItemID)
    if isDefaultItemAdd or isLuxuryItemAdd or not self.m_removeByView then
        local defaultNum = atoi(self.m_curCountTbl[defaultItemID])
        local luxuryNum = atoi(self.m_curCountTbl[luxuryItemID])
        if defaultNum > 0 or luxuryNum > 0 then
            for _,v in ipairs(self.defaultShopData) do
                if v.m_info and v.m_info.price 
                and v.m_info.alreadyBuyTimes < v.m_info.buyTimes 
                and defaultNum >= v.m_info.price then
                    return true
                end
            end
            for _,v in ipairs(self.luxuryShopData) do
                if v.m_info and v.m_info.price 
                and v.m_info.alreadyBuyTimes < v.m_info.buyTimes 
                and luxuryNum >= v.m_info.price then
                    return true
                end
            end
        end
    end
    return false
end

function ConvertHappyFestivalContrller:refreshRedDotCount()
    if self:isCanBuyItem() then
        self.m_redDotCount = 1
        self:addDotAfterCheck()
        self.m_removeByView = false
    else
        self.m_redDotCount = 0
        self:removeDot(true)
    end
end

function ConvertHappyFestivalContrller:removeDotFromView()
    self.m_removeByView = true
    self.m_redDotCount = 0
    self:removeDot(true)
end

return ConvertHappyFestivalContrller