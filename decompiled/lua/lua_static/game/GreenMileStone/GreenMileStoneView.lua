-- 里程碑 - 主界面
local GreenMileStoneView = class("GreenMileStoneView", function()
    return PopupBaseView:create()
end)

local GreenMileStoneController = require("game.GreenMileStone.GreenMileStoneController").getInstance()

function GreenMileStoneView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "GreenMileStone")

    local view = GreenMileStoneView.new()
    Drequire("game.GreenMileStone.GreenMileStoneView_ui"):create(view, 5)
    if view:initView() == false then
        return nil
    end
    return view
end

function GreenMileStoneView:onEnter()
    --self:setTitleName(getLang("53152830"))
    registerScriptObserver(self, self.refreshView, "GreenMileStoneView_refreshView")
    registerScriptObserver(self, self.reloadData, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function GreenMileStoneView:onExit()
    unregisterScriptObserver(self, "GreenMileStoneView_refreshView")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function GreenMileStoneView:initView()
    GreenMileStoneController:requestData()
    return true
end

function GreenMileStoneView:refreshView()
    local dataList = GreenMileStoneController:getTaskList()

    table.sort(dataList, function(a, b)
        local xmlA = GreenMileStoneController:getXmlData(a.taskId)
        local xmlB = GreenMileStoneController:getXmlData(b.taskId)
        if not xmlA or not xmlB then
            return false
        end

        local countdownA = tonumber(xmlA.countdown) or 0
        local countdownB = tonumber(xmlB.countdown) or 0
        local startCountdownA = tonumber(xmlA.start_countdown) or 0
        local startCountdownB = tonumber(xmlB.start_countdown) or 0
        local idA = tonumber(xmlA.id) or 0
        local idB = tonumber(xmlB.id) or 0

        -- start_countdown larger first
        if startCountdownA ~= startCountdownB then
            return startCountdownA < startCountdownB
        end

        -- countdown smaller first
        if countdownA ~= countdownB then
            return countdownA < countdownB
        end
  
        -- id smaller first
        return idA < idB
    end)

    self.m_dataList = dataList
    local list = {}

    for _, data in ipairs(dataList) do
        local rewards = GlobalData:call("getCachedRewardData", data.rewardId)
        if not rewards and  data.rewardId ~= "0" then
            table.insert(list, data.rewardId)
        end
    end

    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    else
        self:reloadData()
    end

    return true
end

function GreenMileStoneView:reloadData()
    self.ui:setTableViewDataSource("m_tableView", self.m_dataList)
end

function GreenMileStoneView:onHelpBtnClick()
	local tbl = {}
	tbl.title = getLang("53152830")
    tbl.info = getLang("53152893")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function GreenMileStoneView:onClickBtnBack()
	PopupViewController:call("goBackPopupView")
end


return GreenMileStoneView
