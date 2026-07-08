-- 佣兵小队悬赏任务cell
local FestivalActivitiesMercenarySquadBountyGiftCell = class("FestivalActivitiesMercenarySquadBountyGiftCell", cc.TableViewCell)

function FestivalActivitiesMercenarySquadBountyGiftCell:create()
    local cell = FestivalActivitiesMercenarySquadBountyGiftCell.new()
    Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadBountyGiftCell_ui"):create(cell)
    return cell
end

function FestivalActivitiesMercenarySquadBountyGiftCell:refreshCell(data, idx)
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
    self.data = data
    self.idx = idx

    self.processId = self.data.id
    self.processNum = atoi(self.data.taskValue)
    local phaseArr = string.split(self.data.phase, ";")
    self.processMax = atoi(phaseArr[#phaseArr])
    local rewardArr = string.split(self.data.reward, ";")
    local processData = self:getProgressViewData(phaseArr, rewardArr, self.processNum)

    self.ui.m_mainTitle:setString(getLang(self.data.name))
    self.ui.m_desTitle:setString(getLang(self.data.description, self.processMax))
    self.ui.m_processTitle:setString(CC_CMDITOA(self.processNum) .. "/" .. CC_CMDITOA(self.processMax))

    local _view = Drequire("game.CommonPopup.CommonProgressView").create(processData, 500)
    if _view then
        _view:setScale(0.8)
        self.ui.m_processNode:removeAllChildren()
        self.ui.m_processNode:addChild(_view)
    end

    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    local icon = CCLoadSprite:createSprite(self.data.icon .. ".png")
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)
end

function FestivalActivitiesMercenarySquadBountyGiftCell:getProgressViewData(phaseArr, rewardArr, processNum)
    local data = {}
    for k=1, #rewardArr do
        local one = {
            uuid = "",
            taskId = self.processId,
			reward = rewardArr[k],
			target = phaseArr[k],
			curPro = tonumber(processNum),
        } 
        if tonumber(processNum) >= tonumber(phaseArr[k]) then
            if self:isRewarded(phaseArr[k]) == 1 then
                one.state = "1" 
            else
                one.state = "2" 
            end
        else
            if self:isRewarded(phaseArr[k]) == 1 then
                one.state = "3" 
            else
                one.state = "0" 
            end
        end
		data[#data + 1] = one
	end

	if data and #(data) > 0 then
		table.sort(
			data,
			function(a, b)
				return tonumber(a.target) < tonumber(b.target)
			end
		)
		local len = #(data)
		for i = 1, len do --插入bottom数据
            data[i].getRewardFunc = function()
                self.msCtrl:requestData("unionReward", {taskId=data[i].taskId, phase=data[i].target})
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	return data
end

function FestivalActivitiesMercenarySquadBountyGiftCell:isRewarded(phase)
    local isRewarded = 0
    if self.data.rewarded then
        for k=1, #self.data.rewarded do
            if phase == self.data.rewarded[k] then
                isRewarded= 1
            end
        end
    end
    return isRewarded
end

function FestivalActivitiesMercenarySquadBountyGiftCell:onEnter()
    
end

function FestivalActivitiesMercenarySquadBountyGiftCell:onExit()

end

return FestivalActivitiesMercenarySquadBountyGiftCell
