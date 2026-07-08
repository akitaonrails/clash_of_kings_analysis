--[[ 
    kpi整合界面 日常
 ]]
local kpiCenterPageView3 = class("kpiCenterPageView3",
    function()
        return cc.Layer:create()
    end
)
kpiCenterPageView3.__index = kpiCenterPageView3

local kpiCenterActivityPageController = require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance()
function kpiCenterPageView3:create(params,viewSize)
    local view = kpiCenterPageView3.new(params,viewSize)
    Drequire("game.kpiCenter.kpiCenterPageView3_ui"):create(view,1,viewSize)
    if view:initView() then
        return view
    end
    return ret
end

function kpiCenterPageView3:ctor(params,viewSize)
    self.initParams = params
    self.viewSize = viewSize
end

function kpiCenterPageView3:initView()
    if self:init() == false then
        cclog("kpiCenterPageView3 init error")
        return false
    end

    local layer = kpiCenterActivityPageController:createView2(self.viewSize)
    self.ui.m_contentNode:addChild(layer)

    return true
end

function kpiCenterPageView3:onEnter()
    self:setSwallowsTouches(true)
end

function kpiCenterPageView3:onExit()
    self:setSwallowsTouches(false)
end

function kpiCenterPageView3:onTouchBegan(x, y)
    return true
end

function kpiCenterPageView3:onTouchMoved(x, y)

end

function kpiCenterPageView3:onTouchEnded(x, y)

end

return kpiCenterPageView3

