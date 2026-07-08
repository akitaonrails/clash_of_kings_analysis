local RechargeLegendRankView = class("RechargeLegendRankView",PopupBaseView)

-- local rankConfigClass = require("game.CommonPopup.commonRank.CommonRankConfig")
-- local RechargeLegendRankConfig = class("RechargeLegendRankConfig",rankConfigClass)
-- function RechargeLegendRankConfig:create(configId, rankName, tag)
--     local obj = rankConfigClass.new()
--     obj.rankName = rankName
--     obj.tag = tag
--     obj.getRefreshDialog = self.getRefreshDialog
--     obj:loadConfig(configId, "ranking_display")
--     return obj
-- end

-- function RechargeLegendRankConfig:getRefreshDialog(  )
--     return ""
-- end


local CommonRankViewClass = require("game.CommonPopup.commonRank.CommonRankView")
local RechargeLegendRankViewImpl = class("RechargeLegendRankViewImpl",CommonRankViewClass)

function RechargeLegendRankViewImpl:createWithConfigId(configId, rankName, viewSize)
    local config = Drequire("game.CommonPopup.commonRank.CommonRankConfig"):create(configId, rankName)
    
    local view = CommonRankViewClass.new(config)
    -- view.createTitleCellData = self.createTitleCellData
    view.setScoreTxt = self.setScoreTxt
    view.parseRewardId = self.parseRewardId
    view.getRewardDataAndOpenView = self.getRewardDataAndOpenView
    view.find_real_tool = self.find_real_tool
    Drequire("game.CommonPopup.commonRank.CommonRankView_ui"):create(view, 0, viewSize)
    if view:initView() then

        view:setScoreTxt()
        return view
    end
end

function RechargeLegendRankViewImpl:parseRewardId(  )
    if not self.m_rewardIdTab then
        self.m_rewardIdTab = {}     
        local xmlName = self.config:getRewardTbl()
        local equipRewardId = self.config:getRewardId()

        if self.config:getRankName() == "general" then
            local rewardId = self:getPhaseRewardId()
            if rewardId then
                equipRewardId = rewardId
            end
        end

        local reward = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, equipRewardId, "reward")
        local rwdTab = string.split(reward, "|")
        for i = 1, #rwdTab do
            local rwdItem = string.split(rwdTab[i], ";")
            if #rwdItem >= 2 then
                local rwdIdx = string.split(rwdItem[1], "-")
                if #rwdIdx >= 2 then
                    self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = self:find_real_tool(rwdItem[2],i)}
                elseif #rwdIdx >= 1 then
                    self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = self:find_real_tool(rwdItem[2],i)}
                end
            end
        end
    end
end

function RechargeLegendRankViewImpl:find_real_tool( rwdId , which_idx)
    if string.find(rwdId,',') then
        local tv = string.split(rwdId,',')
        local real = nil
        for _,v in ipairs(tv) do
            if not string.find(v,"_fake") then
                real = v
            else
                self.m_fake_reward = self.m_fake_reward or {}
                self.m_fake_reward[which_idx] = self.m_fake_reward[which_idx] or {}
                table.insert(self.m_fake_reward[which_idx],string.findNumWithPattern(v,"%d+_fake"))
            end
        end

        if real then
            return real
        end
    end
    return rwdId
end

