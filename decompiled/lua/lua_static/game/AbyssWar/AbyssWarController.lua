---- 异界传奇
AbyssWarController = class("AbyssWarController")
local _instance = nil



--里程碑底
local MilestoneBg = {
    [1] = "AbyssWar_daojudi_hong.png",
    [2] = "AbyssWar_daojudi_lv.png",
    [3] = "AbyssWar_daojudi_lan.png",
    [4] = "AbyssWar_daojudi_zi.png",
    [5] = "AbyssWar_daojudi_cheng.png",
    [6] = "AbyssWar_daojudi_jin.png"
}

function AbyssWarController:getInstance()
    if not _instance then
        _instance = AbyssWarController.new()
        _instance:init()
    end

    return _instance
end

function AbyssWarController:ctor()
 
    --监听消息
   
end
function AbyssWarController.purge()
	_instance = nil
end

function AbyssWarController:init()

    self.currPointId = ""  
    self.AbyssWarModle = require('game.AbyssWar.AbyssWarModle'):create()
    self.unlcokList = {}
    self.mbyssWarActId = "57757"
    self.mapList = {}
  
    self.m_SelectArmy = {} --临时选择队列
    self.armysFormation = {}

    -- local data = {}
    -- data.pointId = "1008"
    -- table.insert(self.unlcokList,data)
    
    self.currAreadId = "1001" 
    self.currType = 1

    self.isAutoFig = false
    self.isSweep = false --是否在扫荡
     self.activityEndTime = 0

end 

function AbyssWarController:getCurrAreadIdAndType()
    return self.currAreadId, self.currType
end 

function AbyssWarController:getAreaInfo(areaId)
       areaId = areaId or self.currAreadId
       local area = self.AbyssWarModle:getAbyssWarMapConfig()[areaId]
       return area
end 

