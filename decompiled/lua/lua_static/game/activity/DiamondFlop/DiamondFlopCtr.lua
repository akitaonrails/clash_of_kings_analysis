--钻石翻牌活动 控制类

local superClass = require("game.controller.KpiActMgr")
local DiamondFlopCtr = class("DiamondFlopCtr",superClass)

local _instance = nil
function DiamondFlopCtr.getInstance()
    if _instance == nil then
        _instance = DiamondFlopCtr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function DiamondFlopCtr:reset(  )
    superClass.reset(self)

end

function DiamondFlopCtr:ctor()
    superClass.ctor(self,"57605","DiamondFlop_face","diamond_flop")
    self.lastFlopCard = 0 --上次翻开的牌
  
    self.treasureConfig = {} --  卡牌图片配置
    self.rateRewardPool = {} -- 稀有奖池
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "para1")
    --local para1 = "52132115,DiamondFlop_baoshi;52132118,DiamondFlop_zonghe,;52132117,DiamondFlop_yingxiong"
   
    local temp = string.split(para1,";")
    for i,v in ipairs(temp) do
        local temp1 = string.split(v,",")
        local data = {name = temp1[1],pic = temp1[2], flagPic = temp1[3]}
        table.insert(self.treasureConfig ,data)
    end

end
--是否能够一键翻牌
function  DiamondFlopCtr:isCanOneClickFlop()
    local count = 0
    local oneClickFlopCard = {}
    for i,v in ipairs(self.flopInfo) do
        if v.status == 0 then
            return false
        end
        if v.status == 2 then
            count =  count + 1
            table.insert(oneClickFlopCard,v.id)
        end
        
    end
    return count > 0 ,oneClickFlopCard
end


-- 请求打开界面数据
function DiamondFlopCtr:reqData()
   
    utils.requestServer('festivalview.data', {{"activityId",CCString:create(self.m_actId)}}, nil, function ( tbl )
         self:parseData(tbl)
         CCSafeNotificationCenter:postNotification("DiamondFlop_refresh")
    end )
end


function DiamondFlopCtr:parseData(tbl)
    --dump(tbl,"DiamondFlopCtr:parseData------",10)
    self.lastFlopCard = 0
   --选择的珍宝id
    if tbl.chooseTreasure then
        self.chooseTreasureId = tonumber(tbl.chooseTreasure)
    end
    --珍宝信息   
    if not table.isNilOrEmpty (tbl.treasureInfo) then
       self.treasureInfo = {}
       self.allRewards = {}
        for i,v in ipairs(tbl.treasureInfo) do
            --id珍宝id   rareReward 稀有奖励池rewardId  generalReward 中级奖励池rewardId
            local config = self.treasureConfig[i]
            local info = {id = tonumber(v.id),rareReward = v.rareReward,generalReward = v.generalReward,name = config.name ,pic = config.pic}
            table.insert(self.treasureInfo,info)
            local reward = {rewardIds = {v.rareReward,v.generalReward},pic = config.flagPic,name =  config.name}
            table.insert(self.allRewards,reward)
            
        end
    end
    --翻牌信息
    if not table.isNilOrEmpty(tbl.flopInfo) then
        self.flopInfo = {}
        self.flopRewards = {}
        local rewardTemp = {}
        for i,v in ipairs(tbl.flopInfo) do
            -- id(int) 翻牌id
            --itemId(String)  道具信息  格式（itemId;数量）
            --status 牌子的状态 0没有翻开过  1上次翻开的  2翻开过但是没中的  3翻开并且领奖了的
            local temp = string.split(v.itemId,";")
            local item = {itemId = temp[1] or "",num = tonumber(temp[2] or 0),type = 0,quiz =1}
            local info = {id = tonumber(v.id),item = item, status = tonumber(v.status)}
            table.insert(self.flopInfo ,info)
            local key = item.itemId.."x"..temp[2]
            if not self.flopRewards[key] then
                self.flopRewards[key] = info.status == 3
            end
            if  info.status == 1 then
                self.lastFlopCard = info.id
            end
        end
    
        for k,v in pairs(rewardTemp) do
            table.insert(self.flopRewards,v)
        end
        
    end
    --下一次消耗的钻石数量，0就不消耗。
    if tbl.nextDiamond then
        self.nextDiamond = tonumber(tbl.nextDiamond)
    end
    --剩余鉴宝次数
    if tbl.appraiseSize then
        self.leftIdentifyTimes = tonumber( tbl.appraiseSize)
    end
    --剩余免费翻牌次数
    if tbl.freeSize then
        self.leftfreeFlop = tonumber(tbl.freeSize )
    end
end

--鉴宝
function DiamondFlopCtr:reqIdentify(chooseTreasure) 
    utils.requestServer("festivalview.data2",{{"activityId",CCString:create(self.m_actId)},{"chooseTreasure",CCInteger:create(chooseTreasure)}},nil,function ( tbl )
        self.chooseTreasureId =  chooseTreasure
        self:parseData(tbl)
      
        CCSafeNotificationCenter:postNotification("DiamondFlop_refresh")
    end)

end
--翻牌
function DiamondFlopCtr:reqFlop(param,callback,failedCallBack)
    local paramTbl = {{"activityId",CCString:create(self.m_actId)}}
    if param.id then
        --翻一张牌
        table.insert(paramTbl,{"id",CCInteger:create(param.id)})
    elseif param.isAll then
        --一键翻牌
        table.insert(paramTbl,{"isAll",CCBool:create(param.isAll)})
    end
    utils.requestServer("festivalview.reward",paramTbl,nil,function ( tbl )
        if param.id then
            self:parseData(tbl)
        else
            --一键翻牌
            self.lastFlopCard = 0
            for i,v in ipairs(self.flopInfo) do
                v.status = 3
                local key = v.item.itemId.."x"..v.item.num
                if self.flopRewards[key] ~= nil then
                    self.flopRewards[key] = true
                end
            end
        end
        if callback then
            callback(tbl)
        end 
    end,false,function (  )
        if failedCallBack then
            failedCallBack()
        end
    end)
end

--重置进度
function DiamondFlopCtr:reqReset()
    utils.requestServer("festivalview.reset",{{"activityId",CCString:create(self.m_actId)}},nil,function ( tbl )
       
        self.lastFlopCard = 0
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("DiamondFlop_refresh")
    end)
end

--更换珍宝
function DiamondFlopCtr:reqChange()
    utils.requestServer("festivalview.data3",{{"activityId",CCString:create(self.m_actId)}},nil,function(tbl)
        self.chooseTreasureId = 0 
        self.lastFlopCard = 0
        CCSafeNotificationCenter:postNotification("DiamondFlop_refresh")
    end
    )
end



--------------------------------------------------------


--活动是否开启
function DiamondFlopCtr:isOpen()
    if isCrossServerNow() then return false end
    if  not CCCommonUtilsForLua:isFunOpenByKey("diamond_flop") then return false end
   
   -- if DynamicResourceController2:call("checkDynamicResource", "newArmy_face") == false then return false end
    CCLoadSprite:call("loadDynamicResourceByName", "DiamondFlop_face")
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

function DiamondFlopCtr:showView(  )
    if self:isOpen() then
        local view =Drequire("game.activity.DiamondFlop.DiamondFlopMainView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end


function DiamondFlopCtr:getRedDotCount(  )
   if not self:isOpen() then
        return 0
    end
    return 0
end
function DiamondFlopCtr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self.m_actId)
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return DiamondFlopCtr
