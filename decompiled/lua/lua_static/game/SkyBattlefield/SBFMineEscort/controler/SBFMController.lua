local SBFMController = class("SBFMController")
local  SBFMCommands =  require("game.SkyBattlefield.SBFMineEscort.controler.SBFMCommands") 
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")
local CELL_HEIGHT = 59

--c++ 每帧20个队列形象和行军线保护
--lua 暂时每帧10个看看压力
local MarchAddPerFrame = 20

local _SBFEInstance = nil

function SBFMController.getInstance()
    if not _SBFEInstance then
        _SBFEInstance = SBFMController.new()
    end

    return _SBFEInstance
end

function SBFMController:ctor()
    --行军信息
    self.marchInfos = {}
    --移除队列数据
    self.removeUuids = {}
    --移除队列UI
    self.removeQids = {}
    --跟踪队列ID
    self.followMarchId = ""
    --将要打开的队列详情
    self.willShowMarchId = ""
    --功能开关
    self.funSwitch = false
    --功能开启等级
    self.openLevel = 16
    --国运信息
    self.speAct = nil
    --国运开始时间
    self.speStartTime = 0
    --国运结束时间
    self.speEndTime = 0
    --国运路线
    self.path = 0
    --国运驿站信息
    self.station = {}

    self.isInit = false 


    self.aggregationsMarch = {} --集会大厅的形象

    self:setRootAssemblePoint()
    --监听消息

    registerScriptObserver(self, self.receive, "SBFM_COMMERCIAL_RECEIVE")
    registerScriptObserver(self, self.attack, "SBFM_COMMERCIAL_ATTACK")
    registerScriptObserver(self, self.assist, "SBFM_COMMERCIAL_ASSIST")
   
     gNotifierCenter:listen("SBFM_AddAggregationQueue", self.updateAggregationQueues, self)
     gNotifierCenter:listen("SBFM_DeleteAggregationQueue", self.daleteAggregationQueues, self)
    ---启动帧定时器
    self:schedule()

    self.marchCtl = SkyBattlefieldMarchController.getInstance()

    self.root_march_arr = {}
end

--------地图场景--------
function SBFMController:initQueue(data)
    self.root_march_arr = {}
    self.aggregationsMarch = {}

    if data.caravan then
        for _, escor in ipairs(data.caravan) do
            self:addEscortQueue(escor)
        end
    end

    if data.marches then
        self:addAttackQueue(data)
    end

    if data.speAct then
        self.speAct = data.speAct
    end

    if data.path then
        self.path = atoi(data.path)
    end

    if data.station then
        self.station = data.station
    end

     if data.carinfoArray then
       for k,v in pairs(data.carinfoArray) do 
        self:updateRootAssemble(v)
       end   
     end
    gNotifierCenter:trigger("SkyRootAssembleIcon_view")
end

function SBFMController:test(cmdData)
    
    SBFMCommands:test(cmdData)
end 
function SBFMController:update(dt)
    if not self.funSwitch then return end
    
    if not self.isInit then return end

    local initWorld = WorldController:call("getInstance"):getProperty("initWorld")
    local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
    local now = WorldController:call("getTime")
    local addNum = 0
    
    for uuid, model in pairs(self.marchInfos) do
        if initWorld and selfServer  and model:update(now, dt, self.followMarchId) then
            addNum = addNum + 1
        end

        if initWorld and self.willShowMarchId == model.uuid then
            self:showTroopInfo(model.uuid)
            self.willShowMarchId = ""
        end

        local rmUuid, rmQid = model:checkOverTime(dt)
        if rmUuid then
            table.insert(self.removeUuids, rmUuid) 
        end

        if rmQid then 
            table.insert(self.removeQids, rmQid)
        end
    end
     

    for uuid, model in pairs(self.aggregationsMarch) do
        if initWorld and selfServer  and model:update(now, dt, self.followMarchId) then
           -- addNum = addNum + 1
        end

        -- if initWorld and self.willShowMarchId == model.uuid then
        --     self:showTroopInfo(model.uuid)
        --     self.willShowMarchId = ""
        -- end

          local rmUuid = model:checkOverTime(dt)
         if rmUuid then
            table.insert(self.removeUuids, rmUuid) 
         end

        --  if rmQid then 
        --      table.insert(self.removeQids, rmQid)
        --  end
    end


    for _, uuid in ipairs(self.removeUuids) do
        self.marchInfos[uuid] = nil
        self.aggregationsMarch[uuid] = nil
    end
    self.removeUuids = {}
    if #self.removeQids > 0 then
        --移除UI队列
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
    end
