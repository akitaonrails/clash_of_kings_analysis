local NewRecallUnActivityView = class("NewRecallUnActivityView",
    function()
        return PopupBaseView:create()
    end
)
NewRecallUnActivityView.__index = NewRecallUnActivityView

function NewRecallUnActivityView:create()
    local view = NewRecallUnActivityView.new()
    Drequire("game.activity.NewRecall.NewRecallUnActivityView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function NewRecallUnActivityView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_aListTableView", "game.activity.NewRecall.NewRecallUnActivityCell", 1, 5, "NewRecallUnActivityCell")
    TableViewSmoker:createView(self.ui, "m_tListTableView", "game.activity.NewRecall.NewRecallUnActivityTaskCell", 1, 5, "NewRecallUnActivityCell")
end

function NewRecallUnActivityView:initView()
    -- self:registerTouchFuncs()

    self.ui.m_titleLabel:setString(getLang("9401323"))  -- 9401323=召回活动
    self.ui.m_idLabel:setString(getLang("9401326")..":")   -- 9401326=召回码
    self.ui.m_desLabel:setString(getLang("9401328"))  -- 9401328=完成以下任务即可获得相对应的奖励，奖励会自动发送至信箱。活动会在系统时间00:00刷新！

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag1Button, getLang("9401324"))            -- 9401324=召回奖励
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag2Button, getLang("9401325"))            -- 9401325=召回任务

    self.ui.m_taskNode:setVisible(false)
    self.ui.m_awardNode:setVisible(true)

    for i = 1, 2 do
        self["onTag"..i.."ButtonClick"] = function ()
            self:changeBtn(i)
        end
    end
    self.hasInit = false

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_descBaseNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    local nameList = CCCommonUtilsForLua:getPropById("99037", "k1")
    local tbl = string.split(nameList, "|")
    for i, name in pairs(tbl) do
        if name ~= "" then
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_infoTag"..i.."Button"], getLang(name))
        end
    end
    for i = 1, 3 do
        self["onInfoTag"..i.."Button"] = function ()
            self:changeListBtn(i)
        end
    end

    local sprite9 = CCLoadSprite:call("createScale9Sprite", "text01.png")
    local s = self.ui.m_inputNode:getContentSize()
    self.m_editBox = CCEditBox:create(s, sprite9)
    self.m_editBox:setAnchorPoint(ccp(0, 0))
    self.m_editBox:setFontSize(20)
    self.m_editBox:setPlaceHolder("")
    self.m_editBox:setMaxLength(50)
    self.m_editBox:setFontColor(cc.c3b(255, 255, 255))
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    self.m_editBox:setPosition(ccp(0, 0))
    self.ui.m_inputNode:addChild(self.m_editBox)
    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            local text = ""
            if self.m_dataCode then
                text = self.m_dataCode
            end
            self.m_editBox:setText(text)
            -- self:editBoxReturn(self.m_editBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    return true
end

function NewRecallUnActivityView:onEnter()
    CCCommonUtilsForLua.jumpToTarget(4, 9990012)
    -- 获取数据
    self.hasInit = false
    registerScriptObserver(self, self.getDataBack, NewRecallController.getDataInfoKey)
    registerScriptObserver(self, self.getRewardBack, NewRecallController.getRewardInfoKey)

    NewRecallController:getDataInfo()
    if NewRecallController:isUnActivity() then
        NewRecallController:getDailyTask()
    end

    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function NewRecallUnActivityView:onExit()
    unregisterScriptObserver(self, NewRecallController.getDataInfoKey)
    unregisterScriptObserver(self, NewRecallController.getRewardInfoKey)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function NewRecallUnActivityView:update(dt)
    local leftTime = NewRecallController:getLeftTime()
    if leftTime ~= "" then
        self.ui.m_timeLabel:setString(leftTime)
    end
end

function onHelpButtonClick(  )
    -- body
    YesNoDialog:show(getLang("175443"))
    
end


function NewRecallUnActivityView:onCloseButtonClick()
    PopupViewController:call("removeLastPopupView")
    -- local sc = cc.ScaleTo:create(0.2, 0.05)
    -- local moveTo2 = cc.MoveBy:create(0.2, cc.p(0, 0))
    -- local spawn = cc.Spawn:create(sc, moveTo2)
    -- -- local rmv = cc.RemoveSelf:create()
    -- local fun = cc.CallFunc:create(function() 
    --         PopupViewController:call("removeLastPopupView") 
    --     end)
    -- self.ui.nodeccb:runAction(cc.Sequence:create(spawn, fun))
end
-- 界面初始化数据
function NewRecallUnActivityView:getDataBack()
    self.hasInit = true
    self:changeBtn(1)
    self:initDataView()
end

function NewRecallUnActivityView:changeBtn(index)
    index = index or 1
    if index == 2 and NewRecallController:getTaskInfo() == nil then
        return
    end

    local beShow = index == 1
    self.ui.m_tag1Button:setEnabled(not beShow)
    self.ui.m_tag2Button:setEnabled(beShow)
    self.ui.m_awardNode:setVisible(beShow)
    self.ui.m_taskNode:setVisible(not beShow)

    if index == 2 and self.m_taskListIndex == nil then
        self:changeListBtn(1)
    end
end

function NewRecallUnActivityView:changeListBtn(index)
    index = index or 1
    if self.m_taskListIndex == index then
        return
    end
    for i = 1, 3 do
        if i == index then
            self.ui["m_infoTag"..i.."Button"]:setEnabled(false)
        else
            self.ui["m_infoTag"..i.."Button"]:setEnabled(true)
        end
    end
    self.m_taskListIndex = index
    self:initTaskView()
end

function NewRecallUnActivityView:touchItemFunc(beShow, itemData, x, y)
    if beShow then
        self.descNode:setVisible(true)
        local itemId = itemData.itemId
        local name = ""
        local content = ""
        if tonumber(itemId) < 10 then
            name = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(itemData.itemId))
            content = name.."X"..itemData.num
        else
            name = getLang(CCCommonUtilsForLua:getPropById(itemId, "name"))
            content = getLang(CCCommonUtilsForLua:getPropById(itemId, "description"))
        end

        self.descNode:call("setItemNameAndContent", name, content)
        local contentSize = self.descNode:getContentSize()
        self.descNode:setPositionY(y + contentSize.height*0.5)
    else
        self.descNode:setVisible(false)
    end
