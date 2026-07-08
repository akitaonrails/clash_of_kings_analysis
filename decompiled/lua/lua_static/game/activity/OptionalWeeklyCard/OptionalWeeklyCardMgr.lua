-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local OptionalWeeklyCardMgr = class("OptionalWeeklyCardMgr",superClass)

local _instance = nil
function OptionalWeeklyCardMgr.getInstance()
    if _instance == nil then
        _instance = OptionalWeeklyCardMgr.new("57635","OptionalWeekCard_face","diy_exchange")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

local CHOOSE_NUM = 4
function OptionalWeeklyCardMgr:reset(  )
    self.m_curData = nil
    self.m_localSelectedData = nil
end

function OptionalWeeklyCardMgr:getInitViewEventEvent()
    local initViewEvent = self.m_initViewEvent
    if not initViewEvent then
        initViewEvent = utils.getEventClass():create()
        self.m_initViewEvent = initViewEvent
    end
    return initViewEvent
end

function OptionalWeeklyCardMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function OptionalWeeklyCardMgr:reqData( isRefresh )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if isRefresh then
            self:getRefreshViewEvent():emit()
        else
            self:getInitViewEventEvent():emit(tbl)
        end
    end)
end

function OptionalWeeklyCardMgr:setCurrBuyLibaoIndex(index)
    self.m_curBuyLibaoIndex = index
end


function OptionalWeeklyCardMgr:getCurrBuyLibaoIndex()
    return self.m_curBuyLibaoIndex or 3
end

function OptionalWeeklyCardMgr:setWeekCardItems( callback )
    local localArry = self:getLocalBoxData(1)
    if table.isNilOrEmpty(localArry) or #localArry < 3 then
        return
    end

    local reportItemLst = {}
    local itemId1 = ""    
    local itemArray = self:getOptionalItemArry(1)
    for k = 1, 3 do
        local idx = localArry[k]
        local itemInfo = itemArray[idx]
        if itemInfo then
            if k < 3 then
                itemId1 = itemId1 .. itemInfo.itemId .. ";"
            else
                itemId1 = itemId1 .. itemInfo.itemId 
            end        
            table.insert(reportItemLst, itemInfo.itemId)
        end
    end
 
    local itemId2 = ""
    local nType2Idx = self:getLocalBoxData(2)    
    if nType2Idx then
        local arry = self:getOptionalItemArry(2)
        if arry and arry[nType2Idx] then
            itemId2 = arry[nType2Idx].itemId
            table.insert(reportItemLst, itemId2)
        end        
    end

    local itemId3 = ""
    local nType3Idx = self:getLocalBoxData(3)    
    if nType3Idx then
        local arry = self:getOptionalItemArry(3)
        if arry and arry[nType3Idx] then
            itemId3 = arry[nType3Idx].itemId
            table.insert(reportItemLst, itemId3)
        end        
    end

    
    local param = {
        {"activityId",CCString:create(self:getActId())},
        {"itemIdList1",CCString:create(itemId1)},     
    }

    local curLibaoIndex = self:getCurrBuyLibaoIndex()

    if curLibaoIndex == 2 or curLibaoIndex == 3 then
        if itemId2 ~= "" then
            table.insert(param, {"itemId2",CCString:create(itemId2)})                         
        end
    end

    if curLibaoIndex == 3 then
        if itemId3 ~= "" then
            table.insert(param, {"itemId3",CCString:create(itemId3)})          
        end
    end    

    utils.requestServer('festivalview.share',param, nil, function(res) if callback then callback(res, reportItemLst) end end)
end

function OptionalWeeklyCardMgr:getReward(reportItemLst)
    utils.requestServer("festivalview.reward",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )                
        self:reqData( true)
        createTableFlyReward(tbl.rewardArray)
        if not table.isNilOrEmpty(reportItemLst) then
            local curTime = getTimeStamp()
            for k = 1, #reportItemLst do
                LogController:postEventLog("OptionalWeeklyCardGetReward", {uuid = curTime ,  exchangeId = self:getCurrentData("exchangeId"), rewardId = reportItemLst[k] })
            end
        end        
    end)
