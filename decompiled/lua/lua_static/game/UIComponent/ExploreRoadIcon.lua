--[[
    ExploreRoadIcon
    开拓之路-icon
]]

local ExploreRoadIcon = class("ExploreRoadIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function ExploreRoadIcon.create(nodeSize, contentSize)
    local view = ExploreRoadIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end
end

function ExploreRoadIcon:initView(nodeSize, contentSize)
    if not CCCommonUtilsForLua:isFunOpenByKey("open_up_way") then
        return false
    end

    self.m_controller = require("game.ExploreRoad.ExploreRoadController").getInstance()
    self.m_nextRoad = self.m_controller:getNextRoad()
    if not self.m_nextRoad then
        return false
    end

    self.m_serverOpenTimeForUser = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")

    CCLoadSprite:call("doResourceByCommonIndex", 209, true)

    self:registerEvents()
    self:setContentSize(nodeSize)
    
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
    if bg then 
        self:addChild(bg)
        bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5))
    end

    local spr = CCLoadSprite:createSprite("explore_road_icon.png")
    if spr then
        self:addChild(spr)
        spr:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5))
        spr:setScale(0.80)
    end

    self.m_timeNode = cc.Node:create()
    self:addChild(self.m_timeNode)
    self.m_timeNode:setPosition(cc.p(nodeSize.width*0.5, 0))
    local labelBg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    labelBg:setContentSize(cc.size(136, 24))
    self.m_timeNode:addChild(labelBg)
    self.m_timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    self.m_timeNode:addChild(self.m_timeLabel)

    return true
end

function ExploreRoadIcon:onEnter()

end

function ExploreRoadIcon:onExit( )

end

function ExploreRoadIcon:registerEvents()

end

function ExploreRoadIcon:touchEvent()
    -- 打开界面前刷新一次当前阶段
    self.m_nextRoad = self.m_controller:getNextRoad()

    -- 开拓之路界面
    local view = Drequire("game.ExploreRoad.ExploreRoadView"):create()
    PopupViewController:addPopupView(view)
end

function ExploreRoadIcon:onSceneChanged(sceneId)

end

function ExploreRoadIcon:updateEvent()
    if self.m_nextRoad then
        if self.m_timeLabel then
            local leftTime = self.m_serverOpenTimeForUser + self.m_nextRoad.time - GlobalData:call("getTimeStamp")
            if leftTime >= 0 then
                self.m_timeLabel:setString(format_time(leftTime))
            else
                -- 全部结束时自动删除
                local nextRoad = self.m_controller:getNextRoad()
                if not nextRoad then
                    CCSafeNotificationCenter:call("postNotification", "ExploreRoadIcon.destroy")
                    self.m_nextRoad = nextRoad
                end
            end
        end
    end
end

return ExploreRoadIcon
