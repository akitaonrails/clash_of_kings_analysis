--2023 春节主题页  BP
local SpringFestival2023BPCtl = class("SpringFestival2023BPCtl")
local _SpringFestival2023BPCtlInstance = nil
function SpringFestival2023BPCtl.getInstance()
    if not _SpringFestival2023BPCtlInstance then
        _SpringFestival2023BPCtlInstance = SpringFestival2023BPCtl.new()
    end
    return _SpringFestival2023BPCtlInstance
end
function SpringFestival2023BPCtl:ctor()
    self.activityId = "57714"
    self.score = 0
    self.rewardState = {}
    self.maxLv = 0
    self.isGiftBuyT = {}
    self.maxLoopLv = 0
end
function SpringFestival2023BPCtl:reqUIData()
    utils.requestServer( 'new_bp.getData2', 
    {{"activityId",CCString:create(self.activityId)}}, nil, function ( tbl )
        --dump(tbl," SpringFestival2023BPCtl:reqUIData---")
        if tbl.score then
            --当前积分
            self.score = tonumber(tbl.score)
        end
        if tbl.arrays then
            --经验奖励的array
            for i,v in ipairs(tbl.arrays) do
                self.rewardState[v.level] = {}
                if v.receive ~= "" then
                    local temp = string.split(v.receive,",")
                    for j,index in ipairs(temp) do
                        self.rewardState[v.level][tonumber(index) + 1] = true
                    end
                end
            end
        end
        gNotifierCenter:trigger("msg_SpringFestival2023BP_refresh")
    end ,nil) 
    self:reqUIData1()
end
function SpringFestival2023BPCtl:reqUIData1()
      utils.requestServer( 'new_bp.getData', 
    {{"activityId",CCString:create( self.activityId)}}, nil, function ( tbl )
        dump(tbl," SpringFestival2023BPCtl:reqUIData1---",10)
        if tbl.groupId then
            local temp = tbl.groupId["1"]
            for i,v in ipairs(temp) do
                for k,v1 in pairs(v) do
                    self.isGiftBuyT[k] = true 
                end
            end
        end
        gNotifierCenter:trigger("msg_SpringFestival2023BP_refresh")
    end ,nil) 
end

function SpringFestival2023BPCtl:getRewardState(level,index)
    level = tostring(level)
    if  self.rewardState[level] == nil then
        return false
    end
    if self.rewardState[level][index] == nil then
        return false
    end
    return self.rewardState[level][index]
end
--领奖
function SpringFestival2023BPCtl:reqTaskReward(level)
    utils.requestServer( 'new_bp.batchFetchAward', 
    {{"activityId",CCString:create( self.activityId)},{"level",CCInteger:create(level)}}, nil, function ( tbl )
        dump(tbl," SpringFestival2023BPCtl:reqTaskReward---",10)
         --更新奖励状态
          -- 此处最多会有三个奖励，客户端进行合并
          local total = {}
          local mult = 1
          if tbl.mult then 
            mult = tonumber(tbl.mult) 
          end
          local function merge(rewardArray,index)
              if rewardArray then
                  for _, rwd in ipairs(rewardArray) do
                    if rwd and rwd.value and rwd.value.rewardAdd then
                        local fixValue = tonumber(rwd.value.rewardAdd)*mult
                        rwd.value.rewardAdd = tostring(fixValue)
                    end
                    table.insert(total, rwd)
                  end
                  level = tostring(level)
                  if not self.rewardState[level] then
                      self.rewardState[level] = {}
                  end
                  self.rewardState[level][index] = true
              end
            end
          merge(tbl.rewardArray1,1)
          merge(tbl.rewardArray2,2)
          merge(tbl.rewardArray3,3)
          if table.getn(total) > 0 then createTableFlyReward(total) end

          
          gNotifierCenter:trigger("msg_SpringFestival2023BP_refresh")
    end ,nil) 
end 

-- 一键领取
function SpringFestival2023BPCtl:reqTasksAllReward(taskIds)
    
    local params = {
        {'taskIds', CCString:create(taskIds)},
        {"activityId",CCString:create(self.activityId)}
    }
    utils.requestServer("bpCommon.onKeyReceive", params, nil, function ( tbl )
        -- 此处最多会有三个奖励，客户端进行合并
        local total = {}
        local function merge(rewardArray,idx)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    table.insert(total, rwd)
                end
                local temp = string.split(taskIds,";")
                for j,index in ipairs(temp) do
                    if not self.rewardState[index] then
                        self.rewardState[index] = {}
                    end
                    self.rewardState[index][idx] = true
                end
            end
        end
      
        merge(tbl.rewardArray1,1)
        merge(tbl.rewardArray2,2)
        merge(tbl.rewardArray3,3)
        if table.getn(total) > 0 then createTableFlyReward(total) end
        gNotifierCenter:trigger("msg_SpringFestival2023BP_refresh")
        
	end )

