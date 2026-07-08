--新兵起航

local superClass = require("game.controller.KpiActMgr")
local NewArmyCtr = class("NewArmyCtr",superClass)

local _instance = nil
function NewArmyCtr.getInstance()
    if _instance == nil then
        _instance = NewArmyCtr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewArmyCtr:reset(  )
    superClass.reset(self)
    self.m_lastTaskUpdateTbl = nil
end

function NewArmyCtr:ctor()
    superClass.ctor(self,"57599","newArmy_face","new_server_exchange")
  
    self.m_redDotCount = 0
end



-- 请求打开界面数据
function NewArmyCtr:reqData()
   
    utils.requestServer('festivalview.data', {{"activityId",CCString:create(self.m_actId)}}, nil, function ( tbl )
         self:parseData(tbl)
    end )
end


function NewArmyCtr:parseData(tbl)
   -- dump(tbl,"newArmyCtr:parseData------",10)
    --购买人数进度
    self.scoreData = {}
    local function createScoreData(pro,awars,type)
        local value = {}
        value.pro = tonumber(pro)
        value.type = type
        value.award = {}
        for i,v in ipairs(awars) do
            local reward = {}
            reward.id = tonumber(v.id)
           
            reward.reward = v.rewardId
            reward.index = i
            reward.target = tonumber(v.score)
            reward.gained = v.hasGet == "2"
            reward.hasGet = v.hasGet --0积分不足 1可以领取 2领取过了
            table.insert(value.award,reward)
        end
        table.sort( value.award,function ( a,b )
            return a.index < b.index
         end)

        return value
    end
    --本服统计购买人数
    if tbl.score and tbl.boxInfo then
        self.scoreData = createScoreData(tbl.score,tbl.boxInfo,1)
    end

    -- 每日免费领取 下一次的时间
    if tbl.freeTime then
        self.nextfreeBoxTime = tonumber(tbl.freeTime)/1000 + 24*60*60
    end
    --每日宝箱是否领过
    if  tbl.freeIsReward then
        -- body
        self.isFreeBoxGet = tbl.freeIsReward == "0"
    end
  
   
    -- 等级礼包数据
    
    if tbl.levelExchange and tbl.exchangeReward then
       self:initLimitGift(tbl.levelExchange,tbl.exchangeReward)
    end


    --专属礼包showtype
    if tbl.show_type then
        self.show_type = tbl.show_type
    end
    self:postRedCount()
    CCSafeNotificationCenter:postNotification("NewArmyView_refresh")
  
end


function NewArmyCtr:initLimitGift(levelExchange,exchangeReward)
   
    if not self.giftData then
        self.giftData = {}
       
        local  levelExchangeData = string.splitNSep(levelExchange, "|;" )
        local exchangeRewardData = string.splitNSep(exchangeReward, "|;" )
      
        for i, v in ipairs(levelExchangeData) do
          
            local giftInfo = {giftId = v[1],level = v[2] }
            table.insert(self.giftData,giftInfo)
        end
      
        for i, v in ipairs(exchangeRewardData) do
            if self.giftData[i].giftId == v[1] then
                self.giftData[i].rewardId = v[2]
            end
        end

        local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "para1")
        --para1 = "50030109;50030110;newArmy_1.png|50030111;50030112;newArmy_2.png|50030113;50030114;newArmy_3.png;765623"
        local  temp = string.splitNSep(para1, "|;" )
        for i, v in ipairs(temp) do
            if self.giftData[i] and #v > 2 then
                self.giftData[i].title = v[1]
                self.giftData[i].conditionDialogId = v[2]
                self.giftData[i].picBG =  v[3]
            end
        end
    end
  
end
--领取宝箱 
function NewArmyCtr:reqReward( type,id)
   local param = {{"activityId",CCString:create(self.m_actId)},{"type",CCInteger:create(type)}}
   if id then
      table.insert(param,{"id",CCInteger:create(id)})
   end
    utils.requestServer("festivalview.reward",param,nil,function ( tbl )
        --dump(tbl,"newArmyCtr:reqReward------",10)
        if type == 1 then
            --宝箱领奖
            if self.scoreData.award[id] then
                self.scoreData.award[id].gained = true
            end
        else
            self.nextfreeBoxTime = getTimeStamp() + 24*60*60
            self.isFreeBoxGet = true
        end
        if tbl.rewardArray and #tbl.rewardArray > 0 then
            local function callBack()
                createTableFlyReward(tbl.rewardArray)
            end
            local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(tbl.rewardArray, getLang("50030104"))
            if not view then
                callBack() 
                return 
            end
            view:setCalllBack(callBack)
            PopupViewController:call("addPopupView", view)  
        end
        self:postRedCount()
        CCSafeNotificationCenter:postNotification("NewArmyView_refresh")
    end)
end


function NewArmyCtr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self.m_actId)
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end
--------------------------------------------------------
--在活动期间新注册的号
function NewArmyCtr:isNewPlayer()
    --return true
    if  not self.startTime or  not self.endTime then
        return false
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local registerTime = playerInfo:getProperty("registerTime")
   
    return  registerTime < self.endTime and  registerTime >= self.startTime
end

--活动是否开启
function NewArmyCtr:isOpen()
    if isCrossServerNow() then return false end
    if  not CCCommonUtilsForLua:isFunOpenByKey("new_server_exchange") then return false end
   
   -- if DynamicResourceController2:call("checkDynamicResource", "newArmy_face") == false then return false end
    CCLoadSprite:call("loadDynamicResourceByName", "newArmy_face")
    local obj = ActivityController:call("getActObj", self.m_actId)
    if obj then
        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        self.startTime = sT
        self.endTime = eT
        local nowtime = getWorldTime()
        if nowtime >= sT  and nowtime < eT then
           return true
        end
     
       
    end
    return false
end

function NewArmyCtr:showView(  )
    if self:isOpen() then
        local view =Drequire("game.activity.newArmyAct.NewArmyView"):create()
        PopupViewController:addPopupInView(view)
    elseif not self:isNewPlayer() then
        --不是新用户
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100122"))
        
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end


function NewArmyCtr:getRedDotCount(  )
  
    if not self:isOpen() then
        return 0
    end
    if not self:isNewPlayer() then
       return 0
    end
    
    if  not self.scoreData then
        --没有数据请求数据
        self:reqData()
        return 0
    end
    local count = 0
    --积分进度宝箱未领取
    local pro  = self.scoreData.pro
    for i, v in ipairs(self.scoreData.award) do
        if v.gained == false  and pro >= v.target then --0积分不足 1可以领取 2领取过了
            count = count +1
        end 
    end
   --每日宝箱未领取
    if  self.isFreeBoxGet ==  false and self.ctrl.nextfreeBoxTime <= getTimeStamp() then
        count = count + 1
    end
    --礼包满足购买条件
    for i, v in ipairs(self.giftData) do
        local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
       local giftItem = GoldExchangeList[v.giftId]
       local mylevel =  FunBuildController:call("getInstance"):call("getMainCityLv")
   
       local isCanBuy = mylevel >= tonumber( v.level)
       if giftItem and isCanBuy then
        count = count + 1
       end
    end
    return count
    
end


function NewArmyCtr:postRedCount()
    if not table.isNilOrEmpty(tbl) and tbl.key~="new_server_exchange" then
        return
    end
    
    local ctlType = self:getActControlType()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
    end
end

return NewArmyCtr