function RechargeLegendRankViewImpl:getRewardDataAndOpenView(  )
    local myRank = self.myRank or 0
    local idx = self.m_idx or 1
    local found = false
    local index = 0
    local rewardTab = {}
    if myRank > 0 then
        for i = 1, #(self.m_rewardIdTab or {}) do
            local left = self.m_rewardIdTab[i].left
            local right = self.m_rewardIdTab[i].right
            if left <= myRank and myRank <= right then
                if idx == myRank then
                    found = true
                    index = #rewardTab
                end

                local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. myRank .. ")"
                rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
                if self.m_fake_reward and self.m_fake_reward[i] then
                    for i2,v2 in ipairs(self.m_fake_reward[i]) do
                        table.insert(rewardTab,{value={id=v2,num="1"},type="7"})
                    end
                end

                local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
                local rwdData = arrayToLuaTable(rwd)
                for _, v in pairs(rwdData) do
                    rewardTab[#rewardTab + 1] = v
                end
                break
            end
        end
    end
    for i = 1, #(self.m_rewardIdTab or {}) do
        local left = self.m_rewardIdTab[i].left
        local right = self.m_rewardIdTab[i].right
        if not found then
            if left <= idx and idx <= right then
                found = true
                index = #rewardTab
            end
        end

        local titleStr = ""
        if left ~= right then
            titleStr = getLang("221119", tostring(left), tostring(right))
        else
            titleStr = getLang("221121", tostring(left))
        end
        rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}

        if self.m_fake_reward and self.m_fake_reward[i] then
            for i2,v2 in ipairs(self.m_fake_reward[i]) do
                table.insert(rewardTab,{value={id=v2,num="1"},type="7"})
            end
        end

        local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
        local rwdData = arrayToLuaTable(rwd)
        for _, v in pairs(rwdData) do
            rewardTab[#rewardTab + 1] = v
        end
    end

    local titleName = getLang(self.config:getRewardTitle())
    local tipsDes = getLang(self.config:getRewardTips() or "221122")
    self:showRewardView(rewardTab, index, titleName, tipsDes)

end

function RechargeLegendRankViewImpl:setScoreTxt()
    local scoreDialogId = self.config:getScoreDescDialog()
    if not string.isNilOrEmpty(scoreDialogId) then
        self.ui.m_scoreDescLabel:setVisible(true)
        self.ui.m_scoreDescLabel:setString(getLang(tostring(scoreDialogId),
            unpack(RechargeLegendController:getRankLimit(self.config.rankName))))
    else
        self.ui.m_scoreDescLabel:setVisible(false)
    end
end

function RechargeLegendRankViewImpl:createTitleCellData()
    local titleInfo = string.split(self.config:getColumnTitle() or "108101;182091;102139", ";")
    local dialogId1 = titleInfo[1] or "108101" -- 108101=领主
    local dialogId2 = titleInfo[2] or "182091" -- 182091=本期积分
    local dialogId3 = titleInfo[3] or "102139" -- 102139=奖励
    local dialogTips = self.config:getRefreshDialog()

    dump(self.config,"self.config is,,,,")

    local titleCellData = {
        type = 3,
        parent = self,
        data = {
            name = getLang(dialogId1),
            power = getLang(dialogId2),
            server = getLang(dialogId3),
            -- tips = getLang(dialogTips),
            tips = getLang(dialogTips,unpack(RechargeLegendController:getRankTipConfig(self.config.rankName))),
        }
    }
    return titleCellData
end

function RechargeLegendRankView:create()
    local view = RechargeLegendRankView.new()
    Drequire("game.RechargeLegend.RechargeLegendRankView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function RechargeLegendRankView:initView()
    self:onClickGlobalRankBtn()
    return true
end

function RechargeLegendRankView:onEnter()
    self:setTitleName(getLang("140477"))
    local function callback()
        self:updateUI()
    end
    local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_EQUIPMENT_RANK_DATA")
end

function RechargeLegendRankView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_EQUIPMENT_RANK_DATA")
end

function RechargeLegendRankView:onClickGlobalRankBtn()
    local isFunOpen = CCCommonUtilsForLua:isFunOpenByKey("alliance_recharge_rank")
    local gmFlag = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gmFlag")
    if not isFunOpen and gmFlag ~= 1 and gmFlag ~= 10 then
        LuaController:flyHint("", "", getLang("146313")) -- 146313=功能暂未开放，敬请期待！
        assert(false)
        return
    end

    self:toggleIdx(1)
    -- self.ui.m_globalRankBtn:setEnabled(false)
    -- self.ui.m_localRankBtn:setEnabled(true)
    -- -- self.ui.m_rankNode:removeAllChildren()

    -- local winSize = self.ui.m_rankNode:getContentSize()
    -- local node = Drequire("game.RechargeLegend.RechargeLegendRankNode"):create(1, winSize)
    -- node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
    -- self.ui.m_rankNode:addChild(node)
end

function RechargeLegendRankView:onClickLocalRankBtn()
    self:toggleIdx(2)
    -- self.ui.m_globalRankBtn:setEnabled(true)
    -- self.ui.m_localRankBtn:setEnabled(false)
    -- -- self.ui.m_rankNode:removeAllChildren()

    -- local winSize = self.ui.m_rankNode:getContentSize()
    -- local node = Drequire("game.RechargeLegend.RechargeLegendRankNode"):create(2, winSize)
    -- node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
    -- self.ui.m_rankNode:addChild(node)
end

function RechargeLegendRankView:toggleIdx( idx )
    local switchs = self.m_switchs
    if not switchs then
        switchs = {self.ui.m_globalRankBtn,self.ui.m_localRankBtn}
        self.m_switchs = switchs
    end

    self:getRankComp(idx)


    for i,v in ipairs(switchs) do
        v:setEnabled( i ~= idx )

        local r = self.m_rankComps[i]

        if r then
            r:setVisible(i == idx)
        end
    end
end

function RechargeLegendRankView:getRankComp( rType )
    rType = rType or 1
    self.m_rankComps =  self.m_rankComps or {}
    local r = self.m_rankComps[rType]
    if not r then
        local r_config = self:getRankConfig(rType)
        local pa = self.ui.m_rankNode
        local winSize = pa:getContentSize()
        r = RechargeLegendRankViewImpl:createWithConfigId(r_config.id, r_config.name, winSize)
        -- if rType == 2 then
        --     r = cc.Node:create()
        -- end
        pa:addChild(r)
        self.m_rankComps[rType] = r
    end
    return r
end

function RechargeLegendRankView:getRankConfig( rType )
    local r = self.m_rankConfig
    if not r then
        r = {
            {
                name = "pay_total_alliance_gold",
                id = "35366007",
                title = "182045"
            },
            {
                name = "pay_total_alliance_people_num",
                id = "35366008",
                title = "182044"
            },
        }
        self.m_rankConfig = r
    end
    return r[rType]
end

return RechargeLegendRankView
