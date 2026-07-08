local QueenWorldCupTeamDetailCell =class("QueenWorldCupTeamDetailCell",
    function()
        return cc.Layer:create()
    end
)

QueenWorldCupTeamDetailCell.__index = QueenWorldCupTeamDetailCell

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupTeamDetailCell:create(idx)
    local ret = QueenWorldCupTeamDetailCell.new()
    require("game.QueenWorldCup.QueenWorldCupTeamDetailCell_ui"):create(ret)
    return ret
end

function QueenWorldCupTeamDetailCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_lblKingId:setString(tostring(info.sid))
    self.ui.m_lblNickName:setString(tostring(info.name))
    self.ui.m_lblPower:setString(tostring(info.power))
    self.ui.m_btnRemove:setVisible(tonumber(self.info.op) == QUEENWORLDCUPTEAMMEMBEROP.REMOVE)
    self.ui.m_btnTransfer:setVisible(tonumber(self.info.op) == QUEENWORLDCUPTEAMMEMBEROP.TRANSFER)
    self.ui.m_btnAgree:setVisible(tonumber(self.info.op) == QUEENWORLDCUPTEAMMEMBEROP.AGREE)
end

function QueenWorldCupTeamDetailCell:onClickRemove()
	qwcCtl:requestData(QUEENWORLDCUPCMD.REMOVE, {teamUUID = self.info.tuuid, removeUid = self.info.uid})
end

function QueenWorldCupTeamDetailCell:onClickTransfer()
	qwcCtl:requestData(QUEENWORLDCUPCMD.TRANSFER, {teamUUID = self.info.tuuid, transferUid = self.info.uid})
end

function QueenWorldCupTeamDetailCell:onClickAgree()
	qwcCtl:requestData(QUEENWORLDCUPCMD.AGREE, {teamUUID = self.info.tuuid, agreeUid = self.info.uid})
end

function QueenWorldCupTeamDetailCell:onEnterFrame()

end

function QueenWorldCupTeamDetailCell:onEnter()
    
end

function QueenWorldCupTeamDetailCell:onExit()
    
end

return QueenWorldCupTeamDetailCell
