local NewRecallActivityView = class("NewRecallActivityView",
    function()
        return PopupBaseView:create()
    end
)
NewRecallActivityView.__index = NewRecallActivityView

function NewRecallActivityView:create()
    local view = NewRecallActivityView.new()
    Drequire("game.activity.NewRecall.NewRecallActivityView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function NewRecallActivityView:initView()
    self.ui.m_titleLabel:setString(getLang("9401323"))  -- 9401323=召回活动

    self.ui.m_enterIDLabel:setString(getLang("9401326"))        -- 9401326=召回码
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("145024"))   -- 145024=召回
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardButton, getLang("133005")) --133005=查看奖励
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
            self:editBoxReturn(self.m_editBox:getText())         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            -- self:editBoxTextChanged(self.m_editBox:getText())     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    self.m_recallKey = ""
    return true
end

function NewRecallActivityView:editBoxReturn()
    local numStr = self.m_editBox:getText();
    self.m_recallKey = numStr
end

function NewRecallActivityView:onEnter()
    -- 获取数据
    registerScriptObserver(self, self.getDataBack, NewRecallController.getDataInfoKey)
    NewRecallController:getDataInfo()

    -- 新增激活码的回调
    registerScriptObserver(self, self.addCodeBack, NewRecallController.addCodeInfoKey)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function NewRecallActivityView:onExit()
    unregisterScriptObserver(self, NewRecallController.getDataInfoKey)
    unregisterScriptObserver(self, NewRecallController.addCodeInfoKey)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function NewRecallActivityView:update(dt)
    local leftTime = NewRecallController:getLeftTime()
    if leftTime ~= "" then
        self.ui.m_timeLabel:setString(leftTime)
    end
end

function NewRecallActivityView:onCloseButtonClick()
    PopupViewController:call("removeLastPopupView")

    -- local sc = cc.ScaleTo:create(0.2, 0.05)
    -- local moveTo2 = cc.MoveBy:create(0.2, cc.p(0, 0))
    -- local spawn = cc.Spawn:create(sc, moveTo2)
    -- -- local rmv = cc.RemoveSelf:create()
    -- local fun = cc.CallFunc:create(function() 
    --         CCCommonUtilsForLua.jumpToTarget(4, 9990012)
    --         PopupViewController:call("removeLastPopupView") 
    --     end)
    -- self.ui.nodeccb:runAction(cc.Sequence:create(spawn, fun))
end
-- 界面初始化数据
function NewRecallActivityView:getDataBack()
    self:initData()
end

function NewRecallActivityView:initData()
    local data = NewRecallController:getInfo()
    if #data.inviteArr >= tonumber(data.maxCount) then
        self.ui.m_okButton:setEnabled(false)
    else
        self.ui.m_okButton:setEnabled(true)
    end
    self.ui.m_desLabel:setString(getLang("9401329", #data.inviteArr.."/"..data.maxCount))     -- 9401329=您本次已召回了{0}个玩家
    local list = data.inviteArr
    self.m_infoData = data
    self.ui:setTableViewDataSource("m_listTableView", list)
end

function NewRecallActivityView:onHelpButtonClick() 
    YesNoDialog:show(getLang("9401331")) --9401331=每成功输入一个邀请码即可立即获得一份奖励！如果被召回玩家完成了相对应的任务，您也将获得一份额外的奖励！
end


function NewRecallActivityView:onRewardButtonClick()
    YesNoDialog:show(getLang("175444"))
end

function NewRecallActivityView:onOkButtonClick()
    -- 确认召回逻辑
    if #self.m_infoData.inviteArr < tonumber(self.m_infoData.maxCount) then
        local code = self.m_recallKey
        if code ~= "" then
            NewRecallController:addActivityCode(code)
            self.ui.m_okButton:setEnabled(false)
        end
    end
end

function NewRecallActivityView:addCodeBack()
    self.m_editBox:setText("")
    self.m_recallKey = ""
    self:initData()
end

return NewRecallActivityView



