
require("game.AtlantisBossRaid.battle.BattleUtils")
local BeginnerMapView = class("BeginnerMapView", PopupBaseView)

function BeginnerMapView:create()
    local view = BeginnerMapView.new()
    Drequire("game.BeginnerStory.map.BeginnerMapView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function BeginnerMapView:initView()
    self:call("setModelLayerDisplay", false)
	self:call("setSwallowsTouches", true)
	self:call("setNeedCheckUpperAllAtOneceListenner", true)
    self:setTouchEnabled(true)
	self:call("setViewSwallowTouch", false)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)

    self.tileMap = Drequire("game.BeginnerStory.map.MapComponent").new()
    local size = self:getContentSize()
	self.tileMap:setContentSize(size)

    self.tileMap:setMap( "BeginnerStoryMap.tmx")
    self.ui.map:addChild( self.tileMap )

    return true
end

function BeginnerMapView:onEnter()
    BattleUtils.unMoveScene()

end

function BeginnerMapView:onExit()
    BattleUtils.moveScene()

end

function BeginnerMapView:close()
    self:call("closeSelf")
end


return BeginnerMapView