end

function NewRecallUnActivityView:initDataView()
    local data = NewRecallController:getInfo()
    self.m_dataCode = data.code
    self.m_editBox:setText(data.code)

    local showData = {}
    local function _touchFunc(beShow, itemData, x, y)
        self:touchItemFunc(beShow, itemData, x, y)
    end

    for i, rewards in pairs(data.loginRewardArr) do
        local tbl = {
            curDay = tonumber(data.curDay),
            todayGet = tonumber(data.todayGet),
            dayIndex = #showData + 1,
            reward = rewards.reward,
            parent = self.ui.m_aListNode,
            touchFunc = _touchFunc,
        }
        showData[#showData + 1] = tbl
    end
    self.m_infoData = data
    -- dump(showData, "showData is: ", 10)
    self.ui:setTableViewDataSource("m_aListTableView", showData)
end

function NewRecallUnActivityView:initTaskView()
    local function _touchFunc(beShow, itemData, x, y)
        self:touchItemFunc(beShow, itemData, x, y)
    end
    if self.m_taskList == nil then
        self.m_taskData = CCCommonUtilsForLua:getGroupByKey("new_recall_quest")
        local taskInfo = NewRecallController:getTaskInfo()
        self.m_taskList = {{},{},{}}
        
        for i, taskData in pairs(taskInfo.tasks) do
            local taskId = taskData.taskId
            if self.m_taskData[taskId] then
                local page = tonumber(self.m_taskData[taskId].page) or 1
                local tbl = {}
                tbl.data = self.m_taskData[taskId]
                tbl.state = tonumber(taskData.state)
                tbl.parent = self.ui.m_tListNode
                tbl.touchFunc = _touchFunc
                local tmp = self.m_taskList[page]
                tmp[#tmp + 1] = tbl
            end
        end

        for i = 1, 3 do
            table.sort(self.m_taskList[i], function(a, b) 
                    return tonumber(a.data.order) < tonumber(b.data.order) 
                end)
        end
    end

    self.ui:setTableViewDataSource("m_tListTableView", self.m_taskList[self.m_taskListIndex])
end

function NewRecallUnActivityView:getRewardBack()
    self:initDataView()
    local data = self.m_infoData
    -- dump(data.loginRewardArr[tonumber(data.curDay)].reward, "getRewardBack data is: ")
    local rwdArr = luaToArray(data.loginRewardArr[tonumber(data.curDay)].reward)
    PortActController:call("flyReward", rwdArr, true)
end

return NewRecallUnActivityView



