--宠物训练控制类
local NCPetTrainningCtl = class("NCPetTrainningCtl")



local _NCPetTranningInstance = nil

function NCPetTrainningCtl.getInstance()
    if  _NCPetTranningInstance == nil then
        _NCPetTranningInstance = NCPetTrainningCtl.new()
    end

    return _NCPetTranningInstance
end
 PET_SOLT_STATE = {
    LOCK=1,
    FREE=2,
    TRAINING=3
}

function NCPetTrainningCtl:ctor()
     self.petCtl = NCPetController:getInstance()
     self.petModel = self.petCtl:getPetModel()
     self.configModel = self.petCtl:getConfigModel()
     self.slotData = {}--槽位数据
     
     self:initConfig()
     
end
function NCPetTrainningCtl:initConfig()
    self.qipaoConfig ={}
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "night_pet_trainning", "k1")
    --k1 ="5"
    self.qipaoConfig[1] = tonumber(k1)
    local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "night_pet_trainning", "k2")
    -- k2 = "0,0.01|230041,30;230041,30;230041,10"
    local temp = string.splitNSep(k2,"|")
    local data = {}
    local time = string.split(temp[1],",")
    data.startRatio = tonumber(time[1])
    data.endRatio = tonumber(time[2])
    local reward = string.split(temp[2],";")

    data.rewardConfig = {}
   for i,v in ipairs(reward) do
       local temp1 = string.split(v,",")
       local item = {rewardId = temp1[1],rate = tonumber(temp1[2])}
       table.insert( data.rewardConfig,item)
   end
   self.qipaoConfig[2]= data
end
function NCPetTrainningCtl:purge()
    _NCPetTranningInstance = nil
