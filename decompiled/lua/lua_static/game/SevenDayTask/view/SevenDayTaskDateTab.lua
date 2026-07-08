
local SevenDayTaskDateTab = class("SevenDayTaskDateTab", function()
	return cc.Layer:create()
end)

-- 参数内容
-- { index=1, status=2 , selected=false}
-- index 表示第几天
-- status 是状态，状态有1种，1 全部完成 ， 2 已解锁，3 未解锁
-- selected true 是否选中
function SevenDayTaskDateTab:create()
    local view = SevenDayTaskDateTab.new()
    Drequire("game.SevenDayTask.view.SevenDayTaskDateTab_ui"):create(view, 0)
    return view
end

function SevenDayTaskDateTab:refreshCell(info, idx)
    self:initView(info)
end

function SevenDayTaskDateTab:initView(params)
    self.index = params.index
    self.status = params.status
    self.selected = params.selected -- 是否选中
    self.ui.m_redPoint:setVisible( params.hasReward and self.status ~= 3 )
    self:updateStatus(self.status)
    self:updateSelected(self.selected)
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("第{0}天", self.index)) 
    self.ui.m_title:setString(getLang("52538104", self.index)) --52538104=Day{0}
    return true
end

function SevenDayTaskDateTab:updateStatus(status)
    if status == 1 then --全部完成 
        self.ui.m_complete:setVisible(true)
        self.ui.m_lock:setVisible(false)
    end
    if status == 2 then --已解锁
        self.ui.m_complete:setVisible(false)
        self.ui.m_lock:setVisible(false)
    end
    
    if status == 3 then --未解锁
        self.ui.m_complete:setVisible(false)
        self.ui.m_lock:setVisible(true)
        -- self.ui.m_redPoint:setVisible(false)
    end
end

function SevenDayTaskDateTab:updateSelected(selected)
    self.selected = selected
    -- 根据selected状态，切换图像
    self.ui.m_selectNode:setVisible(self.selected)
    self.ui.m_unselectNode:setVisible(not self.selected)
    -- 设置为本颜色，选中是白色，没选中是FFFE27 黄色
    if selected then 
        self.ui.m_title:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_title:setColor(cc.c3b(255, 254, 39))
    end
end

function SevenDayTaskDateTab:touchHandle()
    if self.status == 3 then --未解锁
        CCCommonUtilsForLua:call("flyHint", "",getLang("52538112")) --52538112=任务还未解锁，请领主不要着急
        return
    end
    --发送事件，切换日期
    SevenDayTaskController.getInstance():getEvent():emit({data={index=self.index}, eventType = "switchDate"}) 
end

return SevenDayTaskDateTab