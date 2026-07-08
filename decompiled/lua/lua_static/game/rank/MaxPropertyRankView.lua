local MaxPropertyRankView = class("MaxPropertyRankView",
function()
    return PopupBaseView:create()
end)

-- key: 后台表 lordDetails.xml 中的数据 id
-- value: 对应的文本 dialog
local tblPropertyDialog = {
    ["46378"] = "113808", -- 步兵攻击
    ["46379"] = "113809", -- 步兵防御
    ["46380"] = "113810", -- 步兵生命
    ["46389"] = "113811", -- 骑兵攻击
    ["46390"] = "113812", -- 骑兵防御
    ["46391"] = "113813", -- 骑兵生命
    ["46397"] = "113814", -- 弓兵攻击
    ["46398"] = "113815", -- 弓兵防御
    ["46399"] = "113816", -- 弓兵生命
    ["46405"] = "113817", -- 车兵攻击
    ["46406"] = "113818", -- 车兵防御
    ["46407"] = "113819", -- 车兵生命
}

function MaxPropertyRankView:create(info)
    local view = MaxPropertyRankView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
    CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    Drequire("game.rank.MaxPropertyRankView_ui"):create(view, 0)
    if view:initView(info)then
        return view
    end
    return nil
end

function MaxPropertyRankView:initView(info)
    self.m_info = info
    dump(self.m_info,"MaxPropertyRankView:initView~~~")
    self.myRank = 0
    self.totalPlayerInRankView = 0

    self:initTouchLayer()

    self.ui.m_titleLabel:setString(info.title)

    self.ui.m_myRankLabel:setString(getLang("170902")) -- 170902=我的排名：
    self.ui.m_myRankNumLabel:setString("")
    self.ui.m_tNameLabel:setString(getLang("108101")) -- 108101=领主
    self.ui.m_tPowerLabel:setString(getLang("182072")) -- 182072=数据
    self.ui.m_tServerLabel:setString(getLang("102139")) -- 102139=奖励

    self.m_leftTime = 0
    self:updateUI()

    -- 解析奖励
    self.m_rewardTab = {}
    self.m_headFrameTab = {}

    local reward = CCCommonUtilsForLua:call("getPropByIdGroup", "extreme_leaderboard_reward", self.m_info.reward, "reward")
    local rwdTab = string.split(reward, "|")
    for i = 1, #rwdTab do
        local rwdItem = string.split(rwdTab[i], ";")
        if #rwdItem >= 2 then
            local rwdIdx = string.split(rwdItem[1], "-")
            if #rwdIdx >= 2 then
                self.m_rewardTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
            elseif #rwdIdx >= 1 then
                self.m_rewardTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
            end
        end
    end
    local statusStr = CCCommonUtilsForLua:call("getPropByIdGroup", "extreme_leaderboard_reward", self.m_info.reward, "frame")
    local statusTab = string.split(statusStr, "|")
    for i = 1, #statusTab do
        local statusItem = string.split(statusTab[i], ";")
        if #statusItem >= 2 then
            local statusIdx = string.split(statusItem[1], "-")
            if #statusIdx >= 2 then
                self.m_headFrameTab[i] = {left = tonumber(statusIdx[1]), right = tonumber(statusIdx[2]), statusId = statusItem[2]}
            elseif #statusIdx >= 1 then
                self.m_headFrameTab[i] = {left = tonumber(statusIdx[1]), right = tonumber(statusIdx[2]), statusId = statusItem[2]}
            end
        end
    end

    self.m_idx = 0
    self.isRequestingRwd = false

    self:getRankData()

    return true
end

function MaxPropertyRankView:getRankData()
    GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.rank.MaxPropertyRankCmd"):create(self.m_info.rankType)
    cmd:sendAndRelease()
end

