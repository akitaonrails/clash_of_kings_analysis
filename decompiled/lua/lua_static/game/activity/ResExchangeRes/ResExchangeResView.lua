local ResExchangeResView = class("ResExchangeResView",
    function()
        return PopupBaseView:create()
    end
)
ResExchangeResView.__index = ResExchangeResView


local RExGetInfo = class("RExGetInfo", LuaCommandBase)
function RExGetInfo.create(callBack)
    local ret = RExGetInfo.new()
    ret:initWithName("goodsExchangeGoods.openUi")
    ret._callBack = callBack
    -- ret:putParam("level", CCInteger:create(level))
    dump(" RExGetInfo.create() ~~~~~~~~~~")
    return ret
end

function RExGetInfo:handleReceive(dict)
    dump(" RExGetInfo.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

local RExGetRewardCMD = class("RExGetRewardCMD", LuaCommandBase)
function RExGetRewardCMD.create(stage, callBack)
    local ret = RExGetRewardCMD.new()
    ret:initWithName("goodsExchangeGoods.getAward")
    ret.callBack = callBack
    ret:putParam("stage", CCInteger:create(stage))
    dump(" RExGetRewardCMD.create() ~~~~~~~~~~")
    return ret
end

function RExGetRewardCMD:handleReceive(dict)
    dump(" RExGetRewardCMD.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self.callBack then
        self.callBack(tbl)
    end

    return true
end

function ResExchangeResView:create()
    local view = ResExchangeResView.new()
    Drequire("game.activity.ResExchangeRes.ResExchangeResView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function ResExchangeResView:initView()
    self:registerTouchFuncs()

    local clipSize = self.ui.m_picNode:getContentSize()
    self.m_clipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
    self.ui.m_picNode:addChild(self.m_clipNode)

    self.ui.m_desLabel:setString(getLang("9440181"))       -- 9440181=消耗道具获取积分

    local act = ActivityController:call("getActObj", "57195")
    -- 活动图
    if act then
        local sf = act:getAdFrame()
        if sf ~= nil then
            spr = cc.Sprite:createWithSpriteFrame(sf)
        else
            spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        -- dump(spr, " spr is: ")
        spr:setPosition(cc.p(clipSize.width*0.5, clipSize.height*0.5 - 30))
        self.m_clipNode:addChild(spr)
    end
    self.ui.m_tipNodeK2:setVisible(false)
    self.m_dataInfo = {}
    return true
end

function ResExchangeResView:onEnter()
    -- self:setTitleName(getLang("9440180"))       -- 9440180=消耗道具获得奖励
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("9440180"))
    -- 获取数据
    local function callBack(data)
        dump(data, "getinfo callBack")
        self:getDataBack(data)
    end
    local cmd = RExGetInfo.create(callBack)
    cmd:send()
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
    -- self:getDataBack()
    -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    -- self:update()
end

function ResExchangeResView:onExit()
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function ResExchangeResView:update(dt)
end

function ResExchangeResView:onTouchBegan(x, y)
    return true
end

function ResExchangeResView:onTouchMoved(x, y)

end

function ResExchangeResView:onTouchEnded(x, y)
end

function ResExchangeResView:refreshData(ref)
    if nil == ref then 
        dump("OneRechargeView:getRewardDetailBack ref is nil")
        return 
    end
    local rwdId = ref:getCString()
    dump(rwdId, "getRewardDetailBack rwdId is:")

    local function checkReward(newTbl)
        local beFresh = false
        for i, tbl in pairs(newTbl) do
            local data = tbl.data
            if data.reward == rwdId then
                beFresh = true
                local rwd = GlobalData:call("getCachedRewardData", data.reward)
                data.rwdData = arrayToLuaTable(rwd)
            end
        end

        return beFresh
    end

    local result_1 = checkReward(self.m_dataInfo)
    -- local result_2 = checkReward(self.dayReward)

    if result_1 then
        self.ui:setTableViewDataSource("m_listTableView", self.m_dataInfo)
    end
end

-- 3；1，  ;1 表示要显示m_tipNodeK2
-- 3   176270     部队训练加速    
-- 6    176268    科技加速        
-- 7     176269    建筑加速
-- 11     176271    贤者之塔加速
function ResExchangeResView:getDataBack(data)
    dump(data, "ResExchangeResView:getDataBack ")
    local function getRewardFun(data)
        self:getRewardFun(data)
    end
    if not self.dialogMapTbl then
        self.dialogMapTbl = {}
        self.dialogMapTbl[3] = "176270"
        self.dialogMapTbl[6] = "176268"
        self.dialogMapTbl[7] = "176269"
        self.dialogMapTbl[11] = "176271"
    end
    self.m_type = tonumber(data.type)
    self.m_type2 = data.type2
    self.m_sumNum = tonumber(data.sumNum)
    -- 使用物品量描述
    -- 9440181=您已经使用{0}{1}
    local nums = tostring(self.m_sumNum)
    local name = ""
    if self.m_type == 1 then
        -- 加速
        local tblParams = string.split(self.m_type2,";")
        local nameIndex = tblParams[1] or ""
        if tblParams[2] and tblParams[2] == "1" then --;1
            local tip = self.dialogMapTbl[tonumber(nameIndex)]
            if tip then
                self.ui.m_labelK2:setString(getLang(tip))
                self.ui.m_tipNodeK2:setVisible(true)
                local size = self.ui.m_labelK2:getContentSize() 
                self.ui.m_sprTipK2Bg:setScaleY((size.height+5)/26)
            else
                self.ui.m_tipNodeK2:setVisible(false)
            end
        end
        local dailogNmae = CCCommonUtilsForLua:getPropById("99040", "k"..nameIndex)
        name = getLang(dailogNmae)

        local hour = math.floor(self.m_sumNum / SEC_OF_HOUR)
        local min  = math.floor ((self.m_sumNum % SEC_OF_HOUR) / SEC_OF_MIN)
        if min > 0 then
            nums = getLang("9440337", hour, min)
        else
            nums = getLang("164335", hour)
        end
    else
        name = getLang(CCCommonUtilsForLua:getPropById(self.m_type2, "name"))
    end

    local text = getLang("9440181", nums, name)
    self.ui.m_desLabel:setString(text)

    -- 组装下方结构体
    local newTbl = {}
    local preStageValue = 0
    for i, info in ipairs(data.goods or {}) do
        local tbl = {}
        info.getAward = tonumber(info.getAward)     -- 是否领奖
        info.stage = tonumber(info.stage)       -- 阶段
        info.type = self.m_type             -- 类型
        info.type2 = self.m_type2        -- 若类型为1，则为加速类型，若类型为其他，则为对应物品消耗的道具id
        info.sumNum = self.m_sumNum     -- 数量
        info.stageValue = tonumber(info.stageValue)
        info.preStageValue = preStageValue
        info.itemName = name
        preStageValue = info.stageValue

        local rwd = GlobalData:call("getCachedRewardData", info.reward)
        info.rwdData = arrayToLuaTable(rwd)
        if #info.rwdData == 0 then
            GlobalData:call("checkAndRequestRewardData", info.reward)
        end
        tbl.data = info
        tbl.getRewardFun = getRewardFun
        tbl.parent = self.ui.m_listNode

        newTbl[#newTbl + 1] = tbl
    end
    self.m_dataInfo = newTbl

    -- 下方列表
    self.ui:setTableViewDataSource("m_listTableView", newTbl)

    -- 上方点数列表
    self.ui:setTableViewDataSource("m_boxListTableView", newTbl)

    -- for index, reward in ipairs(self.repayRewards) do
    --     if self.curPayPoint < reward.point then
    --         self:tableMoveOffset(self.ui.m_listTableView, index)

    --         local cellSize = 100
    --         local srcPos = self.ui.m_boxListTableView:getContentOffset()
    --         local viewSize = self.ui.m_boxListNode:getContentSize()
    --         local offsetX = srcPos.x - ((index-1) * cellSize - (viewSize.width - cellSize)/2)
    --         self.ui.m_boxListTableView:setContentOffset(cc.p(offsetX, srcPos.y))
    --         checkTableViewOffsetRange(self.ui.m_boxListTableView)
    --         break
    --     end
    -- end
end

function ResExchangeResView:cellSizeForTable(tab, idx)
    if tab == self.ui.m_boxListTableView then
        return 120, 100
    else
        -- 根据数量进行判断
        local rewards = self.m_dataInfo[idx + 1].data.rwdData
        local width = 640
        local height = 150
        if #rewards > 0 then
            height = 150 + math.floor((#rewards-1)/5) * 84
        end
        return width, height
    end
end

function ResExchangeResView:tableCellTouched(tab, cell)
    if tab == self.ui.m_boxListTableView then
        idx = cell.m_info.index
        self:tableMoveOffset(self.ui.m_listTableView, idx)
    end
end

function ResExchangeResView:tableMoveOffset(tab, idx)
    local height = 0
    if nil ~= idx then
        for i = 1, (idx-1) do
            local _, cellHeight = self:cellSizeForTable(tab, i -1)
            height = height + cellHeight
        end
        tab:setContentOffset(cc.p(self.listTableOffset.x, self.listTableOffset.y + height))
        checkTableViewOffsetRange(tab)
    end
end

-- 领取奖励数据
function ResExchangeResView:getRewardFun(info)
    -- dump(info, " enter RechargeContinuousView:getRewardFun", 10)
    if not info.getAward then
        return
    end
    local function callBack(cmdData)
        -- dump(cmdData, "ResExchangeResView:getRewardFun cmdData is: ")
        if cmdData.rewardData then
            -- 创建飞翔物品奖励
            createTableFlyReward(cmdData.rewardData)
            for i, dataInfo in pairs(self.m_dataInfo) do
                local stage = tonumber(cmdData.infoDic.stage)
                if dataInfo.data.stage == stage then
                    dataInfo.data.getAward = 2
                    -- 下方列表
                    self.ui:setTableViewDataSource("m_listTableView", self.m_dataInfo)
                    -- 上方点数列表
                    self.ui:setTableViewDataSource("m_boxListTableView", self.m_dataInfo)
                end
            end
        end
    end
    if info.getAward == 1 then
        local cmd = RExGetRewardCMD.create(info.stage, callBack)
        cmd:send()
    end
end

function ResExchangeResView:onTipBtnClick()
    YesNoDialog:show(getLang("9440559"))
end

return ResExchangeResView