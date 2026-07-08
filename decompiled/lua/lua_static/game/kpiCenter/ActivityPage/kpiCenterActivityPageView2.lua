local kpiCenterActivityPageView2 = class("kpiCenterActivityPageView2",
    function()
        return cc.Layer:create()
    end
)
kpiCenterActivityPageView2.__index = kpiCenterActivityPageView2
local kpiCenterActivityPageController = require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance()

function kpiCenterActivityPageView2:create(viewSize)
    local view = kpiCenterActivityPageView2.new()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    Drequire("game.kpiCenter.ActivityPage.kpiCenterActivityPageView2_ui"):create(view,1,viewSize)
    if view:initView() then
        return view
    end
end

function kpiCenterActivityPageView2:initView()
    --ipad 适配
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:setHDPanelFlag(true)
        self.ui.nodeccb:setScale(2)
    end

    local list = kpiCenterActivityPageController:getDailyPageTbl(self.ui.m_infoList)

    -- dump(list)
    
    self.ui:setTableViewDataSource("m_pTableView", list)
    self.m_list = list
    
    return true
end

function kpiCenterActivityPageView2:onEnter()
end

function kpiCenterActivityPageView2:onExit()
end

function kpiCenterActivityPageView2:update(dt)
end

function kpiCenterActivityPageView2:onTouchBegan(x, y)
    return false
end

function kpiCenterActivityPageView2:onTouchMoved(x, y)

end

function kpiCenterActivityPageView2:onTouchEnded(x, y)
end

function kpiCenterActivityPageView2:onCleanup()
end

return kpiCenterActivityPageView2