end
--bp任务表
function SpringFestival2023BPCtl:getBPLevelConfigs()
    if table.isNilOrEmpty(self.bpLevelConfig)  then
        self.bpLevelConfig = {}
        local xmlData = luaXmlController:getGroupByKey("spring_festival_level_reward")
        local loopLvConfig = {}
        for k,v in pairs(xmlData) do
            if v.activityId ==  self.activityId then
                local temp = string.split(v.level,"-")
                local level = tonumber(temp[1])
                if  level > 0 then
                    if #temp > 1 then
                        v.isLoop = true
                        table.insert( loopLvConfig,v)
                        if tonumber(temp[2]) > self.maxLoopLv then
                            self.maxLoopLv = tonumber(temp[2])
                        end

                    else
                        self.bpLevelConfig[level]= v
                        if level > self.maxLv then
                            self.maxLv = level
                        end
                    end
                   
                end
               
            end
        end
        for i,v in ipairs(loopLvConfig) do
            table.insert(self.bpLevelConfig,v)
        end
       
    end
    return self.bpLevelConfig or {}
end
--循环等级之前的最大等级
function SpringFestival2023BPCtl:getMaxLv()
    return self.maxLv
end
function SpringFestival2023BPCtl:getMaxLoopLv()
    return self.maxLoopLv
end
function SpringFestival2023BPCtl:getGiftIds()
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "para1")  
    local temp = string.split(para1,"|")
    return temp
end
function SpringFestival2023BPCtl:isGiftBuy(id)
    if self.isGiftBuyT[id] then
        return true
    end
    return false
end
--有可领奖的但是没领 显示小红点
function SpringFestival2023BPCtl:getRedVisible()
    local levelData = self:getBPLevelConfigs()
    local curLevel = self:getCurLevelData()
    local giftIds = self:getGiftIds()
    for i,v in ipairs(levelData) do
        if curLevel < i then
            break
        end
        local rewardLv =  not v.isLoop and i or curLevel
        for j=1,3 do
            -- 三挡奖励
            local isCanReward = true
            if j > 1 then
                local giftId = giftIds[j-1]
                isCanReward = isCanReward  and self:isGiftBuy(giftId)
            end
            local rewardState = self:getRewardState(rewardLv,j)
            if isCanReward and rewardState == false then
                return true
            end

        end 
    end
    return false
end
function SpringFestival2023BPCtl:getCurLevelData()
    local curLevel = 0
    local curExp = 0
    local maxExp = 0
    for i,v in ipairs(self.bpLevelConfig) do
        local lastLvConfig =  self.bpLevelConfig[i-1]
        if not v.isLoop then
            if self.score < tonumber(v.exp) then
                curLevel = tonumber(v.level)-1
                maxExp = tonumber(v.exp) - tonumber(lastLvConfig and lastLvConfig.exp or 0)
                curExp = self.score - (lastLvConfig and tonumber(lastLvConfig.exp ) or 0)
                break
            end
        else
            --循环奖励
            local lastLvscore = lastLvConfig.exp
            local addLv = math.floor((self.score - lastLvscore)/tonumber(v.exp))
            curLevel = addLv + (i-1)
            maxExp =  tonumber(v.exp)
            curExp = self.score - addLv * tonumber(v.exp)- lastLvscore
        end
       
        
    end
    curLevel = math.min(curLevel,self:getMaxLoopLv())
    self.curLevel = curLevel
    return curLevel,curExp,maxExp
end

function SpringFestival2023BPCtl:getUnLockInfoByGroup(giftIds)
      -- 获取奖励解锁信息
      local ret = {}
      for i = 1, 2 do
          local info = {}
          info.groupId = 1
          info.activityId = self.activityId
          info.id = giftIds[i]
          info.buy = self:isGiftBuy(giftIds[i])
          --exchange
          local exchange = LiBaoController.getInstance():getGoldExchangeItemById(info.id)
          info.exchange = exchange
          table.insert(ret, info)
      end
      return ret

end

function SpringFestival2023BPCtl:isOpen( ... )
    if isCrossServerNow() then return end
    if not isFunOpenByKey("the_spring_festival_bp") then
        return
    end
    return ActivityController.getInstance():isActivityOpenWithTime( self.activityId)
   
end

function SpringFestival2023BPCtl:getActName()
    local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "name")  )
    return name
end
function SpringFestival2023BPCtl:getActDesc()
    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc_info")  )
    return desc
end
function SpringFestival2023BPCtl:showPopView()
    local view = Drequire("game.SpringFestival2023.SpringFestival2023BPView"):create()
    PopupViewController:addPopupInView(view)
    LogController:postEventLog("BI_THEMEPAGE_BP",{actId = self.activityId})
end

function SpringFestival2023BPCtl:purge()
    _SpringFestival2023BPCtlInstance = nil
end

return SpringFestival2023BPCtl
