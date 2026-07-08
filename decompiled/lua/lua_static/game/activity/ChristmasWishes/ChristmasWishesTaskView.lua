-- @Author:fenghaibin 
-- @Date: 2019-12-6
-- @Description: 圣诞祝福-圣诞赠礼tab

local ChristmasWishesTaskView = class("ChristmasWishesTaskView", function() return cc.Layer:create() end)
function ChristmasWishesTaskView:create(data, viewSize)
    local view = ChristmasWishesTaskView.new()
    Drequire("game.activity.ChristmasWishes.ChristmasWishesTaskView_ui"):create(view, 0, viewSize)
    view.ctl = require("game.activity.ChristmasWishes.ChristmasWishesController").getInstance()

    if view:initView(data) then 
    	return view 
    end
end

function ChristmasWishesTaskView:initView(data)
    self.m_data = data
    self.ui.m_bottomDes:setString(getLang("9461258"))
    if self.m_data then 
        self:setTableViewData()
    end
       
    return true
end

function ChristmasWishesTaskView:refreshView()
    local ctlData = self.ctl:getCurrentData()
    if ctlData and ctlData.taskDataArray then
        self.m_data = ctlData.taskDataArray
        self:setTableViewData() 
    end
end

function ChristmasWishesTaskView:setTableViewData()
    self:ReadIndexFromXML()
    local taskData = {}
    local taskData1 = {}
    for _,v in ipairs(self.m_data) do
        if v.finishCount == "0" then 
            table.insertWithSort(taskData, v, function ( a, b )
                return a.index < b.index
            end)
        else 
            table.insertWithSort(taskData1, v, function ( a, b )
                return a.index < b.index
            end)
        end
    end
    table.append(taskData, taskData1)

    for _,v in ipairs(taskData) do
        v.rwdData = self.ctl:getRewards(v.taskReward)
    end
    -- utils.dump(self.m_data,"ChristmasWishesTaskView:setTableViewData")
    self.ui:setTableViewDataSource("m_tableView", taskData) 
end

function ChristmasWishesTaskView:onEnter()
    registerScriptObserver(self, self.refreshView, "ChristmasWishesTask_refresh")
    if self.notFirstEnter then
        self.ctl:requestInfo()
    else
        self.notFirstEnter = true
    end
end

function ChristmasWishesTaskView:onExit()
    unregisterScriptObserver(self, "ChristmasWishesTask_refresh")
end

function ChristmasWishesTaskView:ReadIndexFromXML()
    for _,v in ipairs(self.m_data) do
        local indexFromXML = CCCommonUtilsForLua:call("getPropByIdGroup", "christmas_lottery_task", v.taskId, "index")
        v.index = tonumber(indexFromXML)
    end
end

return ChristmasWishesTaskView