local QueenWorldCupJoinTeamCell = class("QueenWorldCupJoinTeamCell", function()
    return cc.Layer:create()
end)

QueenWorldCupJoinTeamCell.__index = QueenWorldCupJoinTeamCell

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupJoinTeamCell:create()
    local cell = QueenWorldCupJoinTeamCell.new()
    Drequire("game.QueenWorldCup.QueenWorldCupJoinTeamCell_ui"):create(cell, 0)
    return cell
end

function QueenWorldCupJoinTeamCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnJoin, _lang("103741"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecall, _lang("103742"))
    if self.info.cellType == QUEENWORLDCUPTEAMCELLTYPE.INFO then
        self.ui.m_btnJoin:setVisible(true)
        self.ui.m_bg1:setVisible(true)
    else
        self.ui.m_btnRecall:setVisible(true)
        self.ui.m_bg2:setVisible(true)
        self.ui.m_nodeCenter:setPositionX(280)
        self.ui.m_nodeRight:setPositionX(480)
    end
    self.ui.m_lblTeamName:setString(self.info.tname)
    self.ui.m_lblLeader:setString(self.info.tname)
    self.ui.m_memberNum:setString(self.info.memberNum .. "/" .. self.info.memberNum)
    self.ui.m_lblLan:setString(self.info.country)
    self.ui.m_lblPower:setString(tostring(self.info.power))
end

-- 加入队伍，打开队伍详情
function QueenWorldCupJoinTeamCell:onClickJoin()
	-- qwcCtl:gotoNaitonalWarServerMap()
end

-- 撤回申请
function QueenWorldCupJoinTeamCell:onClickRecall()
	qwcCtl:requestData(QUEENWORLDCUPCMD.DISAPPLY, {teamUUID = self.m_info.teamUUID})
end

return QueenWorldCupJoinTeamCell