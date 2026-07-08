--@Description: 怀旧服icon
--@Author: HanXiaoQiang
--@Date: 2020-03-03 10:37:21
--@LastEditTime: 2020-03-03 10:38:08
local GreenServerIcon = class("GreenServerIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function GreenServerIcon.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_1_face")
    local view = GreenServerIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end
    return false
end

function GreenServerIcon:initView(nodeSize, contentSize)  --view初始化函数    
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --icon
    self.m_icon = getSafeSprite("greenServerIcon.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self.m_icon:setScale(0.8)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)
    self:addChild(bg)
    self.label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.label then
        self.label:setColor(cc.c3b(255, 255, 255))
        self.label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5-22)
        self:addChild(self.label)
    end

    self:onSceneChanged()
    self.isDiscout = CCCommonUtilsForLua:isDiscountClient()
    self.beHide = false
    return true
end

function GreenServerIcon:setHideValue(ref)
    if not ref then
        return
    end   
    if  type(ref) ~= "userdata" then
        return
    end
    self.beHide = ref:getValue() == 1
end

function GreenServerIcon:onEnter()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(1, function()
        self:refreshTimeCounter()
    end)
    registerScriptObserver(self,self.setHideValue,"update_preview_info_node")
end

function GreenServerIcon:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    unregisterScriptObserver(self,"update_preview_info_node")
end

function GreenServerIcon:onSceneChanged()    
    if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
        if self:checkCanShow() then
            self:setVisible(true)
        else
            self:setVisible(false)
        end
    else
        self:setVisible(false)
    end
end

function GreenServerIcon:refreshTimeCounter()  
    if not self:checkCanShow() then
        self:setVisible(false)
        local _icon_cfg = { iconName = "game.greenServer.gameUIIcons.GreenServerIcon", iconType = 2, order = 1.02, alone = 1 }
        UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "destroy"})
    elseif not self.beHide then
        if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
            self:setVisible(true)
            self.label:setString(format_time(GreenServerGlobalData:getGreenCallbackEndtime()-getTimeStamp()))
        end
    end
end

function GreenServerIcon:touchEvent()
    local view = Drequire("game.greenServer.GudieGreenServer.GreenServerAdView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function GreenServerIcon:checkCanShow()
    --安卓包检查绑定是否开放
    if isAndroid() then
        --折扣端不显示
        if self.isDiscout then
            return false
        end        
    end
    return getTimeStamp() <= GreenServerGlobalData:getGreenCallbackEndtime()
end


return GreenServerIcon
