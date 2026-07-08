local RechargeActCell = class("RechargeActCell",function (  )
    return CCTableViewCell:new()
end)

function RechargeActCell:create()
    local cell = RechargeActCell.new()
    Drequire("game.activity.RechargeAct.RechargeActCell_ui"):create(cell)
    return cell
end

function RechargeActCell:refreshCell(info,idx)  
    -- dump(info,"hxq info is ")   
    self.data = info.data
    self.state = tonumber(info.l_flag)
    self.curNum = tonumber(info.curNum)
    local level = info.level
    self.ui.m_curLabel:setString(self.curNum)
    self.ui.m_countLabel:setString("/"..level)
    self.rewardId = info.l_rd
    local dialog = self.data.level_dialog
    self.jump_type = tonumber(self.data.go_type)
    self.jump_target = self.data.go
    local price = LuaController:call("getDollarString", "", self.data.money)
    self.ui.m_tipsLabel:setString(getLang(dialog,level,price))

    if self.state == 1 then
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("4249121"))
    else
        self.ui.m_btnLabel:setString(getLang("111910"))
        self.ui.m_getButton:setEnabled(true)
    end
    self.ui.m_rewardNode:removeAllChildren()
    local listReward = Drequire("game.CommonPopup.RewardTblView"):create(self.rewardId,4)
    listReward:setCellBGVisible(false)
    self.ui.m_rewardNode:addChild(listReward)

end

--点击按钮跳转
function RechargeActCell:onGetButtonClick()
    if self.state == 1 then
        return
    end
    PopupViewController:call("removeLastPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.jump_type,self.jump_target)
 
end


return RechargeActCell