function MaxPropertyRankView:rankDataSuccess(params)
    local tbl = dictToLuaTable(params)
    GameController:call("getInstance"):call("removeWaitInterface")
    dump(tbl, "MaxPropertyRankView:rankDataSuccess")
    self.m_leftTime = 0
    if tbl.endTime then
        local leftTime = (tbl.endTime / 1000) - LuaController:call("getWorldTime")
        if leftTime > 0 then
            self.m_leftTime = leftTime
        end
    end
    self:updateUI()

    self.myRank = 0
    self.totalPlayerInRankView = 0
    if not tbl.rankMap then
        LuaController:flyHint("", "", getLang("138130")) -- 138130=暂无记录
        return
    end

    local rankMap = tbl.rankMap

    -- 计算我的排名
    self.ui.m_myRankNumLabel:setString(getLang("169098")) -- 169098=未上榜

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
    for i, v in ipairs(rankMap) do
        if v.uid == uid then
            self.myRank = i
            self.ui.m_myRankNumLabel:setString(i) -- 170902=我的排名：
            break
        end
    end

    -- 前三名初始化
    local len = 3
    if #tbl.rankMap < 3 then
        len = #tbl.rankMap
    end

    for i = 1, 3 do
        self.ui["m_nameLabel" .. i]:setString("")
        self.ui["m_titleLabel" .. i]:setString("")
        self.ui["m_powerLabel" .. i]:setString("")
        self.ui["m_serverLabel" .. i]:setString("")
    end

    self._frontData = {}
    for i = 1, len do
        table.insert(self._frontData, tbl.rankMap[i])

        -- 玩家是否隐藏名字
        if tbl.rankMap[i].hideKing == "1" then
            self.ui["m_nameLabel" .. i]:setString(getLang("140473")) -- 140473=领主ID已隐藏
        else
            local str = tbl.rankMap[i].name
            if tbl.rankMap[i].allianceShortName and tbl.rankMap[i].allianceShortName ~= "" then
                str = "(" .. tbl.rankMap[i].allianceShortName .. ") " .. str
            end
            self.ui["m_nameLabel" .. i]:setString(str)
        end

        if tbl.rankMap[i].event and tblPropertyDialog[tbl.rankMap[i].event] then
            self.ui["m_titleLabel" .. i]:setString(getLang(tblPropertyDialog[tbl.rankMap[i].event]))
        else
            self.ui["m_titleLabel" .. i]:setString("")
        end
        self.ui["m_powerLabel" .. i]:setString("+" .. CC_ITOA(tbl.rankMap[i].val) .. "%")

        local str = nil
        if tbl.rankMap[i].hideKing == "1" then  -- 玩家是否隐藏联盟

        else
            str = getLang("138027") .. ": " -- 138027=王国
            if tbl.rankMap[i].serverId and tbl.rankMap[i].serverId ~= "" then
                str = str .. tbl.rankMap[i].serverId
            end
        end

        if str then
            self.ui["m_serverLabel" .. i]:setString(str)
        end

        self.ui["m_headNode" .. i]:removeAllChildren()

        local pic = tbl.rankMap[i].pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local picfraId = tbl.rankMap[i].picfraId
        if not picfraId then 
            picfraId = 0
        end

        local picVer = tbl.rankMap[i].picVer
        if not picVer then 
            picVer = 0
        end

        -- local head = CCLoadSprite:call("createSprite", pic)
        local head = CCCommonUtilsForLua:call("makeUserHeadIcon",tbl.rankMap[i].uid, pic, picfraId, picVer, 60)
        -- head:setScale(0.5)
        self.ui["m_headNode" .. i]:addChild(head)
    end

    if #rankMap > 3 then
        -- 为 cell 添加查看奖品的回调
        for i = 1, #rankMap do
            rankMap[i].callback = function() self:onRewardButtonClick(i) end
        end
        for i = 1, 3 do
            table.remove(rankMap, 1)
        end
        self.totalPlayerInRankView = #tbl.rankMap
        self.ui:setTableViewDataSource("m_listTableView", tbl.rankMap)
        self.curContentOffset = self.ui.m_listTableView:getContentOffset()
    else
        self.ui:setTableViewDataSource("m_listTableView", {})
    end


end

function MaxPropertyRankView:rankDataFail(params)
    GameController:call("getInstance"):call("removeWaitInterface")
end

