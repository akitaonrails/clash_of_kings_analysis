--圣诞特惠活动
local superClass = require("game.controller.KpiActMgr")
local ChristmasSale2021Ctl = class("ChristmasSale2021Ctl",superClass)
local _ChristmasSale2021Instance = nil


function ChristmasSale2021Ctl.getInstance()
    if not _ChristmasSale2021Instance then
        _ChristmasSale2021Instance = ChristmasSale2021Ctl.new()
        guiCommonGlobal.controllerAutoPurge(_ChristmasSale2021Instance)
    end

    return _ChristmasSale2021Instance
end

function ChristmasSale2021Ctl:ctor()
    superClass.ctor(self,"57649","57649_face","christmas_preference")
    self:initConfig()
end
function ChristmasSale2021Ctl:initConfig()
    self.adBgConfig = {}
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.m_actId, "para1")
    --para1 = "767538,767565:shengdan_bg2|767566,767567:shengdan_bg3"
    if para1 ~= "" then
       local temp = string.splitNSep(para1,"|:,")
       for i,v in ipairs(temp) do
            for j,id in ipairs(v[1]) do
                self.adBgConfig[id] = v[2][1]
            end
       end
    end
end
function ChristmasSale2021Ctl:getGiftBg(giftId)
    if self.adBgConfig and self.adBgConfig[giftId] then
        return self.adBgConfig[giftId]
    end
    return "shengdan_bg1"
end
function ChristmasSale2021Ctl:reset(  )
    superClass.reset(self)
end
function ChristmasSale2021Ctl:getActivityNam(  )
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.m_actId, "name")
    if not name then
        return ""
    end
    return name
end


