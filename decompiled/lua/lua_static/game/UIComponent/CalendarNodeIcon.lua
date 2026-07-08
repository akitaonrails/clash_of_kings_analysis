local CalendarNodeIcon = class("CalendarNodeIcon", cc.Node)

function CalendarNodeIcon.create(nodeSize, contentSize)
    local view = CalendarNodeIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function CalendarNodeIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self:addChild(bg)
    bg = CCLoadSprite:createSprite("cal_subscribe.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.9)
    self:addChild(bg)

    self:onSceneChanged()

    return true
end

function CalendarNodeIcon:resetLuckyDayNode()
end

function CalendarNodeIcon:updateEvent()

end

function CalendarNodeIcon:touchEvent()
    -- Dprint("CalendarNodeIcon:touchEvent")
	local view = Drequire("game.activity.calendar.ActivityCalendarView"):create()
    PopupViewController:addPopupInView(view)
end

function CalendarNodeIcon:onSceneChanged(sceneId)
	-- Dprint('UiCompoentLuaLayer CalendarNodeIcon:onSceneChanged')
    if DynamicResourceController2:call("checkDynamicResource", "Calendar_face") then
        local visible = CCCommonUtilsForLua:call("isFunOpenByKey", "calendar")
        self:setVisible(visible)        
        if visible and (GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE or FunOpenController:isOpen(FUN_ICON_UI_Active) == false) then
            self:setVisible(false)
        end
    else
        self:setVisible(false)
    end
end

return CalendarNodeIcon