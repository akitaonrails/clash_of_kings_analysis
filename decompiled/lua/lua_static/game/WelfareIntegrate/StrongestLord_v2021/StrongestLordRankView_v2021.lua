--[[
    StrongestLordRankView_v2021
    最强领主排行
]]

local StrongestLordRankView_v2021 = class('StrongestLordRankView_v2021', PopupBaseView)

function StrongestLordRankView_v2021:create(rankType)
    CCLoadSprite:call("loadDynamicResourceByName", "Epoch_face")
    local view = StrongestLordRankView_v2021.new()
     Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankView_v2021_ui"):create(view, 0)
     if view:initView(rankType) then
         return view
     end
end

function StrongestLordRankView_v2021:initView(rankType)
    self.m_controller = require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021").getInstance()
    self.m_rankType = rankType
    self:refreshView(rankType)
    return true
end

function StrongestLordRankView_v2021:refreshView(rankType)
    self.ui.m_rankNode:removeAllChildren()

    --[[
        cmd                 scoreNew.rank
            传入 
                type        活动类型 1普通活动 2进阶活动
        
            返回数据
                rank        我的排名    -1表示没有上排行榜
                ranks       排行榜信息 SFSArray
                            uid         用户id
                            serverId    服务器id
                            score       积分
                            actType     活动类型 1普通活动 2进阶活动
                            rank        排名
                            u_info      SFSObject 通用排行榜信息 可以参考其他排行榜解析这个字段
    ]]

    local winSize = self.ui.m_rankNode:getContentSize()
    local params = {
        protocol  = "scoreNew.rank",
        type = tostring(rankType),
        viewType = 1,
        viewSize = winSize,
        pageSize = 200,
        selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid"),
        refreshDialog = "52095557",
    }
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
    self.m_rankViewNode = rankView:create(params)

    -- 重写一下获取排名奖励的逻辑
    self.m_rankViewNode.getRewardDataAndOpenView = function (this)
        if not self.m_rankArr then
            return
        end

        local rankIndex = self.m_rankViewNode.m_idx or 1
        local cellIndex = 0
        for index, value in ipairs(self.m_rankArr) do
            if value.type == 1000 and value.startRank <= rankIndex and value.endRank >= rankIndex then
                cellIndex = index-1
                break
            end
        end
        local view = Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankRewardView_v2021"):create(self.m_rankArr, cellIndex, getLang("350405"))
        PopupViewController:call("addPopupView", view)
    end
    self.m_rankViewNode.ui.m_serchNode:setVisible(false)
    self.m_rankViewNode:setPhaseButtonVisible(false)
    self.m_rankViewNode:setPosition(cc.p(0, winSize.height - self.m_rankViewNode:getContentSize().height))
    self.ui.m_rankNode:addChild(self.m_rankViewNode)
end

function StrongestLordRankView_v2021:updateRewardData()
    if self.m_waitRequest then
        local finalRankArr = {}
        for index, value in ipairs(self.m_originRankArr) do
            table.insert(finalRankArr, {
                startRank = value.startRank,
                endRank   = value.endRank,
                -- rewardId  = tempArr[2],
                type      = 1000,
            })

            local rwd = GlobalData:call("getCachedRewardData", value.rewardId)
            if rwd then
                local rwdData = arrayToLuaTable(rwd)
                for _, data in ipairs(rwdData) do
                    table.insert(finalRankArr, data)
                end
            end

            self.m_rankArr = finalRankArr
            self.m_waitRequest = false
        end
        return
    end

    if not self.m_rankArr then
        local rankData = self.m_rankViewNode.ctl:getRankDataByGroup(self.m_rankViewNode.config:getRankGroupType())
        local rankReward = rankData and rankData.rankReward or nil
        local rankIndex = self.m_rankViewNode.m_idx or 1
        local cellIndex = 0

        if rankReward then
            -- "1-1;43003952|2-2;43003952|3-3;43003952|4-10;43003952|11-20;43003952|21-50;43003952|51-100;43003952"
            local rankRewardStrArr = string.split(rankReward, "|")
            local finalRankArr = {}
            local requestArr = {}
            local requestMap = {}
            self.m_originRankArr = {}

            for index, value in ipairs(rankRewardStrArr) do
                local tempArr = string.split(value, ";")
                local rankStrArr = string.split(tempArr[1], "-")

                table.insert(self.m_originRankArr, {
                    startRank = atoi(rankStrArr[1]),
                    endRank   = atoi(rankStrArr[2]),
                    rewardId  = tempArr[2],
                    type      = 1000,
                })

                table.insert(finalRankArr, {
                    startRank = atoi(rankStrArr[1]),
                    endRank   = atoi(rankStrArr[2]),
                    -- rewardId  = tempArr[2],
                    type      = 1000,
                })

                local rwd = GlobalData:call("getCachedRewardData", tempArr[2])
                if rwd == nil then
                    if not requestMap[tempArr[2]] then
                        requestMap[tempArr[2]] = true
                        table.insert(requestArr, tempArr[2])
                    end
                else
                    local rwdData = arrayToLuaTable(rwd)
                    for _, data in ipairs(rwdData) do
                        table.insert(finalRankArr, data)
                    end
                end
            end

            if #requestArr > 0 and not self.m_waitRequest then
                self.m_waitRequest = true
                GlobalData:call("shared"):call("requestMultiRewardData", requestArr)
            else
                self.m_rankArr = finalRankArr
                self.m_waitRequest = false
            end
        end
    end
end

function StrongestLordRankView_v2021:onEnter()
    if self.m_rankType == 1 then
        self:setTitleName(string.format("%s(%s)", getLang("108100"), getLang("194005"))) -- 194005=初级 108100=排行榜
    else
        self:setTitleName(string.format("%s(%s)", getLang("108100"), getLang("194007"))) -- 194007=进阶 108100=排行榜
    end
    registerScriptObserver(self, self.updateRewardData, "msg.CommonRankView.getLocalPlayerRank")
    registerScriptObserver(self, self.updateRewardData, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function StrongestLordRankView_v2021:onExit()
    unregisterScriptObserver(self, "msg.CommonRankView.getLocalPlayerRank")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

return StrongestLordRankView_v2021