--主界面信息
function ChristmasSale2021Ctl:reqData()
    utils.requestServer( 'christmasPreference.data', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end

function ChristmasSale2021Ctl:parseData(tbl)
    --dump(tbl,"ChristmasSale2021Ctl:parseData------",10)
   
    --玩家获得总积分
    if tbl.totalPoints then
        self.totalPoints = tonumber(tbl.totalPoints)
    end
    --玩家剩余积分
    if tbl.curPoints then
        self.curPoints = tonumber(tbl.curPoints)
    end
    --累计消耗金币
    if tbl.totalGold then
        self.totalGold = tonumber(tbl.totalGold)
    end
    --阶段信息
    if tbl.gradeInfo then
        self.gradeInfo = tbl.gradeInfo
    end

    --积分商城信息
    if tbl.mallInfo then
        self.mallInfo = tbl.mallInfo
    end
    
    --抽奖信息
    if tbl.lotteryInfo then
        local lotteryInfoTbl = tbl.lotteryInfo
        local lotteryInfo = {goodsArray = {},score = 0,scoreData = {}}
        --宝箱积分-------
        ----------------
        lotteryInfo.score =  tonumber(lotteryInfoTbl.newProcess or 0)
        local scoreData = {}
        if lotteryInfoTbl.index2Score and lotteryInfoTbl.index2Reward then
            local scoreTemp = string.splitNSep(lotteryInfoTbl.index2Score,"|;")
            local rewardTemp = string.splitNSep(lotteryInfoTbl.index2Reward,"|;")
            for i,v in ipairs(scoreTemp) do
                local info = {index = i,target = tonumber(v[2]),reward = rewardTemp[i][2],gained= false}
                scoreData[i] = info
            end 
        end
        --是否领取奖励
        if lotteryInfoTbl.processBoxStr ~= "" then
            local indexs = string.split(lotteryInfoTbl.processBoxStr,";")
            for i,v in ipairs(indexs) do
                local index = tonumber(v)
                if scoreData[index] then
                    scoreData[index].gained = true
                end
            end
        end
        lotteryInfo.scoreData = scoreData
        --抽奖的道具-------
        -----------------
        --道具
        lotteryInfo.goodsArray = lotteryInfoTbl.goodsArray
        --每次抽奖最小抽奖次数
        lotteryInfo.minLotteryNum = tonumber(lotteryInfoTbl.minLotteryNum or 1)
        --每次抽奖最大抽奖次数
        lotteryInfo.maxLotteryNum = tonumber(lotteryInfoTbl.maxLotteryNum or 10)
        --每次抽奖消耗道具个数
        lotteryInfo.useItemNum = tonumber(lotteryInfoTbl.useItemNum or 1)
        --抽奖消耗道具id
        lotteryInfo.ticketId = tonumber(lotteryInfoTbl.ticketId )
        --下一次免费抽奖时间 
        lotteryInfo.nextFreeTime = tonumber(lotteryInfoTbl.nextFreeTime or 0)

        self.lotteryInfo = lotteryInfo
    end
    self:postRedCount()
    CCSafeNotificationCenter:postNotification("ChristmasSale2021_refresh")
end


--领取免费阶段奖励
function ChristmasSale2021Ctl:reqFreeReward(gradeIndex,index,order)
    utils.requestServer( 'christmasPreference.free_reward', 
            {{"grade",CCInteger:create(gradeIndex-1)},{"index",CCInteger:create(index)}}, nil, function ( tbl )
            --dump(tbl,"ChristmasSale2021Ctl:reqFreeReward------",10)  
            if not table.isNilOrEmpty(tbl.reward) then
                createTableFlyReward(tbl.reward)
            end 
            local gradeInfo =  self.gradeInfo[gradeIndex]
            if  gradeInfo and gradeInfo.gradeArr[order] then
                local receiveTimes =  tonumber(gradeInfo.gradeArr[order].receiveTimes)
                gradeInfo.gradeArr[order].receiveTimes = receiveTimes + 1
            end
            self:postRedCount()
            CCSafeNotificationCenter:postNotification("ChristmasSale2021_refresh")
            end ,nil)

end
--积分兑换道具
function ChristmasSale2021Ctl:reqExchange(id,num,index)
    utils.requestServer( 'christmasPreference.points_exchange', 
            {{"index",CCInteger:create(id)},{"num",CCInteger:create(num)}}, nil, function ( tbl )
            --dump(tbl,"ChristmasSale2021Ctl:reqExchange------",10)
            if not table.isNilOrEmpty(tbl.reward) then
                tbl.reward[1].rewardAdd =  tbl.reward[1].addNum
                local data = {{type = "7",value = tbl.reward[1]}}
                createTableFlyReward(data)
            end 
            if tbl.curPoints then
                self.curPoints = tonumber(tbl.curPoints)
            end

            local mailInfo =  self.mallInfo[index]
            if  mailInfo then
                mailInfo.curTimes = tonumber(tbl.indexInfo.curTimes)
            end
            CCSafeNotificationCenter:postNotification("ChristmasSale2021_refresh")
            end ,nil)

end
--抽奖，抽奖使用的是通用的抽奖按钮 和逻辑---------------------------------------------------- 
function ChristmasSale2021Ctl:reqLottery(num,useFree,from)
    utils.requestServer( 'christmasPreference.lottery', 
            {{"num",CCInteger:create(num)},{"useFree",CCBool:create(useFree)}}, nil, function ( tbl )
            --dump(tbl,"ChristmasSale2021Ctl:lottery------",10)
            tbl.m_prayFrom = from
            if tbl.nextFreeTime then
                self.lotteryInfo.nextFreeTime = tonumber(tbl.nextFreeTime)
            end
            if tbl.newProcess then
                self.lotteryInfo.score = tonumber(tbl.newProcess)
            end
            self:getBowlPrayEvent():emit(tbl)
            end ,nil)

end
-- 这个只有 通用的抽奖结果界面NaFuCongra使用
function ChristmasSale2021Ctl:getCurrentData(  )
   return self.lotteryInfo
end
function ChristmasSale2021Ctl:showNaFuCongra( res )
    local view = Drequire("game.activity.GoldBasin.NaFuCongra"):create(res,self)
    view.ui.m_titleTxt:setString(getLang("137452"))
    view.ui.m_congraYou:setString('')
    PopupViewController:addPopupView(view)
end

function ChristmasSale2021Ctl:getBowlPrayEvent(  )
    local onBowlPrayEvent = self.m_onBowlPrayEvent
    if not onBowlPrayEvent then
        onBowlPrayEvent = utils.getEventClass():create()
        self.m_onBowlPrayEvent = onBowlPrayEvent
    end
    return onBowlPrayEvent
end
function ChristmasSale2021Ctl:getTicketId()
    return self.lotteryInfo.ticketId
end

function ChristmasSale2021Ctl:tryPray( costNum, num, useFree,from ,actionFunc)
    if costNum == 0 then
        if actionFunc then
            actionFunc()
        end
        self:reqLottery(num,true,from)
        return true
    else
        local cnt = getToolCount(self:getTicketId())
        if cnt >= costNum  then
            if actionFunc then
                actionFunc()
            end
            self:reqLottery(num,false,from)
            return true
        else
            CCCommonUtilsForLua:call("flyHint", "", "",getLang('9711429')) -- 9711429=道具不足
        end
    end
    return false
end


-------------------------------------------------------------
--领取 抽奖界面的积分宝箱
function ChristmasSale2021Ctl:reqBoxReward(boxIndex,successCallback)
    utils.requestServer( 'christmasPreference.lottery_reward', 
            {{"boxIndex",CCInteger:create(boxIndex)}}, nil, 
            function ( tbl )
                --dump(tbl,"ChristmasSale2021Ctl:reqBoxReward------",10)
                if not table.isNilOrEmpty(tbl.rewardArray) then
                    createTableFlyReward(tbl.rewardArray)
                end 
                if self.lotteryInfo.scoreData[boxIndex] then
                    self.lotteryInfo.scoreData[boxIndex].gained = true
                end
                self:postRedCount()
            end ,nil)

end
--------------------------------------------------------
function ChristmasSale2021Ctl:isOpen( ... )
   if  not CCCommonUtilsForLua:isFunOpenByKey("christmas_preference") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return false
    end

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

function ChristmasSale2021Ctl:showPopView()
    if self:isOpen() then
       local view = Drequire("game.activity.ChristmasSale2021.ChristmasSale2021View"):create()
        PopupViewController:addPopupInView(view)
    end

end
--可领取的礼包小红点----------
function ChristmasSale2021Ctl:getRedDotCount()
    local libaoRed = 0

    if not self:isOpen() then
       return 0
    end

    if table.isNilOrEmpty(self.gradeInfo) or table.isNilOrEmpty(self.lotteryInfo) then 
        self:reqData()
        return 0 
    end

    for i,v in ipairs(self.gradeInfo) do
        local unlockPoints =  tonumber(v.unlockPoints)
        if self.totalPoints >= unlockPoints then
            for _,giftInfo in ipairs(v.gradeArr) do
                if giftInfo.type == "1" and  tonumber(giftInfo.receiveTimes) < tonumber(giftInfo.limitTimes )then
                    libaoRed = libaoRed + 1
                end
            end
        end
    end

    if tonumber(self.lotteryInfo.nextFreeTime) / 1000 <= utils.timeNow() then
        libaoRed = libaoRed + 1
    end

    local process = self.lotteryInfo.score or 0
    for k, v in pairs(self.lotteryInfo.scoreData or {}) do
        if tonumber(process) >= tonumber(v.target) then
            if not v.gained then
                libaoRed = libaoRed + 1
            end
        else
            break
        end
    end
    
    return libaoRed
end

function ChristmasSale2021Ctl:postRedCount()
    local ctlType = self:getActControlType()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
    end
end


function ChristmasSale2021Ctl:purge()
    _ChristmasSale2021Instance = nil
end

return ChristmasSale2021Ctl