end
--主界面信息
function NCPetTrainningCtl:reqData()
    utils.requestServer( 'nightPetSlot.getSlotData', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end

function NCPetTrainningCtl:parseData(tbl)
    dump(tbl,"NCPetTrainningCtl:parseData------",10)
   if  tbl.slotData  then
      
       self.slotData = {}
      
       for i,v in ipairs(tbl.slotData) do
            self.slotData[tonumber(v.slotId)] = {}
            local info = {
                state =   tonumber(v.state or PET_SOLT_STATE.LOCK),
                slotId = tonumber(v.slotId),
                exp = tonumber(v.exp or 0),
                time = tonumber(v.times),
                }
            if info.state == PET_SOLT_STATE.LOCK then
                info.unlockCondition = v.unlockCondition
                info.unlockDialog = v.unlockDialog
                info.unlockParam = string.split(v.unlockParam,";")
            elseif info.state == PET_SOLT_STATE.TRAINING then
                info.isQipaoReward = v.isQipaoReward == "1"
                info.petId = v.petId
                info.startTime = tonumber(v.startTime or 0)/1000
                self:updatePetisTrain(v.petId,"1")
            end
            self.slotData[tonumber(v.slotId)] = info
        end
       
   end
    CCSafeNotificationCenter:postNotification("NCPetTranning_refresh")
    local buildingKey = "8880001"
    CCSafeNotificationCenter:postNotification("NCFunBuildBtn_redP_refresh",CCString:create(buildingKey))
end


--领气泡奖励
function NCPetTrainningCtl:reqQipaoReward(slotId,rewardId,callback)
    utils.requestServer( 'nightPetSlot.getQipaoReward', 
    {{"slotId",CCInteger:create(slotId)},{"rewardId",CCString:create(rewardId)}}, nil, function ( tbl )
        if callback then
            callback(tbl)
        end
   end ,nil)
end
--完成训练
function NCPetTrainningCtl:reqFinish(slotId)
    utils.requestServer( 'nightPetSlot.finishTrain', 
            {{"slotId",CCInteger:create(slotId)}}, nil, function ( tbl )
                if self.slotData[slotId]then
                    self.slotData[slotId].state =PET_SOLT_STATE.FREE
                    self:updatePetisTrain(self.slotData[slotId].petId,"0")
                    self.petModel:parseFinishTrain(tbl)
                 end
                CCSafeNotificationCenter:postNotification("NCPetTranning_refresh",CCInteger:create(slotId))
           end ,nil)
end

--训练宠物
function NCPetTrainningCtl:reqTranningPet(slotId,petId)
    utils.requestServer( 'nightPetSlot.startTrain', 
            {{"petId",CCString:create(petId)},{"slotId",CCInteger:create(slotId)}}, nil, function ( tbl )
                if self.slotData[slotId]then
                    local info = self.slotData[slotId]
                    info.state = PET_SOLT_STATE.TRAINING
                    info.isQipaoReward = false
                    info.petId = petId
                    info.startTime = tonumber(tbl.petSlot.startTime or 0)/1000
                    info.exp = tonumber(tbl.petSlot.exp)
                    self:updatePetisTrain(petId,"1")
                   
                end
               
                CCSafeNotificationCenter:postNotification("NCPetTranning_refresh",CCInteger:create(slotId))
            end ,nil)
end
--停止训练
function NCPetTrainningCtl:reqStopTranning(slotId)
    utils.requestServer( 'nightPetSlot.cancelTrain', 
            {{"slotId",CCInteger:create(slotId)}}, nil, function ( tbl )
                dump(tbl,"NCPetTrainningCtl:reqStopTranning------",10)
                if self.slotData[slotId]then
                    self.slotData[slotId].state =PET_SOLT_STATE.FREE
                    self:updatePetisTrain(self.slotData[slotId].petId,"0")
                   
                    CCSafeNotificationCenter:postNotification("NCPetTranning_refresh",CCInteger:create(slotId))
                end

              
            end ,nil)
end

--解锁槽位
function NCPetTrainningCtl:reqUnlockSlot(slotId)
    utils.requestServer( 'nightPetSlot.unlockSlot', 
            {{"slotId",CCInteger:create(slotId)}}, nil, function ( tbl )
                if self.slotData[slotId]then
                    self.slotData[slotId].state =PET_SOLT_STATE.FREE
                   
                end
                CCSafeNotificationCenter:postNotification("NCPetTranning_refresh")
            end ,nil)
end
function NCPetTrainningCtl:updatePetisTrain(petId,state)
    local petinfo = self.petModel:getPetObjById(petId)
    if petinfo then
        petinfo.train = state
    end
end
function  NCPetTrainningCtl:getRandomQipaoRewardId()
    local config = self.qipaoConfig[2].rewardConfig
    if table.isNilOrEmpty(config) then
       return 
    end
    local sum = 0
    for k,v in pairs(config) do
        sum = v.rate + sum
    end
   
    local num = math.random(1,sum)
    local temp = 0
    for k,v in pairs(config) do
      
        local endNum = v.rate + temp
        local startNum = temp
        temp = endNum
        if num > startNum and num <= endNum then
            return v
        end
    end
end

----------已获得宠物---------------------
function NCPetTrainningCtl:getOwnedPetList()
    local ownPetData = self.petModel:getPetData()
    local maxPetList = {}
    local otherPetList = {}
    local list = {}
    for k,v in pairs(ownPetData) do
        if self:isMaXLV(k) then
           --达到最大等级
           table.insert(maxPetList,v)
        else
            table.insert(otherPetList,v)
        end
    end
    self:petListSort(maxPetList)
    self:petListSort(otherPetList)
    --装配列表数据
    local index = 0
    local function insertData(parentList,data)
          
          for i,v in ipairs(data) do
              if (i-1)%4 == 0 then
                 index = index + 1
              end
              if not parentList[index] then
                 parentList[index] = {}
              end
              table.insert(parentList[index],{petId = v.baseId})
          end
    end
    local function insertTitle(parentList,data)
         index = index + 1
         parentList[index] = data
       
    end
    insertData(list,otherPetList)
    insertTitle(list,{title = getLang("52027127")})
    insertData(list,maxPetList)
    if #list > 1 then
        list[1][1].isSelect = true
    end
    
    return list
end
--已拥有宠物列表排序
function NCPetTrainningCtl:petListSort(data)
    if table.isNilOrEmpty(data) then return end

    table.sort(data,function(a,b)
          local stateA = a.train == "1" and 1 or 0
          local stateB = b.train == "1" and 1 or 0
          local levelA = tonumber(a.level)
          local levelB = tonumber(b.level)
          local stageA = tonumber(a.stage)
          local stageB = tonumber(b.stage)
          local rarityA = tonumber(a.baseConfig and a.baseConfig.value or 1)
          local rarityB = tonumber(b.baseConfig and b.baseConfig.value or 1)
          local idA = tonumber(a.baseId)
          local idB = tonumber(b.baseId)
          if stateA~= stateB then
              return stateA < stateB
          elseif levelA ~= levelB then
              return levelA > levelB
           elseif stageA ~= stageB then
              return stageA > stageB
           elseif rarityA ~= rarityB then
             return rarityA > rarityB
           else
             return idA < idB
           end
    end)

end
function NCPetTrainningCtl:getCanTrainningPet()
    local ownPetData = self.petModel:getPetData()
    local list = {}
    for k,v in pairs(ownPetData) do
       if not self:isMaXLV(k) and v.train == "0" then
          table.insert(list,v)
       end
    end
    return list
end
--当前阶段的最大等级
function NCPetTrainningCtl:isMaXLV(id)
    if id == nil or id == "" then
        return false
    end
    local petObj = self.petModel:getPetObjById(id)
    local stageConfig =  self.configModel:getNightPetStageExpConfigByStage(petObj.stage)
    local level = tonumber(petObj.level)
    local maxLevel = tonumber(stageConfig.unlock_level)
    return level >= maxLevel
end
--增加的经验能达到多少级
function NCPetTrainningCtl:getUpToLevel(id,addExp)
    if id == nil or id == "" then
        return 0
    end
    local petObj = self.petModel:getPetObjById(id)
    local stageConfig =  self.configModel:getNightPetStageExpConfigByStage(petObj.stage)
    local maxLevel = tonumber(stageConfig.unlock_level)

    local expInfo = self.petModel:getPetUpgradeInfo(petObj)
    local curLv = tonumber(petObj.level)
   
    local finalExp = expInfo.cur + addExp
    local curExp = expInfo.cur
  
    while finalExp > 0 and curLv < maxLevel do
        
         local expConfig = self.configModel:getNightPetExpConfigByLevel(curLv)
         local rarity = petObj.baseConfig.value
         local need = expConfig['exp'..rarity] 
         finalExp = finalExp - need
         if finalExp>= 0 then
            curLv = math.min(curLv + 1,maxLevel)
           
         end
        
    end
    return  curLv
end
--小红点
function NCPetTrainningCtl:getRedCnt()
    local redpoint = 0
    if table.isNilOrEmpty(self.slotData)   then
        self:reqData()
        return redpoint
    end
   
    for i,v in ipairs(self.slotData) do
        if v.state == PET_SOLT_STATE.FREE or (v.state == PET_SOLT_STATE.TRAINING and  getTimeStamp() >= (v.startTime  + v.time) )then
            redpoint = redpoint + 1
        end
    end
    return redpoint 
end
--活动是否开启
function NCPetTrainningCtl:isOpen()
   -- if isCrossServerNow() then return false end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("night_pet_training") == false then return false end
    return true
end

function NCPetTrainningCtl:showPopView()
    if self:isOpen() then
        local view = Drequire('game.NightCity.nightPet.NCPetTrainning.NCPetTrainningView'):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
   
end



return NCPetTrainningCtl