end


 function SBFMController:deleteAggregationQueues(tbl)

     local marchInfo = self.aggregationsMarch[data.teamId]

     if  marchInfo then 
        marchInfo.isTimeOver = true 
     end 
 end 
 function SBFMController:updateAggregationQueues(tbl)

    
 end 

--<ItemSpec id="sky_s5_build" k1="10" k2="10" k3="5" k4="5" k5="326;78|621;328|372;621|78;374" k6="372;78|627;374|326;621|78;328"/>	
function SBFMController:setRootAssemblePoint()
      local gatePos = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_s5_build","k5") -- 攻城车
      local carPos =CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_s5_build","k6") -- 集结抢矿

      
      local  getArr = function (str)
         local reArr = {}
         local arr = string.split(str,"|") 

         for _,v in ipairs(arr) do
            local pos = string.split(v,";")
            reArr[#reArr+1] = {x=tonumber(pos[1]),y=tonumber(pos[2])}
         end

         return reArr
      end
      
      self.car_root_pos = getArr(carPos)
      self.gate_root_pos = getArr(gatePos)
end 
function SBFMController:updateRootAssemble(dict)
     
    self.root_march_arr[dict.type] = dict
    
     local  SkyCampWarController = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    local marchInfo = self.aggregationsMarch[dict.teamId]
    if not marchInfo and dict.type == "3" and dict.teamId ~= "" then  --没有,所以是个新增的队列 
    
        SkyCampWarController:reqSkyCampWarDetail(dict.teamId,true,function ( tbl )
          self:addAggregation(tbl)
        end)
    end  
    gNotifierCenter:trigger("SkyRootAssembleIcon_view")
    SkyCampWarController:reqSkyCampWar()
  
    
end

function SBFMController:addAggregation(data)
    
    local marchInfo = self.aggregationsMarch[data.teamId]
    
   if not marchInfo then  -- 只有自己阵营   --这个是集结时的马车 
      marchInfo = Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMAggregationQueueModel").new()
      self.aggregationsMarch[data.teamId] = marchInfo
   end  

    marchInfo:parse(data,isInit) --这里需要同步一下结束时间 
    
end 

function SBFMController:addEscortQueue(data)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local mineUid = playerInfo:getProperty("uid")
    local myCampId =   SkyBattlefieldController.getInstance().myCampId
    local marchInfo = self.marchInfos[data.uuid]
    local isInit = false
    if not marchInfo then
        
        if data.type == "1" or data.type == "2" then 
            marchInfo = Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMDartsQueueModel").new() -- 矿车形象
        elseif data.type == "3" then 
            marchInfo = Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMGoddessQueueModel").new() -- 女神形象
        elseif data.type == "4"  then  --- 集结队列
            marchInfo = Drequire("game.SkyBattlefield.SBFMineEscort.model.SBFMRootAssembleQueueModel").new() -- 女神形象
        end 
       
        isInit = true
    end
    marchInfo:parse(data,isInit)
    --标记镖车
    marchInfo:setDarts()
    local rmQid = marchInfo:setOwnerType(mineUid, myCampId)
    self.marchInfos[marchInfo.uuid] = marchInfo
    --同步时间

    if marchInfo.ownerType == PlayerType.PlayerSelf then
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_ADD)
    end
    
    if rmQid then
        table.insert(self.removeQids, rmQid)
        CCSafeNotificationCenter:postNotification(MSG_QUEUE_REMOVE)
    end
end