end

function OptionalWeeklyCardMgr:getOptionalItemArry(index)
    if not index then
        return {}
    end
    return self.m_curData["array" .. index] or {}
end



function OptionalWeeklyCardMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end

    local exchangeArray = self:getCurrentData("exchangeArray")
    if table.isNilOrEmpty(exchangeArray) then
        return
    end

    local exchangeId = self:getCurrentData("exchangeId")   
     -- 已购买
     if exchangeId ~= "" then
        for k = 1, 3 do 
            if exchangeArray[k] == exchangeId then
                self:setCurrBuyLibaoIndex(k)
                break
            end
        end
    end 
end

function OptionalWeeklyCardMgr:getBoxInfoByType( type )
    return self.m_infoTypeArray and self.m_infoTypeArray[type] or {}
end

function OptionalWeeklyCardMgr:getLocalBoxData( type )
    return self.m_localSelectedData and self.m_localSelectedData[type] and self.m_localSelectedData[type] or nil
end

function OptionalWeeklyCardMgr:setLocalBoxData(nType, index)
    if not nType or not index then
        self:getRefreshViewEvent():emit()
        return 
    end

    local itemArray = self:getOptionalItemArry(nType)
    if table.isNilOrEmpty(itemArray) then
        self:getRefreshViewEvent():emit()
        return 
    end
    
    local itemInfo = itemArray[index]
    if table.isNilOrEmpty(itemInfo) then
        self:getRefreshViewEvent():emit()
        return 
    end

    self.m_localSelectedData = self.m_localSelectedData or {}
  
    if nType == 1 then
        self.m_localSelectedData[nType] = self.m_localSelectedData[nType] or {}
        local items = self.m_localSelectedData[nType]
        local bFind = false
        for k = 1, 3 do
            if items[k] == index then
                bFind = true
                break
            end
        end
        if not bFind and #items < 3 then
            items[#items + 1] = index
        end
        self.m_localSelectedData[nType] = items
    else
        self.m_localSelectedData[nType] = index
    end
    self:getRefreshViewEvent():emit()
end


function OptionalWeeklyCardMgr:removeLocalBoxData(index)
    local nType = 1
    if index == 4 then
        nType = 2        
    end

    if index == 5 then
        nType = 3        
    end

    self.m_localSelectedData = self.m_localSelectedData or {}
    if nType == 1 then
        local tmpArry = self.m_localSelectedData[nType] or {}
        table.remove(tmpArry, index)
        self.m_localSelectedData[nType] = tmpArry
    else
        self.m_localSelectedData[nType]= nil
    end
    self:getRefreshViewEvent():emit()
end

function OptionalWeeklyCardMgr:removeLocalBoxDataForItemBox(nType, index)
    if nType == 1 then
        local tmpArry = self.m_localSelectedData[nType] or {}
        for k = 1, 3 do
            if tmpArry[k] == index then
                table.remove(tmpArry, k)
                break
            end        
        end        
        self.m_localSelectedData[nType] = tmpArry
    else
        if self.m_localSelectedData[nType] == index then
            self.m_localSelectedData[nType]= nil
        end        
    end
    self:getRefreshViewEvent():emit()
end

function OptionalWeeklyCardMgr:getInfoByLibaoId(id)
    local info = table.find(self.m_curData.infoArray, function(cur)
        return cur.exchangeId == id
    end)
    return info
end

function OptionalWeeklyCardMgr:getCurrentData( key )
    if key then
        return self.m_curData and self.m_curData[key]
    end
    return self.m_curData
end

function OptionalWeeklyCardMgr:showView(  )
    local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then            
            self:setCurrBuyLibaoIndex(3)
            view = Drequire("game.activity.OptionalWeeklyCard.OptionalWeeklyCardView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function OptionalWeeklyCardMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return OptionalWeeklyCardMgr