function AbyssWarController:getFormationArmyList(areaId)
    local area = self.AbyssWarModle:getAbyssWarMapConfig()[areaId]
    
    if area == nil then
        return {}
    end
     
    local tmpList = {}

    for k, v in pairs(area.min_soldier_level) do 
        tmpList[#tmpList + 1] = v
    end 

    for k, v in pairs(area.unlock_soldiers) do 
        --    unlcokData.soldier = arr1[2]
        --     unlcokData.technology = arr1[1]
       local isCan =   GlobalData:call("shared"):getProperty("scienceInfo"):call("isScienceMapCanFind",tonumber(v.technology) ,1)
        if isCan then
            tmpList[#tmpList + 1] = v.soldier
        end
    end 

     return tmpList
end 
function AbyssWarController:checkOpen()
    
    if isCrossServerNow() then return false end

    local open = ActivityController.getInstance():isActivityOpenWithTime(self.mbyssWarActId)
    
    local isOpend = CCCommonUtilsForLua:isFunOpenByKey("AbyssWarOpen")  and open
   
    if isOpend then 
        self:getMilestoneRewardInfo()
    end 
   
    return isOpend
    -- 
end 

function AbyssWarController:createMainView()
   local view = Drequire('game.AbyssWar.AbyssWarView'):create()
   PopupViewController:addPopupInView(view)
end 

function AbyssWarController:createShopView()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv > 15 and self:checkOpen() then
        local view = Drequire("game.AbyssWar.AbyssWarShop"):create(146)
        PopupViewController:addPopupView(view)
    end
end

function AbyssWarController:getMilestoneRewardInfo()
   local milestoneConfig = self.AbyssWarModle:getAbyssWarMilestoneConfig()
    local rewardArr = {}
	
    if milestoneConfig and #milestoneConfig > 0 then
        for k, v in ipairs(milestoneConfig) do
            local reward = v.reward
            local rwd = GlobalData:call("getCachedRewardData", reward)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr,reward)
            end
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end
end 

function AbyssWarController:getAbyssWarModle()
    return self.AbyssWarModle
end 

function AbyssWarController:getSelectArmy()
    return self.m_SelectArmy
end 


function AbyssWarController:getPointInfo(areaId,index,type)
    local area = self.AbyssWarModle:getAbyssWarAreaConfig()[tostring(areaId)][tostring(type or self.currType)]
    
    if area == nil then
        return {}
    end
     
    local point = area[index]
    return point
end 

function AbyssWarController:getPointEnemyInfo(areaId,index,type)
    local point = self:getPointInfo(areaId,index,type)
    return point.enemy_name
end 

function AbyssWarController:getAbyssWarMilestoneBg(color)
    return  MilestoneBg[tonumber(color)] or "AbyssWar_daojudi_hong.png"
end 

function AbyssWarController:abyssWardPush(event,data)
   
     --推送总开关

    --  if event == "push.outland.map.update" then 
    --     local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
       
    --     self:addUnclock(data.list)
    --     OL_MapController:getMapModule():setMapData(data.list)

    --     local arr = self:updateMapInfo(data.list)
    --     gNotifierCenter:trigger("push.outland.map.update",arr)
    -- elseif event == "push.outland.effect" then 
         
    --     self.outlandEffect = {}

    --     for _, v in pairs(data.effectList or {}) do
    --         self.outlandEffect[v.id] = tonumber(v.value)
    --     end 
    --     gNotifierCenter:trigger("push.outland.effect")
    -- elseif event == "push.outland.guideTask" then 
    --   --  if self.
    --      self.guideList[data.subTaskId] = "1"
    -- end 
end 


---得到当前点属于那个子地图区域
function AbyssWarController:getPointInArea(currIndex)
     local divMod =function (n, m)
        if m == 0 then
            error("除数不能为 0")  -- 避免除以 0 错误
        end
        local r = n % m  -- 余数（符号与 m 一致）
        local q = (n - r) / m  -- 商（整数）
        return q, r  -- 返回商和余数
    end

     local q,r = divMod(tonumber(currIndex),10)

    if r == 0 then -- 整除
         q = math.max(q,1)
        
    else 
        q = q + 1
    end
   
    return q
end 

function AbyssWarController:getPointName(currIndex,isNull)
   local divMod =function (n, m)
        if m == 0 then
            error("除数不能为 0")  -- 避免除以 0 错误
        end
        local r = n % m  -- 余数（符号与 m 一致）
        local q = (n - r) / m  -- 商（整数）
        return q, r  -- 返回商和余数
    end

    local q,r = divMod(currIndex,10)
    
    local name = ""
    if r == 0 then -- 整除
         q = math.max(q,1)
        name = q.."-"..10
    else 
        name = (q + 1).."-"..r
    end
    return    isNull and name or getLang("52793108").." "..name
  
end 

function AbyssWarController:getPlayerHead()

    local node  = cc.Node:create()
    local bg1 =  CCLoadSprite:createSprite("AbyssWar_touxxiangdi.png")
    node:addChild(bg1)

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)

    node:addChild(headIcon)
    return node
end 
 
    
function AbyssWarController:getInterval(x)

    local k = math.ceil(x / 10)  -- 计算间隔序号k
    local start = 10 * (k - 1) + 1  -- 计算间隔起始值
    local end_ = 10 * k             -- 计算间隔结束值
    return start,end_
end

function AbyssWarController:requestMapData()
    local params = {
      
    }

    utils.requestServer('AbyssWar.Map', params, nil, function ( tbl )
     
        self.mapList = {}   
        self.milestoneScore = 0 
         self.activityEndTime = 0

        for k,v in pairs(tbl.mapInfo) do 
            self.mapList[v.level_group] = v
            self.milestoneScore = self.milestoneScore + tonumber(v.completed_area)
        end 

         if tbl.nextRefreshTime and tbl.nextRefreshTime ~= "" then
            self.activityEndTime = tonumber(tbl.nextRefreshTime)
        end

        self.milestone_reward = tonumber(tbl.milestone_reward) 
        gNotifierCenter:trigger("AbyssWar_initMapPoint")
	end )