function SBFMController:addAttackQueue(data)
    if data and data.marches then
        local playerInfo = GlobalData:call("getPlayerInfo")
        local mineUid = playerInfo:getProperty("uid")
        local myCampId =   SkyBattlefieldController.getInstance().myCampId
        local notify = false

        local function getDartsLocation(uuid)
            if self.marchInfos[uuid] and self.marchInfos[uuid].getLocation then
                return self.marchInfos[uuid]:getLocation()
            end
        end

        for _, oneData in ipairs(data.marches) do
            local marchInfo = self.marchInfos[oneData.uuid]

            if marchInfo and marchInfo.marchType ~= atoi(oneData.marchType) then
                marchInfo:clearMarch()
                if marchInfo.ownerType == PlayerType.PlayerSelf then
                    table.insert(self.removeQids, marchInfo.marchQid)
                end
                
                self.marchInfos[oneData.uuid] = nil
                marchInfo = nil
            end

            if not marchInfo then
                --接镖和返回直线队列
                if atoi(oneData.marchType) == 3 
                    or atoi(oneData.marchType) == 5
                    or atoi(oneData.marchType) == 7
                 then
                    marchInfo = require("game.SkyBattlefield.SBFMineEscort.model.SBFMNormalQueueModel").new()
                --攻击队列队列 贝塞尔曲线
                elseif atoi(oneData.marchType) == 2 then  
                    marchInfo = require("game.SkyBattlefield.SBFMineEscort.model.SBFMBezierQueueModel").new()
                    marchInfo:setDartsCb(getDartsLocation)
                elseif atoi(oneData.marchType) == 6 then    --   
                    marchInfo = require("game.SkyBattlefield.SBFMineEscort.model.SBFMAssembleQueueModel").new()
                    notify = true
                end
            end

            if marchInfo then
                marchInfo:parse(oneData)
                marchInfo:setOwnerType(mineUid, myCampId)
                self.marchInfos[oneData.uuid] = marchInfo

                if marchInfo.ownerType == PlayerType.PlayerSelf then
                    notify = true
                end
            end
        end

        if notify then
            CCSafeNotificationCenter:postNotification(MSG_QUEUE_ADD)
        end
    end
end

function SBFMController:schedule() 
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
    --self:update() --先跑一次
end

function SBFMController:unSchedule()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function SBFMController:getMarchInfo(uuid)
    return self.marchInfos[uuid]
end

function SBFMController:getRootMarchInfo(uuid)
    return self.aggregationsMarch[uuid]
end

local function sortByTag(m1, m2)
    if m1 and m2 then
        return m1.marchTag < m2.marchTag
    else
        return false
    end
end


function SBFMController:getMarchNumbers()
    local number  = 0 
    for uuid, marchInfo in pairs(self.marchInfos or {}) do
        if marchInfo.ownerType == PlayerType.PlayerSelf and  not marchInfo:isDarts() then --框车不需要展示在对列列表中
            number = number + 1
        end
    end

    return number 
end 


function SBFMController:GetSkyCityIsMove()
    local number  = 0 
    for uuid, marchInfo in pairs(self.marchInfos or {}) do
        if marchInfo.ownerType == PlayerType.PlayerSelf and  not marchInfo:isDarts() then --框车不需要展示在对列列表中
            
           if marchInfo.team  and marchInfo.team ~= "" then 
            number = number + 1
           end 
          
        end
    end

    return number 
end 
--队列显示在主UI
function SBFMController:createQueueUI(recipient)
    if recipient then
        local queueNode = recipient:objectForKey("node")

        for _, marchQid in ipairs(self.removeQids) do
            queueNode:removeChildByTag(marchQid)
        end

        if #self.removeQids > 0 then self.removeQids = {} end


        local isExpansion = recipient:objectForKey("isExpansion"):getValue()
        local showMarch = {}
        for uuid, marchInfo in pairs(self.marchInfos) do
            if marchInfo.ownerType == PlayerType.PlayerSelf and  not marchInfo:isDarts() then --框车不需要展示在对列列表中
                table.insert(showMarch, marchInfo)
            end
        end
        
        --预防UI队列上下跳动
        table.sort(showMarch, sortByTag)

        for _, marchInfo in ipairs(showMarch) do
            local cell = queueNode:getChildByTag(marchInfo.marchQid)
            if not cell then
                cell = require("game.SkyBattlefield.SBFMineEscort.ui.SBFMQueueCell"):create(marchInfo.uuid)
                queueNode:addChild(cell)
            end
            cell:setPositionY(self.marchCtl.getInstance().tmpHeight)
            cell:setTag(marchInfo.marchQid)
            self.marchCtl.getInstance().tmpHeight = self.marchCtl.getInstance().tmpHeight - CELL_HEIGHT
            self.marchCtl.queueCount = self.marchCtl.getInstance().queueCount + 1
            if isExpansion and   self.marchCtl.getInstance().queueCount > 2 then
                cell:setVisible(false)
            else
                cell:setVisible(true)
            end
        end
        
       -- recipient:setObject(CCString:create(tostring(queueCount)), "queueCount")
    end
end

