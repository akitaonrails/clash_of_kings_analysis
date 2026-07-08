
--码头航海贸易 控制类
local NewNavigationCtl = class('NewNavigationCtl')

local _instance = nil
function NewNavigationCtl:getInstance()
    if not _instance then
        _instance = NewNavigationCtl.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewNavigationCtl:purge()
    _instance = nil
end

function NewNavigationCtl:ctor()
   self.data = {}
   self.SHIPSTATE = {
    LOCK = 0,--没解锁
    FREE = 1,--空闲中
    TRADE = 2,--贸易中
    REWARD = 3,--可领奖
    }
    self.rewardList = {}
    self.rewardMap = {}
    self.isViewDubble = false
    self.rewardDubble = false 
    CCLoadSprite:call("loadDynamicResourceByName", "SeaTrade_face")
end
function NewNavigationCtl:getData()
    return  self.data
end



function NewNavigationCtl:getSpeedUpGold(times)
    -- 菜品表
    if not self.speedUpConfig then
         self.speedUpConfig = {}
        local xmlData = luaXmlController:getGroupByKey('luaxml_new_navigation_speed_consume')

        for k,v in pairs(xmlData) do
            self.speedUpConfig[tonumber(v.times)] = tonumber(v.gold)
        end
    end
    return self.speedUpConfig[times] or 0
end


--船只配置表
function NewNavigationCtl:getShipConfig(configId)
    if not self.shipConfig then
       self.shipConfig = {}
    end
    if  self.shipConfig[configId] then
        return self.shipConfig[configId] 
    end
    self.shipConfig = luaXmlController:getGroupByKey('luaxml_new_navigation_boat')
    
    return self.shipConfig[configId] 
end

function NewNavigationCtl:getRewardConfig()
     if not self.rewardConfig then
       self.rewardConfig = {}
       local config  = luaXmlController:getGroupByKey('luaxml_new_navigation_reward')

       for k,v in pairs(config) do
           local itemIdArr = string.split(v.itemIds,"|")
           local itemTypeArr = string.split(v.itemTypes,"|")
           local itemCountArr = string.split(v.nums,"|")
           local itemConsumeArr = string.split(v.consume,"|")
           local item = {}
           for i,itemId in ipairs(itemIdArr) do
              item.itemId = itemIdArr[i]
              item.itemType = itemTypeArr[i]
              item.itemCount = itemCountArr[i]
              item.itemCostTime = itemConsumeArr[i]
              item.level = v.level
              item.type = v.type
              item.configId = v.id
              if not self.rewardConfig[tostring(item.type)] then 
                self.rewardConfig[tostring(item.type)] = {}
              end 
            
              if  not self.rewardConfig[tostring(item.type)][tostring(item.level)] then
                self.rewardConfig[tostring(item.type)][tostring(item.level)] = {}
              end 

              table.insert(self.rewardConfig[tostring(item.type)][tostring(item.level)],item)
               --self.rewardConfig[tostring(item.type)][tostring(item.level)] = item
           end
          
       end
    end
    
    for k,v in pairs(self.rewardConfig) do 
        for m,n in pairs(v) do 
            table.sort(n, function(a, b)
                return (tonumber(a.configId) or 0) < (tonumber(b.configId) or 0)
            end)
        end 
    end 
    return self.rewardConfig
end 


