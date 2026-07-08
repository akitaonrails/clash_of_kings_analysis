local TheHeavensDaliyTaskCell = class("TheHeavensDaliyTaskCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensDaliyTaskCell.__index = TheHeavensDaliyTaskCell

function TheHeavensDaliyTaskCell:create()
    local ret = TheHeavensDaliyTaskCell.new()
	Drequire("game.TheHeavens.TheHeavensDaliyTaskCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function TheHeavensDaliyTaskCell:initView()
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    return true
end

function TheHeavensDaliyTaskCell:refreshCell(data, idx)
    self.data = data
    local curNum = data.value or data.cur
    local targetNum = data.config or data.target
    local isGet = data.isGet
    local reachLimitLv = self.thCtrl.curExploreLv >= atoi(data.lvLimit)
    if data.rewards then
        isGet = string.isNilOrEmpty(data.rewards) and "0" or "1"
    end

    local rewardArr = string.split(data.task_reward or "", ";")
    local rewardDesc = ""
    local rewardNum = math.floor(atoi(rewardArr[2])*(CCCommonUtilsForLua:call("getStateEffectValueByNum", 5970)/100 + 1) )
    local tinfo = ToolController:call("getToolInfoForLua", atoi(rewardArr[1]) or 36005782) -- 天空结晶
	if nil ~= tinfo then
		local icon = tinfo:getProperty("icon")..".png"
        local name = tinfo:call("getName")
        self.ui.m_lbl1:setString(name) -- 天空结晶 getLang("52027151")
		local sf = CCLoadSprite:call("getSF",icon)
        if sf then
            self.ui.m_sprGoods:setSpriteFrame(sf)  
            self.ui.m_sprIcon:setSpriteFrame(sf)
        end
        rewardDesc = rewardArr[1] and string.format("%s*%d",name, rewardNum) or getLang("52027148", rewardNum)
    end
    self.ui.m_lbl2:setString(getLang(data.task_title, targetNum))
    self.ui.m_lbl3:setString(rewardDesc)
    local curNumStr = atoi(curNum) > atoi(targetNum) and targetNum or curNum
    self.ui.m_lbl4:setString(getLang("663510", string.format( "%s/%s", curNumStr, targetNum or "0")))
    local showReward = isGet == "0" and atoi(curNum) >= atoi(targetNum) and reachLimitLv
    self.ui.m_btnGetReward:setVisible(showReward)
    self.ui.m_lbl5:setVisible(isGet == "1")
    self.ui.m_btnGoto:setVisible(not (showReward or (isGet == "1")))
    self.ui.m_lbl4:setVisible(reachLimitLv)
    self.ui.m_lblLimit:setVisible(not reachLimitLv)
    self.ui.m_lblLimit:setString(getLang('52645290', atoi(data.lvLimit)))
    self.ui.m_btnGoto:setEnabled(reachLimitLv)
end

function TheHeavensDaliyTaskCell:onEnter()
    
end

function TheHeavensDaliyTaskCell:onExit()
    
end

function TheHeavensDaliyTaskCell:onClickGetReward()
	self.thCtrl:requestGetTaskReward({taskId=self.data.taskId})
end

function TheHeavensDaliyTaskCell:onClickGoto()
	PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.data.task_go_type, self.data.task_go)
end

return TheHeavensDaliyTaskCell