function SBFMController:showTroopInfo(uuid)
    local marchInfo = self.marchInfos[uuid]
    if marchInfo then

        if marchInfo.type == 4  or  marchInfo.teamType == 3  then 
             local view = Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMRootTroopInfoView"):create(uuid,true) -- 是新军类型
              PopupViewController:addPopupView(view)
        else 
              local view = Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMTroopInfoView"):create(uuid)
               PopupViewController:addPopupView(view)
        end 
      
        return 
    end
    
    local aggregationMarchInfo = self.aggregationsMarch[uuid]
    if aggregationMarchInfo then
        local view = Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMRootTroopInfoView"):create(uuid,false) --这个是自己画的类型 
        PopupViewController:addPopupView(view)
    end
end




function SBFMController:receive(dict)
    local data = dictToLuaTable(dict)

    local cmdData = {}
    cmdData.type = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "sky_big_bodyguard_level",  data.id, "type"))
    cmdData.petDragonUid = data.petDragonUid
    cmdData.generalId = data.generalId
    cmdData.soldiers = data.soldiers
    cmdData.aormationId = data.aormationId
    cmdData.battleBookUuid = data.battleBookUuid
    if sizen(data.soldiers) == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
        return 
    end
    self:preSubSoilders(data.soldiers)

    local mineUid = PlayerInfoController:getUid()
    local setKey = string.join("", "CommercialStop", mineUid)
    local stop = cc.UserDefault:getInstance():getBoolForKey(setKey, true)
    cmdData.unStop = not stop
    local insurance = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_big_bodyguard_level",  data.id, "insurance")
    if not string.isNilOrEmpty(insurance) then
       local setKey1 = string.join("", "CommercialInsurance", mineUid)
       local isPayInsurance = cc.UserDefault:getInstance():getBoolForKey(setKey1, true)
       cmdData.isPayInsurance = not isPayInsurance
    end
    
    SBFMCommands:receive(cmdData)
end

function SBFMController:attack(dict)
    local data = dictToLuaTable(dict)

    local cmdData = {}
    cmdData.uuid = data.id
    cmdData.petDragonUid = data.petDragonUid
    cmdData.generalId = data.generalId
    cmdData.soldiers = data.soldiers
    cmdData.aormationId = data.aormationId
    cmdData.battleBookUuid = data.battleBookUuid
    
    if data.isTeam and data.isTeam ~= "" then 
        cmdData.isTeam = data.isTeam
        cmdData.wtIndex = data.wtIndex
        if data.teamId and data.teamId ~= "" then
            cmdData.teamId = data.teamId
        end  
      
    end 
    if data.isSuper and data.isSuper ~= "" then 
        cmdData.isSuper = data.isSuper
    end
    if sizen(data.soldiers) == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
        return 
    end
    self:preSubSoilders(data.soldiers)

    SBFMCommands:attack(cmdData)
end

function SBFMController:assist(dict)
    local data = dictToLuaTable(dict)

    local cmdData = {}
    cmdData.uuid = data.id
    cmdData.petDragonUid = data.petDragonUid
    cmdData.generalId = data.generalId
    cmdData.soldiers = data.soldiers
    cmdData.aormationId = data.aormationId
    cmdData.battleBookUuid = data.battleBookUuid

    if data.isTeam and data.isTeam ~= "" then 
        cmdData.isTeam = data.isTeam
        cmdData.wtIndex = data.wtIndex
        if data.teamId and data.teamId ~= "" then
            cmdData.teamId = data.teamId
        end  
      
    end 
    
    if sizen(data.soldiers) == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("105112"))
        return 
    end

    self:preSubSoilders(data.soldiers)

    SBFMCommands:assist(cmdData)
end

function SBFMController:accelerate(param)
    local data = dictToLuaTable(param)

    if  not self:getMarchInfo(data.uuid) then return end 
    if data.uuid and data.itemId then
        local uuid = data.uuid
        local itemId = atoi(data.itemId)
        SBFMCommands:accelerate(uuid, itemId)
    end
end

function SBFMController:recall(uuid)
    SBFMCommands:recall(uuid)
end

function SBFMController:reinforce(uuid)
    SBFMCommands:reinforce(uuid)
end

function SBFMController:viewTroop(uuid)
    SBFMCommands:viewTroop(uuid)
end


function SBFMController:ViewCaravanTroop(uuid)
    SBFMCommands:ViewCaravanTroop(uuid)
