local ActivityNeutralKingdomView = class("ActivityNeutralKingdomView",
    function()
        return cc.Layer:create()
    end
)
ActivityNeutralKingdomView.__index = ActivityNeutralKingdomView

function ActivityNeutralKingdomView:create(info, size)
	local view = ActivityNeutralKingdomView.new()
	Drequire("game.NeutralLand.ActivityNeutralKingdomView_ui"):create(view, 0)
	if view:initView(info, size) == false then
		return nil
	end
  	return view
end

function ActivityNeutralKingdomView:initView(info, size)
    if size then
        self:setContentSize(size)
        self.ui.m_stepList:setViewSize(size)
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralKing")--矿脉图标
    dump(info , "ActivityNeutralKingdomView cjy")
    self.ui:setTableViewDataSource("m_stepList", info.infolist)
    return true
end

function ActivityNeutralKingdomView:onEnter()
end

function ActivityNeutralKingdomView:onExit()
end

return ActivityNeutralKingdomView

