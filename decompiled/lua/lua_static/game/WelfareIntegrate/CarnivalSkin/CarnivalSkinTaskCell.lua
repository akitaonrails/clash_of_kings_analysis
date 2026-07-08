-- @Author:fenghaibin 
-- @Date: 2021-09-09
-- @Description: 狂欢皮肤解锁 任务页面cell

local CarnivalSkinTaskCell = class("CarnivalSkinTaskCell", cc.TableViewCell)

function CarnivalSkinTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"CarnivalSkinTaskCell.ccbi",0,nil,true,
    {'onClickGet'})
end

function CarnivalSkinTaskCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinMgr").getInstance()
    end
    return self.m_mgrIns
end

function CarnivalSkinTaskCell:refreshCell( info, idx )
    self.m_info = info
    if info.rewardType == '1' then
        self.ui.m_numTxt:setString('x'..info.rewardId)
    else
        local rwd_data = self:getMgrIns():getRewards(info.rewardId)
        local itemData = rwd_data.data[1]
        self.ui.m_numTxt:setString('x'..itemData.value.num)
        utils.resetItemIcon(self.ui.m_rwdIcon, itemData.value.id)
    end

    -- self.ui.m_taskDialog:setString(getLang(info.name))
    -- self.ui.m_process:setString(info.process .. '/' .. info.targetNum)
    local process = atoi(info.process)
    local targetNum = atoi(info.targetNum)
    if atoi(info.task_type) == 53 or atoi(info.task_type) == 161 then
        -- 任务类型53  后端是使用加速多少秒，前端要转换
        process = math.floor(process/60)
        targetNum = math.floor(targetNum/60)
    end
    self.ui.m_taskDialog:setString(getLang(info.name, targetNum))
    self.ui.m_process:setString(string.format("%d/%d", process, targetNum))

    self.ui.m_btnGet:setEnabled(true)
    -- 按钮状态 设置
    self:tryHideRedDot()
    if not info.inSelectMode then
        self.ui.m_btnGet:setEnabled(false)
        self.ui.m_process:setString('0/' .. info.targetNum)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('115359')) --115359=暂未开启
    elseif atoi(info.process) < atoi(info.targetNum) then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('119069')) --119069=前往
    elseif info.finishCount == '0' then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('138029')) --138029=领取
        self:getRedDot():setVisible(true)
    else
        self.ui.m_btnGet:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('140238')) --140238=已领取
    end
end

function CarnivalSkinTaskCell:onClickGet()
    if atoi(self.m_info.process) < atoi(self.m_info.targetNum) then
        local tp = self.m_info.task_go_type
        local tid = self.m_info.task_go
        if string.isNilOrEmpty(tid) then
            tid = "0"
        end
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(tp,tid)
    else
        self:getMgrIns():reqRwdTask( self.m_info.taskId )
    end
end

function CarnivalSkinTaskCell:tryHideRedDot(  )
	local redDot = self.m_redDot
	if redDot then
		redDot:setVisible(false)
	end
end

function CarnivalSkinTaskCell:getRedDot(  )
	local redDot = self.m_redDot
	if not redDot then
		redDot = utils.getExtendClass("redDot"):create()
        redDot:setScale(0.8)
		self.ui.m_redDotNode:addChild(redDot)
		redDot:setVisible(false)
		self.m_redDot = redDot
	end
	return redDot
end

return CarnivalSkinTaskCell