end

function SBFMController:CaravanDetailTroop(uuid)
    SBFMCommands:CaravanDetailTroop(uuid)
end

function SBFMController:refreshMult(uuid)
    SBFMCommands:refreshMult(uuid)
end

function SBFMController:reqEnemySpeed(uuid)
    SBFMCommands:reqEnemySpeed(uuid)
end

function SBFMController:pointDetail(uuid)
    SBFMCommands:pointDetail(uuid)
end

function SBFMController:syncQueueData()
    self.funSwitch = CCCommonUtilsForLua:isFunOpenByKey("sky_big_bodyguard")
    self.openLevel = CCCommonUtilsForLua:call("getPropByIdGroup","data_config","commercial","k1")
    self.openLevel = tonumber(self.openLevel) or 16

   -- if self.funSwitch then
        SBFMCommands:syncQueue()
    --end
end

--删除不是自己类型的行军信息
function SBFMController:removeOthers()
    self.followMarchId = ""

    local removeT = {}
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType ~= PlayerType.PlayerSelf and  (not marchInfo:isDarts())  then
            table.insert(removeT, uuid)
        end
    end

    for _, uuid in ipairs(removeT) do
        if self.marchInfos[uuid] then
            self.marchInfos[uuid]:clearMarch()
            self.marchInfos[uuid] = nil
        end
    end
end

--移除所有队列
function SBFMController:clearAllMarch()
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType == PlayerType.PlayerSelf then
            table.insert(self.removeQids, marchInfo.marchQid)
        end
    end
    self.marchInfos = {}
    self.followMarchId = ""
    self:syncQueueData()
end

--地图点击判断是否点到队列
function SBFMController:clickMap(param)
    local p = dictToLuaTable(param)
    local pt = ccp(atoi(p.x), atoi(p.y))

    local findUuid = ""
    for uuid, model in pairs(self.marchInfos) do
        if model:isClickOnSelf(pt) then
            self:showTroopInfo(uuid)
            self.followMarchId = uuid
            findUuid = uuid
            break
        end
    end    
    
    if findUuid == "" then
        for uuid, model in pairs(self.aggregationsMarch) do
            if model:isClickOnSelf(pt) then
                self:showTroopInfo(uuid)
                self.followMarchId = uuid
                findUuid = uuid
                break
            end
        end    
    end
   

    if findUuid ~= "" then
        param:setObject(CCString:create(uuid), "uuid")
    end
end

function SBFMController:preSubSoilders(soldiers)
    for armyId, armyNum in pairs(soldiers) do
        local armyInfo = GlobalData:call("getArmyInfoById", armyId)
        if armyInfo then
            local free = armyInfo:getProperty("free")
            local march = armyInfo:getProperty("march")
            free = free - atoi(armyNum)
            free = free > 0 and free or 0
            march = march + atoi(armyNum)
            march = march > 0 and march or 0
            armyInfo:setProperty("free", free)
            armyInfo:setProperty("march", march)
        end
    end
end

function SBFMController:revertSoilders(soldiers)
    for armyId, armyNum in pairs(soldiers) do
        local armyInfo = GlobalData:call("getArmyInfoById", armyId)
        if armyInfo then
            local free = armyInfo:getProperty("free")
            local march = armyInfo:getProperty("march")
            free = free + atoi(armyNum)
            free = free > 0 and free or 0
            march = march - atoi(armyNum)
            march = march > 0 and march or 0
            armyInfo:setProperty("free", free)
            armyInfo:setProperty("march", march)
        end
    end
end

function SBFMController:marchBackSync(data)
    if data.soldiers then
        for _, armyData in ipairs(data.soldiers) do
            local armyInfo = GlobalData:call("getArmyInfoById", armyData.id)
            if armyInfo then
                armyInfo:setProperty("free", atoi(armyData.free))
                if armyData.march then
                    armyInfo:setProperty("march", atoi(armyData.march))
                end
            end
        end
        CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
        CCSafeNotificationCenter:postNotification(MSG_TROOPS_CHANGE)
    end
end

function SBFMController:requestMyTroop()
    local removeT = {}
    for uuid, marchInfo in pairs(self.marchInfos) do
        if marchInfo.ownerType == PlayerType.PlayerSelf then
            local marchUuid = marchInfo:isDarts() and marchInfo.escortUuid or marchInfo.uuid
            if marchUuid ~= "" then
                self:viewTroop(marchUuid)
            end
        end
    end
