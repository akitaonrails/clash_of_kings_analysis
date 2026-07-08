--新服金币转盘

local superClass = require("game.controller.KpiActMgr")
local NewServerRotateCtr = class("NewServerRotateCtr",superClass)

local _instance = nil
function NewServerRotateCtr.getInstance()
    if _instance == nil then
        _instance = NewServerRotateCtr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewServerRotateCtr:reset(  )
    superClass.reset(self)
    self.m_lastTaskUpdateTbl = nil
end

function NewServerRotateCtr:ctor()
    superClass.ctor(self,"57644","57644_face","new_server_coin_wheel")
    self:initConfig()
    self.wheelData = {} --转盘数据

end

function NewServerRotateCtr:initConfig()
    local para1 =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "para1")
    --para1 = "1,2,6|2,4,6"
    if para1 == "" then return end
    local effectIndex = string.splitNSep(para1,"|,")
   
    self.effectIndex = {}
    for i,v in ipairs(effectIndex) do
         if not self.effectIndex[i] then
            self.effectIndex[i] = {}
         end
         for j,index in ipairs(v) do
             local index= tonumber(index)
             if not self.effectIndex[i][index] then
                self.effectIndex[i][index] = 1
             end
         end
         
    end
end

-- 请求打开界面数据
function NewServerRotateCtr:reqData()
   
    utils.requestServer('newServerCoinWheel.data', {}, nil, function ( tbl )
         self:parseData(tbl)
    end )
end


function NewServerRotateCtr:parseData(tbl)
    --dump(tbl,"NewServerRotateCtr:parseData------",10)
  
    self.scoreData = {}
 
    --本服统计购买人数
    if tbl.point and tbl.tastRewardConfig and tbl.recordRewardIndex then
        self.score =  tonumber(tbl.point)
        --宝箱积分
        local temp = string.split(tbl.tastRewardConfig,"|")
        for i,v in ipairs(temp) do
            local config = string.split(v,";")
            if #config > 2 then
                local index = tonumber(config[1])
                local reward = {index = index,target = tonumber(config[2]),reward = config[3],gained= false}
                self.scoreData[index] = reward
              
            end
        end
        --是否领取奖励
        if tbl.recordRewardIndex ~= "" then
            local gainedIndexs = string.split(tbl.recordRewardIndex,";")
            for i,v in ipairs(gainedIndexs) do
                local index = tonumber(v)
                if self.scoreData[index] then
                    self.scoreData[index].gained = true
                end
            end
        end

    end
    --剩余的免费次数
    if tbl.freeNum then
         self.leftFreeNum =  tonumber(tbl.freeNum )
    end
    --下次免费抽取的时间
    if tbl.nextFreeTime then
        self.nextFreeTime =  tonumber(tbl.nextFreeTime )/1000
    end
    --玩家每抽取10次可以领取的奖励道具剩余个数
    if tbl.packMax then
        self.leftBoxNum =  tonumber(tbl.packMax)
    end
    --本服可领取的最高限额剩余数量
    if tbl.localPackLeft then
        self.localPackLeft = tonumber(tbl.localPackLeft)
    end
    local function wheelData(tbl,wheelType)
        local data = {}
        for i,v in ipairs(tbl) do
            local index = tonumber(v.index) + 1
            local item = {type = "7",value = {id = v.goodsId,num = v.goodsNum,rate = v.power},wheelType = wheelType}
            if  self.effectIndex[wheelType][i] then
                item.isEffect = true
            end
            data[index] = item
        end
        return data
    end
    --轮盘奖励外层
    if tbl.firstWheel then
        self.wheelData[1]= wheelData(tbl.firstWheel,1)
    end
    --轮盘奖励里层
    if tbl.secondWheel then
        self.wheelData[2]= wheelData(tbl.secondWheel,2)
    end
    --抽奖结束时间
    if tbl.lotteryEndTime then
        self.lotteryEndTime= tonumber(tbl.lotteryEndTime)/1000
    end
    
    --单抽金币数
    if tbl.goldBaseCost then
        self.goldBaseCost  =tonumber(tbl.goldBaseCost)
    end
    --十连抽消耗金币数
    if tbl.goldTenCost then
        self.goldTenCost  =tonumber(tbl.goldTenCost)
    end
    --抽奖消耗的道具
    if tbl.ticketId then
        self.ticketId  =tbl.ticketId
    end

    CCSafeNotificationCenter:postNotification("NewServerRotate_data")
  
