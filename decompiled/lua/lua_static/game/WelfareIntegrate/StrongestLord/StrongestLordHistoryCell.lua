--[[
    StrongestLordHistoryCell
    最强领主活动-历史记录
]]

local StrongestLordHistoryCell = class("StrongestLordHistoryCell", cc.Layer)

function StrongestLordHistoryCell:create(info, type)
    local view = StrongestLordHistoryCell.new()
    Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordHistoryCell_ui"):create(view)
    if view:initView(info, type) then
        return view
    end

    return nil
end

function StrongestLordHistoryCell:onEnter()
end

function StrongestLordHistoryCell:onExit()
end

function StrongestLordHistoryCell:initView(info, type)
    self.m_info = info
    self.m_type = type
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnHistory, _lang("105836"))
    self:setData(self.m_info)
    return true
end

function StrongestLordHistoryCell:setData(info)
    self.m_info = info
    local rank = atoi(self.m_info["rank"])
    self.ui.m_line:setVisible(false)
    self.ui.m_renderBg2:setVisible(false)
    self.ui.m_renderBg1:setVisible(false)
    self.ui.m_titleNode:setVisible(false)
    self.ui.m_rNode:setVisible(false)
    self.ui.m_numLabel:setString("")
    self.ui.m_nameTxt:setString("")
    self.ui.m_titleTxt:setString("")
    self.ui.m_timeTxt:setString("")
    self.ui.m_btnHistory:setVisible(false)
    self.ui.m_titleTxt:setPositionX(0)
    if self.m_info["history"] then
        self.ui.m_btnHistory:setVisible(true)
    elseif self.m_info["time"] then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_titleTxt:setPositionX(-15)
        local time = self.m_info["time"]/1000
        self.ui.m_timeTxt:setString(CCCommonUtilsForLua:call("timeStampToYMD", time))
        self.ui.m_titleTxt:setString(_lang("105827"))
    elseif self.m_info["round"] then
        self.ui.m_titleNode:setVisible(true)
        local round = self.m_info["round"]
        local numStr = _lang_1("105826", round)
        self.ui.m_titleTxt:setString(numStr)
        self.ui.m_numLabel:setString("")
        self.ui.m_nameTxt:setString("")
    else
        self.ui.m_rNode:setVisible(true)
        self.ui.m_numLabel:setString("")
        self.ui.m_rankNode:removeAllChildren()
        self.ui.m_allianceNode:removeAllChildren()
        self.ui.m_renderBg2:setVisible(false)
        self.ui.m_renderBg1:setVisible(false)
        self.ui.m_line:setVisible(false)
        self.ui.m_nameTxt:setColor(cc.c3b(201,188,149))
        self.ui.m_allianceTxt:setColor(cc.c3b(173,164,154))
        if self.m_info["totalRank"] then
            self.ui.m_renderBg1:setVisible(true);
            self.ui.m_renderBg2:setVisible(true);
            local spr = CCLoadSprite:call("createSprite", string.format("Alliance_Ranking%d.png",rank+1))
            self.ui.m_rankNode:addChild(spr);
            self.ui.m_nameTxt:setColor(cc.c3b(255,201,0))
            self.ui.m_allianceTxt:setColor(cc.c3b(216,168,107))
        else
            self.ui.m_numLabel:setString(CC_ITOA(rank))
            self.ui.m_line:setVisible(true)
        end

        local allianceAbbr = self.m_info["allianceAbbr"]
        if self.m_info["abbr"] then
            allianceAbbr = mself.m_info["abbr"]
        end
        local nameStr = ""
        if allianceAbbr and allianceAbbr ~= "" then
            nameStr = string.format("(%s)", allianceAbbr)
        end
        nameStr = nameStr..(self.m_info["name"] or "")
        if self.m_info["serverId"] then
            nameStr = string.format("%s#%s", nameStr, self.m_info["serverId"])
        end
        self.ui.m_nameTxt:setString(nameStr)
    end
end

function StrongestLordHistoryCell:onClickHistory()
    local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordHistoryView"):create(1)
    if view then
        PopupViewController:addPopupView(view)
    end
end

return StrongestLordHistoryCell