end


local RomanNum = 
{
    "137054",
    "137055",
    "137056",
    "137057",
}
--------UI场景--------
function SBFMController:getPath(src)
    local path = {}
    local count = #RomanNum
    if RomanNum[src] then
        while #path < count do
            table.insert(path, getLang(RomanNum[src]))
            src = src + 1
            if src > count then src = 1 end
        end
    end

    return table.concat(path, "-")
end

function SBFMController:reqMineData()
    SBFMCommands:reqMineData()
end

function SBFMController:reqOtherData()
    SBFMCommands:reqOtherData()
end

function SBFMController:jumpCamel(uuid)
    PopupViewController:call("removeAllPopupView")
    SBFMCommands:jumpCamel(uuid)
end

function SBFMController:prayCamel(uuid)
    SBFMCommands:prayCamel(uuid)
end

function SBFMController:refreshCamel(configId)
    SBFMCommands:refreshCamel(configId)
end

function SBFMController:continueCamel(uuid)
    SBFMCommands:continueCamel(uuid)
end

function SBFMController:getMarchTime(uuid)
    SBFMCommands:getMarchTime(uuid)
end

function SBFMController:scout(index, uuid, name)
    SBFMCommands:scout(index, uuid, name)
end

function SBFMController:saveRefresh()
    SBFMCommands:saveRefresh()
end

function SBFMController:miniMap()
    if self.funSwitch then
        SBFMCommands:miniMap()
    end
end

function SBFMController:isActivityOpen()
    local actObj = ActivityController:call("getActObj", "57721")
    if actObj then
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        local worldTime = getWorldTime()
        if startTime < worldTime and worldTime < endTime then
            return true
        end
    end

    return false
end
-- --地图镖车线路
-- function SBFMController:addCamelRoad()
--     if self.funSwitch == false then return end
--     if self:isActivityOpen() == false then return end

--     local world = WorldMapView:call("instance")
--     if nil == world then return end

--     local camelRoadNode = world:call("getCamelRoadNode")
--     if camelRoadNode then
--         camelRoadNode:removeAllChildren()

--         local path = self.path
--         local count = #self.station
--         local points = {}
--         while #points < count do
--             if self.station[path] then
--                 table.insert(points, self.station[path].point)
--             end

--             path = path + 1
--             if path > count then path = 1 end
--         end

--         local roadCount = #points - 1
--         for index = 1,roadCount do
--             local sp = atoi(points[index])
--             local dp = atoi(points[index + 1])
--             local sPoint = WorldController:call("getPointByIndex", sp)
--             local dPoint = WorldController:call("getPointByIndex", dp)
--             local src = WorldController:call("getViewPointByTilePoint", sPoint)
--             local dst = WorldController:call("getViewPointByTilePoint", dPoint)

--             local road = CCLineBatchedSprite:call("createForLua", "camel64.png", src, dst, 64, 70)
--             road:setColor(cc.c3b(255, 127, 0))
--             camelRoadNode:addChild(road)
--         end
--     end
-- end

function SBFMController:getStationPoint(which)
    if self.station[which] then
        return atoi(self.station[which].point)
    end
end


function SBFMController:notifyChatShare(uuid, shareKey, dialogId, data)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("106204"))
        return
    end

    local uid = playerInfo:getProperty("uid")
    local lastShareTime = cc.UserDefault:getInstance():getIntegerForKey(shareKey .. uid, 0)
    
    local cdTime = 0
    local overTimeTip = "41576176"
    local bubbleImageName = ""
    local title = ""
    if shareKey == "CommercialChatPray" then
        overTimeTip = "41576176"
        title = "41576238"
        bubbleImageName = "ecgnc_background_chat_bubble_business_travel_blessing"
        cdTime = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","data_config","commercial","k2"))
    elseif shareKey == "CommercialChatHelp" then
        overTimeTip = "41576177"
        title = "41576239"
        bubbleImageName = "ecgnc_background_chat_bubble_business_travel_attacked"
        cdTime = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","data_config","commercial","k3"))
    end
    
    local now = getTimeStamp()
    if lastShareTime > 0 and now - lastShareTime < cdTime then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(overTimeTip))
        return
    end
    
    local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    
    local param = 
    {
        key = shareKey,
        uid = mineUid,
        uuid = uuid,
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)

    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = dialogId,
        post = 41,
        extra = 
        {
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 1,
            recordClickStatu = 0,
            bubbleImageName = bubbleImageName,
            -- clickedBubbleImageName = clickedBubbleImageName,
            titleInfo = 
            {
                content = title,
                contentType = "2",
            },
            contentInfo = 
            {
                contentType = 2,
                textColor = "#b5602d",
                -- clickedTextColor = "#949494",
                clickInfo =
                {
                    jumpType = 1,
                    param = paramStr,
                },
                replaceWords = 
                {
                    {
                        content = data,
                        contentType = 1,
                    }
                }
            }
        }
    }

    local duration = 5 * 60
    if shareKey == "CommercialChatHelp" then
        tData["extra"]["endTimeInfo"] = {
            endTime = getTimeStamp() + duration,      --到期时间
            textColor = "#cacaca",  --时间的显示颜色
        }
    end

    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)

    if shareKey == "CommercialChatPray" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576123"))
    elseif shareKey == "CommercialChatHelp" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576124"))
    end

    cc.UserDefault:getInstance():setIntegerForKey(shareKey .. uid, now)
    CCUserDefault:sharedUserDefault():flush()