function NewNavigationCtl:getRewardListByType(type)
    if not self.rewardList[tostring(type)] then
        self.rewardList[tostring(type)] = {}
        local itemIdArr = self:getRewardConfig()[tostring(type)]

        if  itemIdArr then 
            for k,v in pairs(itemIdArr) do
                for _,value in pairs(v) do
                    self.rewardList[tostring(type)][#self.rewardList[tostring(type)] + 1] = value
                end 
            end 
        end 
        
        table.sort(self.rewardList[tostring(type)], function(a, b)
            return (tonumber(a.level) or 0) < (tonumber(b.level) or 0)
        end)
    end
    return self.rewardList[tostring(type)]
end 


function NewNavigationCtl:getRewardMapByType(type)
    if not self.rewardMap[tostring(type)] then
        self.rewardMap[tostring(type)] = {}
        local itemIdArr = self:getRewardConfig()[tostring(type)]

        if  itemIdArr then 
            for k,v in pairs(itemIdArr) do
                for _,value in pairs(v) do
                    self.rewardMap[tostring(type)][value.itemId] = value
                end 
            end 
        end 
    end
    return self.rewardMap[tostring(type)]
end 

function NewNavigationCtl:getRewardList(shipInfo)
    local config = self:getShipConfig(shipInfo.configId)
    local arr = config.itemArr
    for i,v in ipairs(arr) do
        v.isSelect = shipInfo.itemId == v.itemId
    end
    return arr
end
--获得已解锁的船只
function NewNavigationCtl:getUnlockNum()
    local unclockNum = 0
    for i,v in ipairs(self.data.ships) do
        if v.state ~= self.SHIPSTATE.LOCK then
            unclockNum = unclockNum  + 1
        end
    end
    return  unclockNum
end

function NewNavigationCtl:getIsViewDubble()

    return self.isViewDubble
end 

function NewNavigationCtl:getIsViewRerwardDubble()

    return self.rewardDubble
end 
----------- 消息处理 -------------
function NewNavigationCtl:reqData()
    -- 主界面
    local params = nil 
    utils.requestServer('newBoat.data', params, nil, function ( tbl )

         self.data = tbl
           self.isViewDubble = false
           self.rewardDubble = false 
      --   if not self.isViewDubble then 
             for k,v in pairs(self.data.ships) do  --有可用船只 
                if  v.type ~= "0" and tonumber(v.state)  ==  self.SHIPSTATE.FREE then 
                    self.isViewDubble = true 
                   
                end 

                  if  v.type ~= "0" and tonumber(v.state)  ==  self.SHIPSTATE.REWARD then 
                    self.rewardDubble = true 
                   
                end 
             end 
       --  end 
         
         table.sort(self.data.ships, function(a, b)
            
            local a1 = self:getShipConfig(a.configId).order
            local b1 = self:getShipConfig(b.configId).order
            return (tonumber(a1) or 0) < (tonumber(b1) or 0)
        end)
        --  self:getRewardListByType(1)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
    end )
end 

function NewNavigationCtl:reqSelect(uuid,itemId,rewardConfigId,index)
    -- 选择奖励
    local params = {
                    {"uuid", CCString:create(uuid)}, 
                    {"itemId", CCString:create(itemId)},
                    {"rewardConfigId", CCString:create(rewardConfigId)}
                    }
    utils.requestServer('newBoat.select', params, nil, function ( tbl )
        self:updateShip(tbl,index)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function NewNavigationCtl:reqSendShip(uuid,index)
    -- 派船出去
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('newBoat.sendShip', params, nil, function ( tbl )
         self:updateShip(tbl,index)
         self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function NewNavigationCtl:reqRecallShip(uuid,index)
    -- 召回船只
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('newBoat.recallShip', params, nil, function ( tbl )
         self:updateShip(tbl,index)
         self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function NewNavigationCtl:reqSpeedUp(uuid,index)
    -- 加速船只
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('newBoat.speedUp', params, nil, function ( tbl )
        self:updateShip(tbl,index)
        if tbl.speedTimes then
            self.data.speedTimes = tbl.speedTimes
        end
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
	end )
end

function NewNavigationCtl:reqShipReward(uuid,index)
    -- 领取奖励
    local params = {{"uuid", CCString:create(uuid)}}
    utils.requestServer('newBoat.shipReward', params, nil, function ( tbl )
        self:updateShip(tbl,index)
        local rewardArray = {}
        self:mergeReward(tbl,rewardArray)
        createTableFlyReward(rewardArray)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
    end )
end
--一键派遣
function NewNavigationCtl:reqOneKeySend()
    utils.requestServer('newBoat.oneKeySendShip', {}, nil, function ( tbl )
         self:reqData()
	end )
end
--一键领取奖励
function NewNavigationCtl:reqOneKeyReward()
    utils.requestServer('newBoat.oneKeyShipReward', {}, nil, function ( tbl )
         self:reqData()
        local rewardArray = {}
        for i,v in ipairs(tbl.array) do
            self:mergeReward(v,rewardArray)
        end
        createTableFlyReward(rewardArray)
        self:getEvent('MSG_SEATRADE_REFRESH'):emit()
    end )
end
function NewNavigationCtl:updateShip(v,index)
    if v.ship then
       if self.data.ships[index] then
          self.data.ships[index] = v.ship
       end
    end
end
function NewNavigationCtl:mergeReward(v,rewardArray)
    local t = {}
    t.type = "7" -- R_GOODS
    t.value = {}
    t.value.rewardAdd = v.goodsObj.addNum 
    t.value.itemId = v.goodsObj.itemId
    t.value.uuid = v.goodsObj.uuid -- 使用型道具需要UUID
    local cnt = getToolCount(v.goodsObj.itemId)
    t.value.count = tostring(cnt)
    table.insert(rewardArray, t)
end

----------- 消息处理end ----------
function NewNavigationCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end
function NewNavigationCtl:isOpen( ... )
    --if DynamicResourceController2:call("checkDynamicResource", "SeaTrade_face") == false then return end
  --  if isFunOpenByKey("dock_trade") == false then return end
    return true
end
function NewNavigationCtl:showPopView(type)
    -- if  isCrossServerNow() then
    --     LuaController:flyHint("", "", getLang("610002"))
    --     return
    -- end
    self.isViewDubble = false 
    self.rewardDubble = false 
    local view = Drequire("game.NewNavigation.NewNavigationView"):create(type)
    PopupViewController:call("addPopupInView", view)
end

function NewNavigationCtl:getTimeRewadAdv()
    
end 

function NewNavigationCtl:getShipDataByType(type)
    if not self.data then
        return nil
    end
    if not self.data.ships then
        return nil
    end
    local t = {}
    for _, ship in pairs(self.data.ships) do
        if tostring(type) == ship.type then
            local rewardMap = self:getRewardListByType(type)
            for _, v in ipairs(rewardMap) do
                if v.itemId == ship.itemId then
                    t.costTime = v.itemCostTime
                end
            end
            t.ship = ship
            return t
        end
    end 
    return nil
end

return NewNavigationCtl