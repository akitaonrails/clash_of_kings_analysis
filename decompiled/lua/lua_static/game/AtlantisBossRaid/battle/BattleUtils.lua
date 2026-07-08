BattleUtils = {}


function BattleUtils.initBattleView(target)
    target:call("setModelLayerDisplay", false)
	target:call("setSwallowsTouches", true)
	target:call("setNeedCheckUpperAllAtOneceListenner", true)
    registerNodeEventHandler(target)
    registerTouchHandler(target)
    target:setTouchEnabled(true)
	target:call("setViewSwallowTouch", false)
end

function BattleUtils.unMoveScene()
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
    end
end

function BattleUtils.moveScene()
    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()

    local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", false)

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", false)

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:resumeEventListenersForTarget(viewPort)
		end
	end
end