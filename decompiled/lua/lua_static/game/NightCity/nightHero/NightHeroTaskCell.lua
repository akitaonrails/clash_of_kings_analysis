-- @Author: yanwei
-- @Date: 2021-06-04 15:52:55
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-04 15:52:55
-- 英雄领取 任务cell
local NightHeroTaskCell = class('NightHeroTaskCell', cc.TableViewCell)
local NCHeroGetController = require('game.NightCity.control.NCHeroGetController')

function NightHeroTaskCell:create()
    local cell = NightHeroTaskCell.new()
    CCBLoadFile('NightHeroTaskCell', cell)
    cell:initCell()
    return cell
end

function NightHeroTaskCell:initCell()
    self.control = NCHeroGetController:getInstance()
    -- 138113=前往
    CCCommonUtilsForLua:setButtonTitle(self.m_btnGo, getLang('138113'))
end

function NightHeroTaskCell:refreshCell(info, idx)
    self.m_info = info
    self.m_taskConfig = self.control:getTaskConfig(info.taskId)

    local state = tonumber(info.state) or 0 -- 0未完成  1完成
    local num = tonumber(info.num) or 0 -- num(int) 任务进度
    local targetNum = tonumber(targetNum) or 0 -- targetNum(int) 任务完成目标数

    if self.m_taskConfig then
        local dialog = self.m_taskConfig.dialog
        local target_num = self.m_taskConfig.target_num
        self.m_lblDesc:setString(getLang(dialog, target_num))
        self.m_lblProgress:setString(num..'/'..target_num)
    end
    self.m_btnGo:setVisible(false) -- state == 0
end

function NightHeroTaskCell:onClickGo()
    CCCommonUtilsForLua.jumpToTarget(self.m_taskConfig.goType, self.m_taskConfig.goItemId)
end

return NightHeroTaskCell