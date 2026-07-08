local KillBoxPolishTaskCell = class("KillBoxPolishTaskCell",
    function()
        return cc.Layer:create()
    end
)

KillBoxPolishTaskCell.__index = KillBoxPolishTaskCell

function KillBoxPolishTaskCell:create()
    local ret = KillBoxPolishTaskCell.new()
	Drequire("game.WelfareIntegrate.KillBox.KillBoxPolishTaskCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function KillBoxPolishTaskCell:initView()
    self.m_ctrl = require("game.WelfareIntegrate.KillBox.KillBoxController").getInstance()
    return true
end

function KillBoxPolishTaskCell:refreshCell(data, idx)
    self.m_data = self.m_ctrl:getTaskConfigById(data.taskId)
    local desc = ""
    if data.type == 1 then
        local frame = CCLoadSprite:call("getSF", "KillBox_zhounianshadibaoxiang11".. ".png" )
        if frame then
            self.ui.m_sprIcon:setSpriteFrame(frame)
        end
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_sprIcon, 120, true)
        self.ui.m_sprIcon:setPositionY(15)
        local targetStr = string.format("(%d/%d)", data.killNum, data.targetKillNum)
        desc = getLang(self.m_data.dialogId, data.targetKillNum, targetStr)
        self.ui.m_btnGoto:setVisible(tonumber(data.cur) < tonumber(data.target))
    else
        desc = string.format("%s(%d/%d)", getLang(self.m_data.dialogId, data.target), data.cur, data.target)
    end
    self.ui.m_lbDes:setString(desc)
    -- self.ui.m_lbValue:setString(data.cur .. "/" .. data.target)
end

function KillBoxPolishTaskCell:onEnter()
    
end

function KillBoxPolishTaskCell:onExit()
    
end

function KillBoxPolishTaskCell:onClickGetReward()
	-- self.thCtrl:requestGetTaskReward({taskId=self.data.taskId})
end

function KillBoxPolishTaskCell:onClickGoto()
    if not self.m_ctrl.m_taskView then
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.m_data.task_go_type, self.m_data.task_go)
        return
    end
    if self.m_data.task_go == "110" then
        self.m_ctrl.m_taskView:call("closeSelf")
    else
        PopupViewController:call("removeAllPopupView")
    end
    CCCommonUtilsForLua.jumpToTarget(self.m_data.task_go_type, self.m_data.task_go)
end

return KillBoxPolishTaskCell
