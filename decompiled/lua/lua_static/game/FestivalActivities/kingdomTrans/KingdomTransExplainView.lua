local KingdomTransExplainView = class("KingdomTransExplainView",function ( )
    return PopupBaseView:create()
end)

function KingdomTransExplainView:create()
    local view = KingdomTransExplainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "kingdomtrans_explain_face")
    Drequire("game.FestivalActivities.kingdomTrans.KingdomTransExplainView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function KingdomTransExplainView:initView()
    self:setTitleName(getLang("650228"))
    return true
end

function KingdomTransExplainView:onEnter()
end

function KingdomTransExplainView:onExit()
	-- unregisterScriptObserver(self,"msg.CommonRankAct.getRankInfo")
end

return KingdomTransExplainView