end

--老版聊天消息回调
function SBFMController:touchShareMsg(shareKey, param)
    if shareKey and param then
        local solts = string.split(param, ";")
        local uid = solts[1]
        local uuid = solts[2]
        if uid and uuid then
            local playerInfo = GlobalData:call("getPlayerInfo")
            local mineUid = playerInfo:getProperty("uid")
            if isCrossServerNow() then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
            else
                if shareKey == "CommercialChatPray" then
                    if mineUid ~= uid then
                        self:prayCamel(uuid)
                    else
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576236"))
                    end
                elseif shareKey == "CommercialChatHelp" then
                    self:jumpCamel(uuid)
                end
            end
        end
    end
end

--2019新版聊天消息回调
function SBFMController:handleClickMessage(pData)
    local shareKey = pData.key
    local uid = pData.uid
    local uuid = pData.uuid 
    if shareKey and uid and uuid then
        local playerInfo = GlobalData:call("getPlayerInfo")
        local mineUid = playerInfo:getProperty("uid")
        local playerInfo = GlobalData:call("getPlayerInfo")
        local mineUid = playerInfo:getProperty("uid")
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            if shareKey == "CommercialChatPray" then
                if mineUid ~= uid then
                    self:prayCamel(uuid)
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576236"))
                end
            elseif shareKey == "CommercialChatHelp" then
                self:jumpCamel(uuid)
            end
        end
    end
end

function SBFMController:getIconConfig()
    return { iconName = "game.commercialDarts.CommercialSpeIcon", iconType = 2, order = 0, alone = 1 }
end

function SBFMController:getSpeEndTime()
    return atoi(self.speEndTime)
end

function SBFMController:checkSpeIcon()
    local now = getTimeStamp()

    self.speStartTime = 0
    self.speEndTime = 0

    if self.speAct then
        local startTime1 = atoi(self.speAct.startTime1) / 1000
        local endTime1 = atoi(self.speAct.endTime1) / 1000
        local startTime2 = atoi(self.speAct.startTime2) / 1000
        local endTime2 = atoi(self.speAct.endTime2) / 1000
        if now < startTime1
            or (startTime1 <= now and now < (endTime1 - 2)) then
            self.speStartTime = startTime1
            self.speEndTime = endTime1
        elseif now < startTime2
            or (startTime2 <= now and now < (endTime2 - 2)) then
            self.speStartTime = startTime2
            self.speEndTime = endTime2
        end
    end

    if self.speStartTime == 0 or self.speEndTime == 0 then return end
    local function notify()
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
    end
    if self.speStartTime <= now and now < self.speEndTime then
        notify()
    elseif now < self.speStartTime then
        DataController.TimeEventController:addTimeListener({
            key = "commercialIconTime",
            time = self.speStartTime,
            _callBack = notify,
        })
    else
        self:tryDestroyIcon()
    end
end

function SBFMController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
    self:checkSpeIcon()
end

