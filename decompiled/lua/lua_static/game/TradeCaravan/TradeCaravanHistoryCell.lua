local TradeCaravanHistoryCell = class("TradeCaravanHistoryCell", function()
    return cc.Layer:create()
end)

function TradeCaravanHistoryCell:create()
	local view = TradeCaravanHistoryCell.new()
    Drequire("game.TradeCaravan.TradeCaravanHistoryCell_ui"):create(view)
    view:initView()
	return view
end

function TradeCaravanHistoryCell:ctor()
    
end

function TradeCaravanHistoryCell:initView()
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
end

function TradeCaravanHistoryCell:onEnter()
    registerScriptObserver(self, self.getRewardDetailBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function TradeCaravanHistoryCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function TradeCaravanHistoryCell:getRewardDetailBack()
    self:setRewardData()
end

function TradeCaravanHistoryCell:refreshCell(info, index)
    self.m_info = info
    self.m_index = index + 1
    if info.tab == 1 then
        self.ui.m_node1:setVisible(true)
        self.ui.m_node2:setVisible(false)
        self:addRewardNode(info.tab, info.data, false)
        self:refreshCaravanUI(info.tab, info.data)
        self:setTime(info.tab, info.data.arriveTime)
    else
        self.ui.m_node2:setVisible(true)
        self.ui.m_node1:setVisible(false)
        self:refreshCaravanUI(info.tab, info.data)
        self:setTime(info.tab, info.data.insertTime)
        self.ui.m_lbLostTitle:setVisible(false)
        self.ui.m_lbLost:setVisible(false)
        self.ui.m_lbDes:setVisible(false)
        self.ui.m_nodeReward2:removeAllChildren()
        if info.data.result == "0" then
            self.ui.m_lbLostTitle:setVisible(true)
            self.ui.m_lbLost:setVisible(true)
            self.ui.m_lbLostTitle:setString(getLang("53109922"))
            self.ui.m_lbLost:setString(getLang("53109923"))
        else
            self:setRewardData()
            self.ui.m_lbDes:setString(getLang("53110006", self:setPlayerStr(info.data)))
        end
    end
end

function TradeCaravanHistoryCell:setPlayerStr(info)
    local allname = ""
    local name = info.ownerName or ""
    if info.sid then
        allname = "#"..info.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end

    name = name .. allname
    return name
end

function TradeCaravanHistoryCell:addRewardNode(tab, data, isGrid)
    if self["m_rewardNode"..tab] then
        self["m_rewardNode"..tab]:setRewardData(data)
        return
    end
    local rewardNode = Drequire("game.TradeCaravan.TradeCaravanTroopRewardNode"):create()
    self.ui["m_nodeReward"..tab]:addChild(rewardNode)
    local sizeData = {
        width = 80,
        height = 80,
        cellScale = 0.7
    }
    rewardNode:setNodeContentSize(self.ui["m_nodeReward"..tab]:getContentSize(), isGrid, sizeData)
    self["m_rewardNode"..tab] = rewardNode
    self["m_rewardNode"..tab]:setRewardData(data)
end

function TradeCaravanHistoryCell:refreshCaravanUI(tab, data)
    local car_config = self.m_ctrl:getCaravanConfigById(data.configId)
    local config = self.m_ctrl:getCaravanTextureConfig()[tonumber(car_config.color)]
    self.ui["m_spBg"..tab]:setSpriteFrame(CCLoadSprite:call("getSF", config.bg2))
    self.ui["m_spPeople"..tab]:setSpriteFrame(CCLoadSprite:call("getSF", config.people))
    self.ui["m_spIcon"..tab]:setSpriteFrame(CCLoadSprite:call("getSF", config.icon))
    self.ui["m_lbSparName"..tab]:setString(getLang(config.spar_name))
    local color = self.m_ctrl:getColorByCarType(atoi(car_config.color))
    self.ui["m_lbSparName"..tab]:setColor(color)
end

function TradeCaravanHistoryCell:setTime(tab, time)
    local index = 1
    if tab == 2 then
        index = 3
    end
    local x = self.ui["m_lb"..index]:getPositionX()
    local width = self.ui["m_lb"..index]:getContentSize().width
    self.ui["m_lb"..(index+1)]:setPositionX(x + width)
    self.ui["m_lb"..(index+1)]:setString(self.m_ctrl:getTimeString(time))
end

function TradeCaravanHistoryCell:setRewardData()
    if not self.m_info or self.m_info.tab == 1 then
        return
    end
    local data = self.m_info.data
    local temp_map = {}
    local rewardArr = {}
    for i=1,3 do
        local reward = data["reward" .. i] or data["rewardId" .. i]
        if reward and reward ~= "" then
            local rwd = GlobalData:call("getCachedRewardData", reward)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr, reward)
            else
                temp_map[i] = rwdData
            end
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
        return
    end

    local robbedGridIdx = data.robbedGridIdx or ""
    local temp_array = string.split(robbedGridIdx, ";")
    local rob_map = {}
    for index, value in ipairs(temp_array) do
        rob_map[atoi(value)] = true
    end

    self.m_rewardArray = {}
    for i=1,3 do
        local array = temp_map[i]
        if array then
            for index, value in ipairs(array) do
                if i == 2 then
                    local clone = clone(value)
                    clone.value.num = atoi(value.value.num) * self.m_ctrl:getRobRatio()
                    table.insert(self.m_rewardArray, clone)
                elseif i == 3 then
                    if rob_map[index] then
                        table.insert(self.m_rewardArray, value)
                    end
                end
            end
        end
    end

    self.ui.m_nodeReward2:removeAllChildren()
    local width = self.ui.m_nodeReward2:getContentSize().width
    local tn = utils.getMultiRewardNode(self.m_rewardArray,{width,"icon_kuang.png",
    80,80,0.75,{cc.c3b(255, 255, 255),18},0})
    self.ui.m_nodeReward2:addChild(tn)
    tn:setViewSize(self.ui.m_nodeReward2:getContentSize())
end

function TradeCaravanHistoryCell:onClickReport1()
    local data = self.m_info.data
    self.m_info.view:call("closeSelf")
    local view = Drequire("game.TradeCaravan.TradeCaravanDetailCarView"):create(data, true, true)
    PopupViewController:addPopupInView(view)
end

function TradeCaravanHistoryCell:onClickReport2()
    if self.m_info and self.m_info.data.mailId then
        local uid = self.m_info.data.mailId
        -- PopupViewController:call("removeLastPopupView")
        self.m_info.view:call("closeSelf")
        local mailInfo = MailController:call("getMailInfoByMailUid", uid)
        self.m_ctrl:saveMailId(uid, self.m_info.data.configId)
        if mailInfo then
            MailController:call("showMailPopupFromAnroid", mailInfo)
        else
            self.m_ctrl:requestMail(uid)
        end
    end
end

return TradeCaravanHistoryCell