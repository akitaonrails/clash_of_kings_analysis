-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝-抽奖池奖励预览

local superClass = require("game.activity.GoldDigTreasure.GoldDigTreasureTaskCell")
local GeocentricTreasureTaskCell = class("GeocentricTreasureTaskCell", superClass)

function GeocentricTreasureTaskCell:create(idx)
    local ret = GeocentricTreasureTaskCell.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasureTaskCell_ui"):create(ret)
    ret.ctl = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
    ret:initOffset()
    return ret
end

function GeocentricTreasureTaskCell:refreshCell(info , idx)
    superClass.refreshCell(self, info , idx)
    local taskName = CCCommonUtilsForLua:call("getPropByIdGroup", "geo_treasure_task", self.info.taskId, "task_dialog")
    self.ui.m_pLabelDes:setString(getLang(taskName, self.info.targetNum))
end

function GeocentricTreasureTaskCell:onGetButtonClick(pSender)
    if utils.delayClickBtn( pSender, 1, true ) then
        return
    end
    self.ctl:reqTaskRewards(self.info.taskId)
end

function GeocentricTreasureTaskCell:onGotoButtonClick()
    self.jump_type = CCCommonUtilsForLua:call("getPropByIdGroup", "geo_treasure_task", self.info.taskId, "task_go_type")
    self.jumpTarget = CCCommonUtilsForLua:call("getPropByIdGroup", "geo_treasure_task", self.info.taskId, "task_go")
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.jump_type,self.jumpTarget)
end

return GeocentricTreasureTaskCell