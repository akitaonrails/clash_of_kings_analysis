---日常 百万雄兵  控制类
local MillionSoldiersController = class("MillionSoldiersController")

local _MillionSoldiersInstance = nil

function MillionSoldiersController.getInstance()
    if not _MillionSoldiersInstance then
        _MillionSoldiersInstance = MillionSoldiersController.new()
    end

    return _MillionSoldiersInstance
end
function MillionSoldiersController:purge()
    _MillionSoldiersInstance = nil
end
-----------------------------------------------------

function MillionSoldiersController:ctor()
    self.actId = "57566"
    self.isShow =  false
    self.tasks = {}---任务数据
 
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
   -- para2 = "101312;101312;101312"
    self.dialog = string.split(para2,";")
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
    --para3 = "256406;256406;256406"
     self.rewardIds = string.split(para3,";")
end

function MillionSoldiersController:reqData()
    utils.requestServer( 'festivalview.data', 
    {{"activityId",CCString:create( self.actId)}}, nil, function ( tbl )
    
      self:parseData(tbl)
    end )
end

function MillionSoldiersController:parseData(tbl)
   
    if tbl.today and tbl.totalDay then
        self.isShow = tonumber(tbl.today) + 1 <=  tonumber(tbl.totalDay)
    end
   
   if tbl.rewardMinLevel then
      self.rewardMinLevel = tonumber(tbl.rewardMinLevel)
   end
  
    if tbl.dayConfig then
        self.tasks[1] = {} --每日领取数据
        local v =  tbl.dayConfig
        self.tasks[1][1] = {desc = self.dialog[1],type = 1,isReward = v.isReward == "1",isBuy = v.isPay == "1",rewardId = v.reward,exchangeId = v.exchangeId}
        if v.nextDayReward then
            self.tasks[1][2] = {desc = self.dialog[2],type = 1,rewardId = v.nextDayReward}
        end

        local rwdData = GlobalData:call("getCachedRewardData",v.reward)
             
        if not rwdData then
              GlobalData:call("requestRewardData",v.reward)
        end
    end
 
   if tbl.killTask then
    self.tasks[2] = {} --奋勇杀敌数据
      for i, v in ipairs(tbl.killTask) do
        -- body
        local data = {index = i,desc = self.dialog[3],param = {v.need,v.needLevel}, type = 2,id = v.id,isReward = v.isReward == "1",rewardId = self.rewardIds[i],need = tonumber(v.need),now = tonumber(v.killed) }
        if data.isReward then
            data.state = 2 -- 已领奖
        else
            data.state = data.now >= data.need and 0 or 1 --0 已完成  1 未完成
        end
        self.tasks[2][i] = data
          
           --任务
       local rwdData = GlobalData:call("getCachedRewardData",v.rewardId)
             
        if not rwdData then
            GlobalData:call("requestRewardData", v.rewardId)
        end
      end
    
        self:sort(self.tasks[2])
    end
    CCSafeNotificationCenter:postNotification("millionSoldiers_refresh")
    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateMillionSoldiers"), "1")
    CCSafeNotificationCenter:postNotification(MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:postNotification(MSG_UPDATE_TIP_COUNT_MAIN)
end
function MillionSoldiersController:reqGetReward(activityId,type,id)
   id = id == nil and "" or id
  
    utils.requestServer( 'festivalview.reward', 
    {{"activityId",CCString:create(activityId)},{"type",CCInteger:create(type)},{"id",CCString:create(id)}}, nil, function ( tbl )
        if tbl.reward then
            createTableFlyReward(tbl.reward)
        end
        if tbl.refresh then
           self:parseData(tbl.refresh)
        end
       
    end )
end
function MillionSoldiersController:sort(tbl)
    if not tbl or next(tbl) == nil then return end
    table.sort(tbl,function (a,b)
        -- body
        if a.state and b.state then
            if a.state ~=  b.state then
                return  tonumber(a.state) < tonumber(b.state)
            else
                -- body
                return tonumber(a.id) < tonumber(b.id )
            end
        end 
        return true
    end)
end
function MillionSoldiersController:getRedCountByType(type)
    local task = self.tasks[type]
  
    if task == nil or next(task) == nil then return 0 end
    local resCnt = 0
    for i, v in ipairs(task) do
        -- body
        if v.state and v.state == 0 then
            resCnt = resCnt +1
        end
        if  v.isBuy and (v.isReward ==  false or v.isBuy == false) then
            resCnt = resCnt +1
        end
        
    end
    return resCnt
end
function MillionSoldiersController:getRedCount()
    -- body
    local count = 0
    for index = 1, 2 do
        -- body
        count = count + self:getRedCountByType(index)
    end
    return count
end

function MillionSoldiersController:isOpen()
    if isCrossServerNow() then return false end
    if CCCommonUtilsForLua:isFunOpenByKey("million_soldiers") then
        
       
        return self.isShow
        
    end
    return false
end

return MillionSoldiersController