----引导----
function SBFMController:showPopView(page)
    local cityLevel = FunBuildController:call("getMainCityLv")
    if FunOpenController:isShowAndDef("fun_caravanEvent", FunBuildController:call("getMainCityLv") < self.openLevel) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576120"))--41576120=城堡等级不足16级，无法参与传奇商旅活动
        return
    end

    if DynamicResourceController2:call("checkDynamicResource", "commercial_face") == false then
        DynamicResourceController2:call("bringFront", "commercial_face")
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))--E100091=领主大人，资源下载中，请稍后尝试操作。
        return
    end

    page = page or 1
    local cView = Drequire("game.commercialDarts.CommercialView"):create(page)
    PopupViewController:addPopupInView(cView)
end

function SBFMController:showRankView()
    local rView = Drequire("game.commercialDarts.rank.CommercialRankView"):create()
    PopupViewController:addPopupInView(rView)
end

function SBFMController:canCloseAllView()
    local curView = PopupViewController:call("getCurrentPopupView")
    if curView and curView.__cname then
        if curView.__cname == "TroopInfoView" then
            return true
        end
    end

    if PopupViewController:call("getCurrViewCount") > 0 then 
        return false 
    end 

    return true
end

function SBFMController:checkGuideLockRes()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local isLocked = playerInfo:getProperty("AccountLocked")
    if isLocked == 1 then return false end
    if DynamicResourceController2:call("checkDynamicResource", "commercial_face") == false then return false end
    return self:canCloseAllView()
end

--入口引导
function SBFMController:checkGuide()
    local function start()
        self:startGuide()
    end
    DataController.TimeEventController:addTimeListener({
        key = "commercialStartGuide",
        time = getTimeStamp() + 3,
        _callBack = start,
    })
end

function SBFMController:startGuide()
    if self:checkGuideLockRes() == false then return end
    if isCrossServerNow() then return end
    if FunBuildController:call("getMainCityLv") < self.openLevel then return end
    if self:isActivityOpen() == false then return end
    if not FunBuildController:call("IsHaveRecordeByKey", "commercial_start") then 
        if SceneController:call("getCurrentSceneId") ~= SCENE_ID_MAIN then 
            SceneController:call("gotoScene", SCENE_ID_MAIN)
        end

        PopupViewController:call("removeAllPopupView")
    end
end

--提示继续押镖
function SBFMController:noticeContinue()
    if self:checkGuideLockRes() == false then return end

    PopupViewController:call("removeAllPopupView")

    if not FunBuildController:call("IsHaveRecordeByKey", "commercial_refresh") then
        self:showPopView(1)
    else
        utils.runOnGLThread(function() 
            require("game.CommonPopup.LuaNpcTalkView")
            local view = LuaNpcTalkView.create({getLang("52661367")})
            if view == nil then
                return
            end
            local callback = function( ) self:showPopView() end
            view:setButtonCallBack(callback)
            view:setButtonTitle(getLang("9400546"))
            PopupViewController:addPopupView(view)
        end)
    end
end

function SBFMController:startEscort(data)
    if data.configId then
        local tip = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_big_bodyguard_level",  data.configId, "tip")
        local bonus = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_big_bodyguard_level",  data.configId, "extra_bonus")
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tip, tostring(atoi(bonus) * 100)))
    end

    if self:checkGuideLockRes() == false then return end
    if not FunBuildController:call("IsHaveRecordeByKey", "commercial_startEscort") then
        PopupViewController:call("removeAllPopupView")

        self:showPopView(1)
        FunBuildController:call("SendRecordeToServer", "commercial_startEscort")
    end
end

function SBFMController:jumpGuide()
    if self:checkGuideLockRes() == false then return end
    if not FunBuildController:call("IsHaveRecordeByKey", "commercial_jump") then
        FunBuildController:call("SendRecordeToServer", "commercial_jump")
    end
end





function SBFMController:purge()
    self:unSchedule()
    self.marchInfos = {}

    unregisterScriptObserver(self, "SBFM_COMMERCIAL_RECEIVE")
    unregisterScriptObserver(self, "SBFM_COMMERCIAL_ATTACK")
    unregisterScriptObserver(self, "SBFM_COMMERCIAL_ASSIST")
      unregisterScriptObserver(self, "SBFM_COMMERCIAL_ASSIST")
 --   unregisterScriptObserver(self, "SBFM_AddAggregationQueue")
    gNotifierCenter:ignore("SBFM_AddAggregationQueue", self.updateAggregationQueues, self)
     gNotifierCenter:ignore("SBFM_DeleteAggregationQueue", self.deleteAggregationQueues, self)
    _SBFEInstance = nil
end

return SBFMController
