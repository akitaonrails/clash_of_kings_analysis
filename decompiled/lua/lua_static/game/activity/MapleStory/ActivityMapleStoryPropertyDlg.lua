
local ActivityMapleStoryPropertyDlg = class("ActivityMapleStoryPropertyDlg",
    function()
        return PopupBaseView:create()
    end
)
ActivityMapleStoryPropertyDlg.__index = ActivityMapleStoryPropertyDlg

function ActivityMapleStoryPropertyDlg:create(params)
    local view = ActivityMapleStoryPropertyDlg.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryPropertyDlg_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return ret
end

function ActivityMapleStoryPropertyDlg:initView(params)
    local arrEffect = params.arrEffect
    local title = params.title
    self.ui.m_titleLabel:setString(title)
   
    self.ui.m_pLabelNoEffect:setVisible(false)
    self.ui.m_pLabelNoEffect:setString(getLang("52792768"))

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self.ui:setTableViewDataSource("m_tableView", arrEffect)

    self.ui.m_pLabelNoEffect:setVisible(#arrEffect == 0)
    return true
end

function ActivityMapleStoryPropertyDlg:setCloseCallback(callback)
    -- body
    self.m_callback = callback
end

function ActivityMapleStoryPropertyDlg:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function ActivityMapleStoryPropertyDlg:onEnter()
    
end

function ActivityMapleStoryPropertyDlg:onExit()
   if self.m_callback then
    self.m_callback()
   end
end

function ActivityMapleStoryPropertyDlg:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function ActivityMapleStoryPropertyDlg:onTouchMoved(x, y)
    self.touchedInView = false
end

function ActivityMapleStoryPropertyDlg:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return ActivityMapleStoryPropertyDlg

