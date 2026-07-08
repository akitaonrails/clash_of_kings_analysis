--厉兵秣马活动  积分详情cell

local TroopsTranningScoreCell = class("TroopsTranningScoreCell", function()
    return CCTableViewCell:new() 
end)

function TroopsTranningScoreCell:create()
    local view = TroopsTranningScoreCell.new()
     Drequire("game.troopsTranningRank.TroopsTranningScoreCell_ui"):create(view, 0)
    return view
end
function TroopsTranningScoreCell:refreshCell( info, idx )

    self.goParam = info.goParam
    self.ui.m_lbDesc:setString(info.title)
     self.ui.m_btnDonate:setVisible(info.goParam == nil or info.goParam[1] == "gold")
     self.ui.m_btnGo:setVisible(info.goParam ~= nil and info.goParam[1] ~= "gold")
    
end

function TroopsTranningScoreCell:onClickDonate( ... )
    local curView = PopupViewController:call("getCurrentPopupView")  
    PopupViewController:call("removePopupView", curView)
    local  view = nil
    if  self.goParam and self.goParam[1] == "gold" then
        view =  Drequire("game.troopsTranningRank.TroopsTranningDonateGold"):create()
        PopupViewController:addPopupView(view)
    else
        view = Drequire("game.troopsTranningRank.TroopsTranningDonateView"):create()
        PopupViewController:addPopupInView(view)
    end

end
function TroopsTranningScoreCell:onClickGo( ... )
    -- body
    if  self.goParam then
         PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget( self.goParam[1], self.goParam[2])
    end
end




return TroopsTranningScoreCell
