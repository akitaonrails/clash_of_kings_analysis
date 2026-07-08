--[[ 
    kpi整合界面 超值活动
 ]]
local kpiCenterPageView1 = class("kpiCenterPageView1",
    function()
        return cc.Layer:create()
    end
)
kpiCenterPageView1.__index = kpiCenterPageView1

local kpiCenterActivityPageController = require("game.kpiCenter.ActivityPage.kpiCenterActivityPageController").getInstance()
function kpiCenterPageView1:create(params,viewSize)
    local view = kpiCenterPageView1.new(params,viewSize)
    Drequire("game.kpiCenter.kpiCenterPageView1_ui"):create(view,1,viewSize)
    if view:initView() then
        return view
    end
  	return ret
end

function kpiCenterPageView1:ctor(params,viewSize)
    self.initParams = params
    self.viewSize = viewSize
end

function kpiCenterPageView1:initView()
    if self:init() == false then
		cclog("kpiCenterPageView1 init error")
    	return false
	end

    local layer = kpiCenterActivityPageController:createView(self.viewSize)
    self.ui.m_contentNode:addChild(layer)

    return true
end

function kpiCenterPageView1:onEnter()
end

function kpiCenterPageView1:onExit()
end

function kpiCenterPageView1:onTouchBegan(x, y)
    return false
end

function kpiCenterPageView1:onTouchMoved(x, y)

end

function kpiCenterPageView1:onTouchEnded(x, y)

end

return kpiCenterPageView1

