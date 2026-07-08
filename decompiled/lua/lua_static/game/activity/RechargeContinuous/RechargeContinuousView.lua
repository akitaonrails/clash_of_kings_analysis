local RechargeContinuousView = class("RechargeContinuousView",
    function()
        return PopupBaseView:create()
    end
)
RechargeContinuousView.__index = RechargeContinuousView

local RCGetInfo = class("RCGetInfo", LuaCommandBase)
function RCGetInfo.create(callBack)
    local ret = RCGetInfo.new()
    ret:initWithName("continuePay.info")
    ret._callBack = callBack
    -- ret:putParam("level", CCInteger:create(level))
    dump(" RCGetInfo.create() ~~~~~~~~~~")
    return ret
end

function RCGetInfo:handleReceive(dict)
    dump(" RCGetInfo.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

local RCGetRewardCMD = class("RCGetRewardCMD", LuaCommandBase)
function RCGetRewardCMD.create(Id, callBack)
    local ret = RCGetRewardCMD.new()
    ret:initWithName("continuePay.receive")
    ret.callBack = callBack
    ret:putParam("productId", CCString:create(Id))
    dump(" RCGetRewardCMD.create() ~~~~~~~~~~")
    return ret
end

function RCGetRewardCMD:handleReceive(dict)
    dump(" RCGetRewardCMD.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self.callBack then
        self.callBack(tbl)
    end

    return true
end

function RechargeContinuousView:create()
    local view = RechargeContinuousView.new()
    Drequire("game.activity.RechargeContinuous.RechargeContinuousView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function RechargeContinuousView:initView()
    dump("RechargeContinuousView:initView()")
    self:registerTouchFuncs()
    self.ui.m_detailLabel:setString(getLang("9440042"))     -- 9440042=超低折扣，每日充值均可领取超值奖励，更有最终大奖等你拿

    local XMLData = CCCommonUtilsForLua:getGroupByKey("everyday_recharge")
    self.dayReward = {}         -- 每日领取信息
    self.nDaysReward = {}         -- N日领取奖励
    self.xmlData = {}
    for i, data in pairs(XMLData) do
        data.num = tonumber(data.num)
        data.gold_count = tonumber(data.gold_count)
        -- 数据初始化
        data.goldCount = 0  -- 当前充值金币数
        data.status = 0  -- 当前领取状态，0 不可领取，1、可领取，2 已领取
        local rwd = GlobalData:call("getCachedRewardData", data.reward)
        data.rwdData = arrayToLuaTable(rwd)
        -- dump(data.rwdData, "rwdData is: ")
        if #data.rwdData == 0 then
            GlobalData:call("checkAndRequestRewardData", data.reward)
        end

        if data.type == "1" then
            self.dayReward[#self.dayReward + 1] = data
        else
            self.nDaysReward[#self.nDaysReward + 1] = data
        end
        self.xmlData[data.id] = data
    end
    local function sort(a, b)
        return a.num < b.num
    end
    table.sort(self.dayReward, sort)
    table.sort(self.nDaysReward, sort)

    for i = 1, 3 do
        local baseNode = self.ui["m_boxNode"..i]
        baseNode:setVisible(false)
    end
    self.m_showData = nil
    utils.attachBackFrom(self,"57188")
    return true
end

function RechargeContinuousView:onEnter()
    self:setTitleName(getLang("9440041"))       -- 9440041=连续充值
    -- 获取数据
    local function callBack(data)
        dump(data, "getinfo callBack")
        self:getDataBack(data)
    end
    local cmd = RCGetInfo.create(callBack)
    cmd:send()
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)

    -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    -- self:update()
end

function RechargeContinuousView:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function RechargeContinuousView:refreshData(ref)
    if nil == ref then 
        dump("OneRechargeView:getRewardDetailBack ref is nil")
        return 
    end
    local rwdId = ref:getCString()
    dump(rwdId, "getRewardDetailBack rwdId is:")

    local function checkReward(tbl)
        local beFresh = false
        for i, data in pairs(tbl) do
            if data.reward == rwdId then
                beFresh = true
                local rwd = GlobalData:call("getCachedRewardData", data.reward)
                data.rwdData = arrayToLuaTable(rwd)
            end
        end

        return beFresh
    end

    local result_1 = checkReward(self.dayReward)
    local result_2 = checkReward(self.nDaysReward)

    if self.m_showData and result_1 then
        self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
    end
end

function RechargeContinuousView:update(dt)
    -- local act = ActivityController:call("getActObj", "57186")
    -- if act then
    --     local endTime = tonumber(act:getProperty("endTime"))
    --     local offTime = endTime - getWorldTime()
    --     if offTime > 0 then
    --         self.ui.m_timeLabel:setString(format_time(offTime))
    --     else
    --         self.ui.m_timeLabel:setString(format_time(0))-- PopupViewController:call("removeLastPopupView")
    --     end
    -- end
end

function RechargeContinuousView:onTouchBegan(x, y)
    return true
end

function RechargeContinuousView:onTouchMoved(x, y)

end

function RechargeContinuousView:onTouchEnded(x, y)
end

-- 领取奖励数据
function RechargeContinuousView:getRewardFun(data)
    dump(" enter RechargeContinuousView:getRewardFun")
    local function callBack(cmdData)
        if cmdData.reward and cmdData.infoDic and cmdData.infoDic.productId then
            -- 创建飞翔物品奖励
            createTableFlyReward(cmdData.reward)
            local id = cmdData.infoDic.productId
            if self.xmlData[id] then
                self.xmlData[id].status = 2         -- 已领取
                if self.xmlData[id].type == "1" then
                    -- 领取下方的
                    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
                    self:setProgress(self.m_curRewardIndex + 1)
                else
                    -- 领取上方箱子的
                    for i, info in pairs(self.nDaysReward) do
                        if info.id == id then
                            info.status = 2
                            local nodeIndex = info.nodeIndex
                            self.ui["m_closeSprite"..nodeIndex]:setVisible(info.status == 0)
                            self.ui["m_openSprite"..nodeIndex]:setVisible(not (info.status == 0))
                            break
                        end
                    end
                end
            end
        end
    end
    if data.status == 1 then
        local cmd = RCGetRewardCMD.create(data.id, callBack)
        cmd:send()
    end
end

function RechargeContinuousView:getDataBack(infoData)
    -- 组装数据
    local curRewardIndex = 0
    if infoData.continuePays and #infoData.continuePays > 0 then
        for i, data in pairs(infoData.continuePays or {}) do
            local id = data.productId
            if self.xmlData[id] then
                self.xmlData[id].goldCount = tonumber(data.goldCount) or 0
                self.xmlData[id].status = tonumber(data.status) or 0
                self.xmlData[id].isToday = tonumber(data.isToday) or 0
                if self.xmlData[id].status == 2 and self.xmlData[id].type == "1" then
                    curRewardIndex = curRewardIndex + 1
                end
            end
        end
    else
        self.dayReward[1].isToday = 1
    end

    local function getRewardFun(data)
        self:getRewardFun(data)
    end

    self.m_showData = {}
    local isToday = 0
    for i, data in ipairs(self.dayReward) do
        self.m_showData[i] = {}
        self.m_showData[i].data = data
        self.m_showData[i].parent = self.ui.m_listNode
        self.m_showData[i].getRewardFun = getRewardFun
        if isToday == 0 then
            if data.isToday == 1 then
                -- 已有数据
                isToday = 1
            elseif data.isToday == nil then
                data.isToday = 1
                isToday = 1
            end
        end
    end
    dump(self.m_showData, "UserRewardView:initData self.m_showData is", 10)
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)

    -- 上方宝箱物品
    self:setProgress(curRewardIndex)
end

function RechargeContinuousView:setProgress(curRewardIndex)
    local boxInfo = self.nDaysReward
    for i = 1, 3 do
        local baseNode = self.ui["m_boxNode"..i]
        baseNode:setVisible(false)
    end
    local nums = #boxInfo
    local progress = 0
    local lastNum = 0
    for i, info in pairs(boxInfo) do
        local nodeIndex = i + 3 - nums
        local baseNode = self.ui["m_boxNode"..nodeIndex]
        if info then
            baseNode:setVisible(true)
            info.nodeIndex = nodeIndex
            local thisNum = curRewardIndex
            if thisNum > info.num then
                thisNum = info.num
                if info.status == 0 then
                    -- 增加一次检查保护
                    info.status = 1
                end
            end
            self.ui["m_boxLabel"..nodeIndex]:setString(thisNum.."/"..info.num)
            
            self.ui["m_closeSprite"..nodeIndex]:setVisible(not (info.status == 2))
            self.ui["m_openSprite"..nodeIndex]:setVisible((info.status == 2))
            baseNode:setPositionX(500/nums*i)

            if curRewardIndex >= info.num then
                progress = progress + 1/nums
            elseif curRewardIndex > lastNum then
                progress = progress + (curRewardIndex - lastNum)/(info.num - lastNum)/nums
            end
            lastNum = info.num

            local effectNode = self.ui["m_effectNode"..nodeIndex]
            effectNode:removeAllChildren()
            if info.status == 1 then
                for j = 0, 2 do
                    local particle = ParticleController:call("createParticle", "LimitChestUI_"..tostring(j), {0, 0})
                    effectNode:addChild(particle)
                end
            end
        end
    end

    if progress > 1 then
        progress = 1
    end
    self.ui.m_progressSprite:setScaleX(progress)
    self.m_curRewardIndex = curRewardIndex
end

function RechargeContinuousView:onHelpButtonClick()
    local goldNum = self.dayReward[1].gold_count or 1
    local text = getLang("9440044", goldNum)      -- 9440044=1.活动期间，玩家单日充值达到{0}US$即可领取对应奖励\n2.活动期间，玩家领取单日奖励达到指定次数后，更可领取超值惊喜宝箱\n3.如果玩家当日忘记领取自己的奖励，系统会将奖励通过邮件发放
    YesNoDialog:show(text)
end

function RechargeContinuousView:touchBox(index)
    local infoData = nil
    for i, info in pairs(self.nDaysReward) do
        -- dump(info, "self.nDaysReward index["..index.."] is: ")
        if info.nodeIndex == index then
            self.upCellInfo = info
            local function callBack()
                self:getRewardFun(self.upCellInfo)
            end
            local btnName = nil
            if info.status == 1 then
                btnName = getLang("138029")
            elseif info.status == 2 then
                btnName = getLang("140238")
            else
                btnName = getLang("101274")
            end
            local view = Drequire("commonView.RewardListShowView"):create({
                    reward = info.rwdData,
                    callBack = callBack,
                    titleName = getLang("9440161"),
                    btnName = btnName,
                })
            PopupViewController:addPopupView(view)
            break
        end
    end
end

function RechargeContinuousView:onBoxButton1Click()
   self:touchBox(1) 
end
function RechargeContinuousView:onBoxButton2Click()
    self:touchBox(2)
end
function RechargeContinuousView:onBoxButton3Click()
    self:touchBox(3)
end

return RechargeContinuousView



