-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分详情 获取记录cell

local ScoreMallDetailGetCell = class("ScoreMallDetailGetCell", cc.TableViewCell)
function ScoreMallDetailGetCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallDetailGetCell.ccbi",0,nil,true)
end

function ScoreMallDetailGetCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallDetailGetCell:refreshCell( info, idx )
    self.idx = idx
    local date = os.date("!%Y%m%d",tonumber(info.time)/1000)
    self.ui.m_time:setString(date)
    local taskTxtId = self:getMgrIns():getTaskNameById(info.taskId)
    self.ui.m_taskDes:setString(getLang(taskTxtId))
    self.ui.m_num:setString(info.integral)
end

return ScoreMallDetailGetCell