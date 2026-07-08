local TradeCaravanAtkHistoryCell = class("TradeCaravanAtkHistoryCell", function()
    return cc.Layer:create()
end)

function TradeCaravanAtkHistoryCell:create()
	local view = TradeCaravanAtkHistoryCell.new()
    Drequire("game.TradeCaravan.TradeCaravanAtkHistoryCell_ui"):create(view)
    view:initView()
	return view
end

function TradeCaravanAtkHistoryCell:ctor()
    
end

function TradeCaravanAtkHistoryCell:onEnter()
    registerScriptObserver(self, self.refreshRewardCallBack, "TradeCaravanAtkHistoryCell_refreshReward")
end

function TradeCaravanAtkHistoryCell:onExit()
    unregisterScriptObserver(self, "TradeCaravanAtkHistoryCell_refreshReward")
end

function TradeCaravanAtkHistoryCell:refreshRewardCallBack()
    if self.m_info.data.success == "0" then
        return
    end
    local rewardData = self.m_info.view:getRewardData()
    if rewardData then
        self:refreshReward(rewardData)
    end
end

function TradeCaravanAtkHistoryCell:initView()
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
end

function TradeCaravanAtkHistoryCell:refreshCell(info, index)
    self.m_info = info
    self.m_index = index + 1
    self.ui.m_btnReport:setVisible(info.isSelf)
    self:addTroopNode(info.data)
    self:refreshPlayerNode(info.data)
    self.ui.m_lbText3:setString(self.m_ctrl:getTimeString(info.data.time))

    if info.data.success == "1" then
        self.ui.m_nodeList:removeAllChildren()
        self.m_setReward = false
        local rewardData = self.m_info.view:getRewardData()
        if rewardData then
            self:refreshReward(rewardData)
        end
    end
    self.ui.m_spWin:setSpriteFrame(info.data.success == "1" and CCLoadSprite:call("getSF", "TradeCaravan_win.png") or CCLoadSprite:call("getSF", "TradeCaravan_lose.png"))
end

function TradeCaravanAtkHistoryCell:refreshReward(rewardData)
    if not self.m_info then
        return
    end

    if self.m_setReward then
        return
    end

    if not self.m_info.data.robbedGrids then
        self.m_info.data.robbedGrids = ""
    end
    local temp_array = string.split(self.m_info.data.robbedGrids, ";")
    local rob_map = {}
    for index, value in ipairs(temp_array) do
        rob_map[atoi(value)] = true
    end

    self.m_rewardArray = {}
    for i=2,3 do
        local array = rewardData[i]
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

    local width = self.ui.m_nodeList:getContentSize().width
    local tn = utils.getMultiRewardNode(self.m_rewardArray,{width,"icon_kuang.png",
    100,100,0.8,{cc.c3b(255, 255, 255),18},0})
    self.ui.m_nodeList:addChild(tn)
    tn:setViewSize(self.ui.m_nodeList:getContentSize())

    self.m_setReward = true
end

function TradeCaravanAtkHistoryCell:addTroopNode(data)
    if self.m_troopNode then
        return
    end
    local node = Drequire("game.TradeCaravan.TradeCaravanTroopNode2"):create(data)
    self.ui.m_nodeTroop:addChild(node)
    self.m_troopNode = node
end

function TradeCaravanAtkHistoryCell:refreshPlayerNode(info)
    local allname = ""
    local name = info.ownerName or ""
    if info.sid then
        allname = "#"..info.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end

    self.ui.m_text1:setString(name .. "\n" .. allname)

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.attackerUid, info.pic, info.picfraId, info.picVer, 95)
    self.ui.m_headNode:addChild(head)
end

function TradeCaravanAtkHistoryCell:onClickReport()
    if self.m_info and self.m_info.data.mailId then
        local uid = self.m_info.data.mailId
        self.m_ctrl:saveMailId(uid, self.m_info.view.m_data.configId)
        local mailInfo = MailController:call("getMailInfoByMailUid", uid)
        if mailInfo then
            MailController:call("showMailPopupFromAnroid", mailInfo)
        else
            self.m_ctrl:requestMail(uid)
        end
    end
end

return TradeCaravanAtkHistoryCell