end



--领取宝箱 type 1:领取转盘中心的宝箱 2:领取任务奖励,score
function NewServerRotateCtr:reqReward( type,index)
   local param = {{"type",CCInteger:create(type)}}
   if type == 2 then
       table.insert(param,{"index",CCString:create(index)})
   end
    utils.requestServer("newServerCoinWheel.takeReward",param,nil,function ( tbl )
       -- dump(tbl,"NewServerRotateCtr:reqReward------",10)
        if not table.isNilOrEmpty(tbl.reward) then
            createTableFlyReward(tbl.reward)
        end
        if type == 1 then
            --转盘中间宝箱领奖
           
            if tbl.packMax then
                self.leftBoxNum =  tonumber(tbl.packMax)
            end
            
            if tbl.localPackLeft then
                self.localPackLeft = tonumber(tbl.localPackLeft)
            end
        elseif type == 2 then
            --积分宝箱领奖
            if self.scoreData[index] then
                self.scoreData[index].gained = true
            end
        end
       
         CCSafeNotificationCenter:postNotification("NewServerRotate_refresh")
    end)
end
--抽奖 type|int|类型 1:单抽 2:10连抽 3:自定义
function NewServerRotateCtr:reqLottery( type,callBack,num)
    local param = {{"type",CCInteger:create(type)}}
    if type == 3 then
        table.insert(param,{"num",CCInteger:create(num)})
    end
    utils.requestServer("newServerCoinWheel.lottery",param,nil,function ( tbl )
       -- dump(tbl,"NewServerRotateCtr:reqLottery------",10)
        self.resultData = {}
        for i,v in ipairs(tbl.lotteryResultArray) do
            --index|int|索引
	        --type|int|转盘类型 1 第一层轮盘  2 第二层轮盘
            local wheelType = tonumber(v.type)
            local index = tonumber(v.index) + 1
            local wheelData =  self.wheelData[wheelType]
            if wheelData and wheelData[index] then
               local itemData =  wheelData[index]
               local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,itemData.type,itemData.value.id)
                local data = {
                    type = itemData.type,
                    value ={
                        rewardAdd = tostring(itemData.value.num),
                        itemId = itemData.value.id,
                        itemName = item_cp:getName()
                    },
                    wheelType = wheelType,
                    index = index
                }  
                table.insert( self.resultData,data)       

            end
          
        end
        if tbl.point then
            self.score = tonumber(tbl.point)
        end
        if type == 1 and  self.leftFreeNum > 0 then
            --单抽，有免费次数，先扣免费
            self.leftFreeNum =  self.leftFreeNum - 1
        end
        if tbl.packMax then
            self.leftBoxNum =  tonumber(tbl.packMax)
        end
        
        if tbl.localPackLeft then
            self.localPackLeft = tonumber(tbl.localPackLeft)
        end
        if callBack then
            callBack()
        end
    end)
end
function NewServerRotateCtr:getResultIndex()
    local resultIndex = {-1,-1}
    -- 十连抽找出 两个转盘首个抽中的道具
    for i,v in ipairs(self.resultData) do
        --转盘类型 1 第一个转盘 2 第二个转盘
        local type = tonumber(v.wheelType)
        if resultIndex[type] then
            resultIndex[type] = tonumber(v.index) 
        end
        local isStop = true
        for i,v in ipairs(resultIndex) do
            if v == -1 then
                isStop =  false
            end
        end
        if isStop then
            return resultIndex
        end
    end
    return resultIndex
end
function NewServerRotateCtr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self.m_actId)
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end
--------------------------------------------------------


--活动是否开启
function NewServerRotateCtr:isOpen()
    if isCrossServerNow() then return false end
    if  not CCCommonUtilsForLua:isFunOpenByKey("new_server_coin_wheel") then return false end
   
   -- if DynamicResourceController2:call("checkDynamicResource", "newArmy_face") == false then return false end
   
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

function NewServerRotateCtr:showView(  )
    if self:isOpen() then
        local view =Drequire("game.activity.NewServerRotate.NewServerRotateView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end


return NewServerRotateCtr