end

function AbyssWarController:requestAreaData(areaId,type)
    local params = {
      {"level_group",CCString:create(areaId)},
      {"type",CCInteger:create(tonumber(type))}
    }
    utils.requestServer('AbyssWar.Area', params, nil, function ( tbl )
        self.currAreaInfo  = tbl
        
        self.currAreadId = tbl.infoDic.level_group
        self.currType = tbl.infoDic.type
        gNotifierCenter:trigger("AbyssWar_Area",tbl)
	end )
end


function AbyssWarController:requestReward()
    local params = {
   
    }
    utils.requestServer('AbyssWar.reward', params, nil, function ( tbl )
         -- rewardArray 这里要飞一条动画

        if tbl.rewardArray then
            local allRewards = {}
            for k, v in pairs(tbl.rewardArray) do
            allRewards[#allRewards + 1] = v
            end
            createTableFlyReward(allRewards,false)
        end

        self.milestone_reward = tonumber(tbl.milestone_reward) 
        gNotifierCenter:trigger("AbyssWar_reward",tbl)
	end )
end



function AbyssWarController:getPointState(index,finishIndex)
    
   -- local finish =  self:getPointMax(index) and tonumber(finishIndex) or  tonumber(finishIndex) -1
     
     if  tonumber(index) > tonumber(finishIndex) then
         return 3
     elseif tonumber(index) < finishIndex  then 
        return 1
     else 
        if self:getPointMax(index) and self.currAreaInfo.button_state == "1" then
            return 1
        end
         
        return 2
     end
end



function AbyssWarController:getPointMax(index)
     return   tonumber(self.currAreaInfo.maxIndex) == tonumber(index)
end
function AbyssWarController:updateFormation(level_group,type,str)

      

      if not self.armysFormation[level_group] then
        self.armysFormation[level_group] = {}
      end

      self.armysFormation[level_group][tostring(type)] = {}
      
      
      local arr = string.split(str,"|")

      for k, v  in pairs(arr) do
        local army = string.split(v,",")
        self.armysFormation[level_group][tostring(type)][army[1]] = tonumber(army[2]) 
      end

      local currArr = self.armysFormation[self.currAreadId][tostring(self.currType)]
      self.m_SelectArmy = {}
      for  k, v in pairs(currArr or {}) do
         self.m_SelectArmy[k] = v
      end
     
end 
function AbyssWarController:requestFormation(level_group,type)
    local params = {
        {"level_group",CCString:create(level_group)},
        {"type",CCInteger:create(tonumber(type))}
    }
    utils.requestServer('AbyssWar.getFormation', params, nil, function ( tbl )
         -- rewardArray 这里要飞一条动画
        self:updateFormation(tbl.level_group,tbl.type,tbl.formation)
        gNotifierCenter:trigger("AbyssWar.getFormation",tbl)
	end )
end

function AbyssWarController:requestSaveFormation(formation)
   
    local params = {
        {"level_group",CCString:create(self.currAreadId)},
        {"type",CCInteger:create(tonumber(self.currType))},
        {"formation",CCString:create(formation)}
    }
    utils.requestServer('AbyssWar.saveFormation', params, nil, function ( tbl )
         -- rewardArray 这里要飞一条动画
        self:updateFormation(tbl.level_group,tbl.type,tbl.formation)
        gNotifierCenter:trigger("AbyssWar.save_getFormation",tbl)
        
         self:requestFight()
	end )
end

function AbyssWarController:requestFight()
   
    local params = {
        {"level_group",CCString:create(self.currAreadId)},
        {"type",CCInteger:create(tonumber(self.currType))}
    }
    utils.requestServer('AbyssWar.fight', params, nil, function ( tbl )
          self.fightResult = tbl
          gNotifierCenter:trigger("AbyssWar_fight",tbl) 
          self.dsIndex =  tonumber(self.fightResult.index) - tonumber(self.currAreaInfo.index)
          if self.fightResult.button_state == "1" then
            self.dsIndex = self.dsIndex  + 1
          end 
          local view = Drequire('game.AbyssWar.AbyssWarBattleView'):create(self.fightResult)
          PopupViewController:addPopupView(view)
          
          local rwdArr = luaToArray(tbl.rewardArray)    
        local rwdInfo = RewardController:call("retReward", rwdArr)
          CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end )
end


function AbyssWarController:requestSweep()
   
    local params = {
        {"level_group",CCString:create(self.currAreadId)},
        {"type",CCInteger:create(tonumber(self.currType))}
    }
    utils.requestServer('AbyssWar.sweep', params, nil, function ( tbl )
          self.fightResult = tbl
          self.isSweep = true
          self.dsIndex =  tonumber(self.fightResult.index) - tonumber(self.currAreaInfo.index) 
          if self.fightResult.button_state == "1" then
            self.dsIndex = self.dsIndex  + 1
          end 
          gNotifierCenter:trigger("AbyssWar_sweep",tbl)

          local rwdArr = luaToArray(tbl.rewardArray)    
          local rwdInfo = RewardController:call("retReward", rwdArr)

          CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end )
end

function AbyssWarController:updateFightData()
    --这个index 
    self.currAreaInfo.index  =  self.fightResult.index
    self.currAreaInfo.failure_times  =  self.fightResult.failure_times
    self.currAreaInfo.failure_flush  =  self.fightResult.failure_flush
    self.currAreaInfo.button_state = self.fightResult.button_state
    self.currAreaInfo.reward_state = self.fightResult.reward_state
end 
function AbyssWarController:requestFightLog(currAreadId,currType)
   
    local params = {
        {"level_group",CCString:create(currAreadId)},
        {"type",CCInteger:create(tonumber(currType))}
    }
    utils.requestServer('AbyssWar.log', params, nil, function ( tbl )
          
         gNotifierCenter:trigger("AbyssWar_log",tbl)
	end )
end



-- 获取排行榜
function AbyssWarController:reqGetRank(type,level_group, pageIndex)
    local params = {
        {"type",CCString:create(type)},
        {"level_group", CCString:create(level_group)},
        {"page",CCInteger:create(pageIndex)}}
    utils.requestServer('AbyssWar.rankInfo', params, nil, function ( tbl )
        
        gNotifierCenter:trigger("AbyssWar.sub_rankInfo",tbl)
    end)
end

-- 获取排行榜
function AbyssWarController:reqGetAllRank(type)
    local params = {
        {"type",CCString:create(type)}
    }
    utils.requestServer('AbyssWar.rankOneInfo', params, nil, function ( tbl )
        
        gNotifierCenter:trigger("AbyssWar.all_rankInfo",tbl)
    end)
end


function AbyssWarController:checkAearOpen(startTime, endTime)
    local nowTime = getTimeStamp()
    if nowTime >= startTime and nowTime <= endTime then 
        return true
    end
    return false
end 

function AbyssWarController:getMonsterIconAndDetailView(monsterId, data)
    local enemy =   self.battleModle:getOLBattleEnemyInfo(monsterId)
    
    local node = cc.Node:create()
    local bg =  CCLoadSprite:call("createSprite","ui_oLegend_kuang_m.png")
    node:addChild(bg)
    local icon =  CCLoadSprite:call("createSprite",enemy.icon..".png")
    node:addChild(icon)

    local btn = cc.ControlButton:create("", "Helvetica", 18)
    local iconSize = icon:getContentSize() or cc.size(101, 101)
    btn:setPreferredSize(iconSize)
    btn:setAnchorPoint(cc.p(0.5, 0.5))
    local function onClick()
        self:openMonsterDetailView(monsterId,data)
    end
    btn:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    node:addChild(btn)
    
    return node
end 



return AbyssWarController