function MaxPropertyRankView:onEnter()
    UIComponent:call("getInstance"):call("showPopupView", 1)

    self:onEnterFrame(0)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:onEnterFrame(dt)
    end, 1, false))

    local function onRewardBack(ref)
        if nil == ref then
            return
        end
        local idx = self.m_idx
        local rewardId = self:getRwardIdByIndex(idx)
        local frameID = self:getFrameIdByIndex(idx)
        if rewardId ~= ref:getCString() then
            return
        end
        if self.isRequestingRwd == false then
            return
        end
        self.m_idx = 0
        self.isRequestingRwd = false
        local arr = GlobalData:call("getCachedRewardData", rewardId)
        if nil ~= arr then
            arr = arrayToLuaTable(arr)
            Drequire("game.CommonPopup.RewardShowView_v2")
            local view = RewardShowView_v2.create(arr, getLang("105828", idx) .. getLang("138108"), frameID) -- 138108=奖励
            PopupViewController:call("addPopupView", view)
        end
    end
    local handler = self:registerHandler(onRewardBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

    local function callback1(pObj) self:rankDataSuccess(pObj) end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "RANK_DATA_SUCCESS")

    local function callback2(pObj) self:rankDataFail(pObj) end
    local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, "RANK_DATA_FAIL")
end

function MaxPropertyRankView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "RANK_DATA_SUCCESS")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "RANK_DATA_FAIL")
end

function MaxPropertyRankView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function MaxPropertyRankView:onEnterFrame(dt)
    if self.m_leftTime > 0 then
        self.m_leftTime = self.m_leftTime - dt
        self:updateUI()
    end
end

function MaxPropertyRankView:updateUI()
    if self.m_leftTime > 0 then
        self.ui.m_timeLabel:setString(getLang("182043", CC_SECTOA(self.m_leftTime)))
    else
        self.ui.m_timeLabel:setString("")
    end
end

function MaxPropertyRankView:onTouchBegan(x, y)
    self.touchType = nil
    if touchInside(self.ui.m_myRankLabel, x, y) or touchInside(self.ui.m_myRankNumLabel, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function MaxPropertyRankView:onTouchMoved(x, y)

end

function MaxPropertyRankView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_myRankLabel, x, y) or touchInside(self.ui.m_myRankNumLabel, x, y) then
        if self.myRank > 4 and self.totalPlayerInRankView > 2 and self.curContentOffset then
            local viewSize = self.ui.m_listTableView:getContentSize()
            local y = self.curContentOffset.y + (self.myRank - 4) * 92
            self.ui.m_listTableView:setContentOffset(CCPoint(0, y))
        end
    end
end

function MaxPropertyRankView:onClickPicBtn1(pSender, event)
    self:picClick(1)
end

function MaxPropertyRankView:onClickPicBtn2(pSender, event)
    self:picClick(2)
end

function MaxPropertyRankView:onClickPicBtn3(pSender, event)
    self:picClick(3)
end

function MaxPropertyRankView:picClick(idx)
    if self._frontData[idx] then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        dict:setObject(CCString:create(self._frontData[idx].uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end

function MaxPropertyRankView:onRewardButton1Click(pSender, event)
    self:onRewardButtonClick(1)
end

function MaxPropertyRankView:onRewardButton2Click(pSender, event)
    self:onRewardButtonClick(2)
end

function MaxPropertyRankView:onRewardButton3Click(pSender, event)
    self:onRewardButtonClick(3)
end

function MaxPropertyRankView:onRewardButtonClick(idx)
    local rewardId = self:getRwardIdByIndex(idx)
    local frameID = self:getFrameIdByIndex(idx)
    local arr = GlobalData:call("getCachedRewardData", rewardId)
    if nil == arr then
        self.m_idx = idx
        self.isRequestingRwd = true
        GlobalData:call("requestRewardData", rewardId)
    else
        self.m_idx = 0
        self.isRequestingRwd = false
        arr = arrayToLuaTable(arr)
        Drequire("game.CommonPopup.RewardShowView_v2")
        local view = RewardShowView_v2.create(arr, getLang("105828", idx) .. getLang("138108"), frameID) -- 105828=第{0}名 138108=奖励
        PopupViewController:call("addPopupView", view)
    end
end

function MaxPropertyRankView:getRwardIdByIndex(idx)
    for i = 1, #self.m_rewardTab do
        local tab = self.m_rewardTab[i]
        if tab.left <= idx and idx <= tab.right then
            return tab.rewardId
        end
    end
    return ""
end

function MaxPropertyRankView:getFrameIdByIndex(idx)
    for i = 1, #self.m_headFrameTab do
        local tab = self.m_headFrameTab[i]
        if tab.left <= idx and idx <= tab.right then
            return CCCommonUtilsForLua:getPropById(tab.statusId, "frameID")
        end
    end
    return ""
end

return MaxPropertyRankView