local HolyLandBattleBasis = class("HolyLandBattleBasis", cc.Node)

function HolyLandBattleBasis:create()
    return HolyLandBattleBasis.new()
end

function HolyLandBattleBasis:ctor()
    local function onNodeEvent( event )
		if event == "enter" then
			self:registerEvents()
	    elseif event == "exit" then
			self:unregisterEvents()
	    end
	end

	self:registerScriptHandler(onNodeEvent)
end

function HolyLandBattleBasis:registerEvents()
    gNotifierCenter:listen("city_server_data_changed", self.onCityServerDataChanged, self)
end

function HolyLandBattleBasis:unregisterEvents()
    gNotifierCenter:ignore("city_server_data_changed", self.onCityServerDataChanged, self)
end

function HolyLandBattleBasis:onCityServerDataChanged(data)
    local cityConfigs = HolyLandController.getInstance():getConfigModel():getLandCityConfig()
    local cityConfig = cityConfigs[data.nodeId]
    local declareWarCamps = {}
    if not string.isNilOrEmpty(data.declareWar) then
        local declareWarData = string.split(data.declareWar, "|")
        for _,v in pairs(declareWarData) do
            local detail = string.split(v, ";")
            declareWarCamps[tonumber(detail[1])] = true
        end
    end
    for _,v in pairs(cityConfig.connections) do
        local cityData = HolyLandController.getInstance():getCitySDataById(v)
        if cityData then
            local name = string.format("%d_%d", data.nodeId, v)
            local arrow = self:getChildByName(name)
            if cityData.camp == data.camp or not declareWarCamps[cityData.camp] then
                if arrow then
                    arrow:removeFromParent()
                end
            elseif declareWarCamps[cityData.camp] then
                if not arrow then
                    arrow = CCLoadSprite:createSprite("icon_jiantou_hong.png")
                    arrow:setName(name)
                    arrow:setScale(4)
                    local pos1 = HolyLandController.getInstance():tilePosToViewPos(cityConfig.coord)
                    local pos2 = HolyLandController.getInstance():tilePosToViewPos(cityConfigs[v].coord)
                    local pos = lerpForPoint(pos1, pos2, 0.4)
                    arrow:setPosition(pos)
                    self:addChild(arrow)

                    local angle = (math.atan2(pos1.y - pos2.y, pos1.x - pos2.x) - math.pi / 2) * 180 / math.pi
                    arrow:setRotation(-angle)
                end
                if HolyLandController.getInstance():getConfigModel():isOwnNode(v) then
                    arrow:setSpriteFrame("icon_jiantou_lan.png")
                else
                    arrow:setSpriteFrame("icon_jiantou_hong.png")
                end
            end
        end
    end
end

return HolyLandBattleBasis