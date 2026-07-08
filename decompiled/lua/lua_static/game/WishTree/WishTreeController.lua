--许愿树控制
local WishTreeController = class("WishTreeController")



local _WishTreeInstance = nil

function WishTreeController.getInstance()
    if  _WishTreeInstance == nil then
        _WishTreeInstance = WishTreeController.new()
    end

    return _WishTreeInstance
end

function WishTreeController:ctor()
   self.actId = "57616"
   ---- 0不能领取 1可以领取 2已经领取
   self.taskState = {
       NOT_FINISH = 0 ,
       FINISH_NOT_REWARD = 1,
       FINISH_AND_REWARD = 2,
   }
end


--主界面信息
function WishTreeController:reqData()
    utils.requestServer( 'kingdomWish.getView', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function WishTreeController:parseData(tbl)
    --dump(tbl,"WishTreeController:parseData------",10)
    --任务列表
    function getTitle(missionId)
         local str = CCCommonUtilsForLua:getPropByIdGroup("general_battle_pass",missionId, "dialogId")
         local title = ""
         local titleList = {}
        if  str and str ~= "" then 
            local arr =  string.split(str,"|")
            title = arr[1]
            if #arr > 1 then 
                for index = 2,#arr do 
                    titleList[#titleList + 1] = getLang(arr[index]) 
                    -- local sArr =  string.split(arr[index],";") 
                    
                    -- if sArr[1] == "0" then 
                    --      titleList[#titleList + 1] = arr[index]
                    -- else 
                    --      titleList[#titleList + 1] = getLang(arr[index]) 
                    -- end 
                   
                end 
            end 
        end 
        return title,titleList
    end 
    if tbl.missions then
        self.taskData = {}
        for i,v in ipairs(tbl.missions) do
            local  title,sList = getTitle(v.missionId)
            local task = {
                 taskId = v.missionId,---任务id 
                 now = tonumber(v.value or 0),---任务当前进度
                 target = tonumber(v.needTimes or 0),--任务目标
                 status = tonumber(v.status),--任务状态 0不能领取 1可以领取 2已经领取
                 title = title,
                 sList = sList,
                 rewardId = CCCommonUtilsForLua:getPropByIdGroup("general_battle_pass",v.missionId, "rewardId"),
            }
             table.insert(self.taskData,task)
             self:taskSort(self.taskData)
         end
    end
    --今日消耗数量
    if tbl.todayUse then
        self.todayUse = tbl.todayUse
    end
    --今日消耗道具
    if tbl.todayItemId then
        self.todayItemId = tbl.todayItemId == "gold" and "5" or tbl.todayItemId
    end
    --今日剩余时间
    if tbl.todayEndTime then
        self.todayEndTime = tonumber(tbl.todayEndTime)/1000
    end
    
    --昨日消耗数量
    if tbl.yesterdayItemNum then
        self.yesterdayUse = tonumber(tbl.yesterdayItemNum)
    end
    --昨日消耗道具
    if tbl.yesterdayItemId then
        self.yesterdayItemId = tbl.yesterdayItemId == "gold" and "5" or tbl.yesterdayItemId
    end
    --昨日返还比例
    if tbl.yesterdayRate then
        self.rate = tonumber(tbl.yesterdayRate)
    end
    --昨日返还是否已领取
    if tbl.yesterDayGained then
        self.isYesterDayReturn = tbl.yesterDayGained == "1"
    end
    -- 优化，昨日的改为取之前的记录 "history":[{"itemId":"","itemNum":0,"rate":0,"gained":true,"dayNum":1}]}
    self.m_history = {}
    if tbl.history then
        self.m_history = tbl.history
    end
    self.m_totalDay = tonumber(tbl.totalDay or 0)

    CCSafeNotificationCenter:postNotification("WishTree_refresh")
end

function WishTreeController:getHistoryList()
    -- 获取历史奖励信息
    local infos = {}
    for i,v in ipairs(self.m_history) do
        v.itemId = v.itemId == "gold" and "5" or v.itemId
        table.insert(infos, v)
    end
    table.sort(infos, function (a, b)
        local aDay = tonumber(a.dayNum)
        local bDay = tonumber(b.dayNum)
        return aDay<bDay
    end)
    local totalDay = self.m_totalDay-1
    if #infos<totalDay then
        -- 插入今天的数据
        local data = {}
        table.insert(infos, data)
        data.itemId = self.todayItemId
        data.itemNum = self.todayUse
        data.rate = '0'
        data.gained = '0'
        data.dayNum = #infos
        data.today = true
        -- 未来
        for i = #infos+1, totalDay do
            data = {}
            table.insert(infos, data)
            data.dayNum = #infos
        end
    end
    return infos
end
--任务排序
function WishTreeController:taskSort(tasks)
    if table.isNilOrEmpty(tasks) then return end
    local function getOrder(task)
        local order = 2
         if task.status == self.taskState.FINISH_NOT_REWARD then
            order = 0
         elseif task.status == self.taskState.NOT_FINISH then
            order = 1
         end
         return order
    end

    table.sort(tasks,function(a,b)
        local orderA = getOrder(a) 
        local orderB = getOrder(b)
        if orderA == orderA then
            return tonumber(a.taskId) < tonumber(b.taskId)
        else
            return orderA < orderB
        end
    end)

end

--领任务奖励
function WishTreeController:reqTaskReward(taskId,index)
    utils.requestServer( 'kingdomWish.fetchMissionAward', 
            {{"taskId",CCString:create(taskId)}}, nil, function ( tbl )
                local task =  self.taskData[index]
              
                  if task.taskId == taskId then
                     task.status = self.taskState.FINISH_AND_REWARD
                    
                  end
                  self:taskSort(self.taskData)
                  CCSafeNotificationCenter:postNotification("WishTree_refresh")
                
                if not table.isNilOrEmpty(tbl.rewardArray) then
                    createTableFlyReward(tbl.rewardArray)
                end
           end ,nil)
end
--领返还奖励
function WishTreeController:reqReturnReward(addNum)
    utils.requestServer( 'kingdomWish.fetchRetAward', 
            {}, nil, function ( tbl )
                self.isYesterDayReturn = true
                --弹奖励领取动画
                local flyTab = {} 
                if tbl.itemId then
                  local cnt = getToolCount(tbl.itemId)
                  local add = math.max(0,tonumber(tbl.num) - cnt)
                  local reward = 
                           {
                               type = "7",
                               value = {
                                   count = tostring(tbl.num),
                                   itemId = tbl.itemId,
                                   rewardAdd = tostring(add),
                                   uuid = tbl.uuid or ""
                               }
                           }
                    table.insert(flyTab,reward)
                else
                    local reward = 
                           {
                            type = "5",
                            value = tostring(tbl.num)
                           
                           }
                    table.insert(flyTab,reward)
                end
                createTableFlyReward(flyTab, false)
               
            end ,nil)
end

--领返还奖励
function WishTreeController:reqHistoryReward(dayNum)
    local params = {{"dayNum",CCInteger:create(tonumber(dayNum))}}
    utils.requestServer( 'kingdomWish.fetchRetAward', 
            params, nil, function ( tbl )
                -- 修改数据
                for i,v in ipairs(self.m_history) do
                    if tonumber(v.dayNum) == tonumber(dayNum) then
                        v.gained = '1'
                        break
                    end
                end
                --弹奖励领取动画
                local flyTab = {} 
                if tbl.itemId then
                  local cnt = getToolCount(tbl.itemId)
                  local add = math.max(0,tonumber(tbl.num) - cnt)
                  local reward = 
                           {
                               type = "7",
                               value = {
                                   count = tostring(tbl.num),
                                   itemId = tbl.itemId,
                                   rewardAdd = tostring(add),
                                   uuid = tbl.uuid or ""
                               }
                           }
                    table.insert(flyTab,reward)
                else
                    local reward = 
                           {
                            type = "5",
                            value = tostring(tbl.num)
                           
                           }
                    table.insert(flyTab,reward)
                end
                createTableFlyReward(flyTab, false)

                CCSafeNotificationCenter:postNotification("WishTree_receive_history")
               
            end ,nil)
end


--活动是否开启
function WishTreeController:isOpen()
    if isCrossServerNow() then return false end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("kingdom_wish") == false then return false end

    local actObj = ActivityController:call("getActObj", self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        self.startTime = startTime
        self.endTime = endTime
        if startTime < now and now < endTime then
            return true
        end
    end
    return false
end

function WishTreeController:showPopView()
    if self:isOpen() then
        local view = Drequire("game.WishTree.WishTreeView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
   
end



return WishTreeController
