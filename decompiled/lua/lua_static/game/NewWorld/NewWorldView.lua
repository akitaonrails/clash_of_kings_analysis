local NewWorldView = class("NewWorldView", PopupBaseView)
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
--1中景 2远景
local VIEW_TYPE =
{
    Medium = 1,
    Prospect = 2,
}

function NewWorldView:ctor(viewType)
    self.mgrIns = require("game.NewWorld.NewWorldMapMgr"):getInstance()
    self.viewType = viewType or VIEW_TYPE.Medium
    self:initView()
end

function NewWorldView:initView()
    self:init(true, 1)
    self:setHDPanelFlag(true)
    self:call("setOriginScale", true)
     
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorld_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    local path = "World/World_2.plist"
	CCLoadSprite:call("doLoadResource", path, 0)
    CCLoadSprite:doResourceByCommonIndex(3, true)
    CCLoadSprite:doResourceByCommonIndex(10, true)
     
    -- 默认为自己的 group 
    self.groupId  = self.mgrIns.groupId
    self:call("setModelLayerDisplay", false)
    self:call("setViewSwallowTouch", false)
    self.winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(self.winSize)
    
    self.offestY = 68
    self:initTitle()
    if CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_group") then 
        self:initAearNode()
    end 
     
    if  FactionCtrlIns:isViewOpen() then 
        self:initSwitchBtn()
    end

    self:initBackBtn()

    self:initGuideBtn()
   
    if  CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_buff") then 

        if FactionCtrlIns:isFactionOpen() then 
            local curFactionState = FactionCtrlIns:getFactionState()
            if  curFactionState ~= FACTION_STATE.FINAL_RANK_STATE and curFactionState ~= FACTION_STATE.FINAL_AWARD_STATE then  
                self:initViewBuffBtn() 
            end 
            
        end 
       
    end 
   
    if FactionCtrlIns:isFactionOpen() then
        local curFactionState = FactionCtrlIns:getFactionState()
        if not (isCrossServerNow() and curFactionState ~= FACTION_STATE.FIGHTING_STATE) and curFactionState ~= FACTION_STATE.CLOSE_STATE then
            self:initFactionViewBtn()
            self.factionViewBtn:setVisible(self.viewType == VIEW_TYPE.Prospect)
        end
    end

    if self.viewType == VIEW_TYPE.Medium then
        self.mediumLayer = Drequire("game.NewWorld.MediumLayer").new(true, self.groupId)
        self:addChild(self.mediumLayer)
        if self.buffBtn then 
            self.buffBtn:setVisible(false)
        end 
       
    else
        self.prospectLayer = Drequire("game.NewWorld.ProspectLayer").new(true, self.groupId)
        self:addChild(self.prospectLayer)
        if self.buffBtn then 
            self.buffBtn:setVisible(true)
        end 
        self.guideBtn:setVisible(true)
    end

    registerNodeEventHandler(self)
    self:setTag(HFVIEWPORT_VIEW_TAG)
end

function NewWorldView:initTitle()
    local topNode = cc.Node:create()

    local sp1 = CCLoadSprite:createSprite("UI-tishikuang.png")
    sp1:setFlipX(true)
    sp1:setFlipY(true)
    sp1:setAnchorPoint(ccp(1, 0))
    topNode:addChild(sp1)

    local sp2 = CCLoadSprite:createSprite("UI-tishikuang.png")
    sp2:setFlipY(true)
    sp2:setAnchorPoint(ccp(0, 0))
    topNode:addChild(sp2)

    local sp3 = CCLoadSprite:createSprite("UI-tishikuang.png")
    sp3:setFlipX(true)
    sp3:setAnchorPoint(ccp(1, 1))
    topNode:addChild(sp3)

    local sp4 = CCLoadSprite:createSprite("UI-tishikuang.png")
    sp4:setAnchorPoint(ccp(0, 1))
    topNode:addChild(sp4)

    topNode:setPosition(self.winSize.width / 2, self.winSize.height - 68)
    topNode:setLocalZOrder(168)
    topNode:setScale(0.45)
    self:addChild(topNode)

    local strName = self.viewType == VIEW_TYPE.Medium and getLang("108746") or getLang("52248023")
    local title = cc.Label:createWithSystemFont(strName, "Helvetica", 24, cc.size(0, 0))
    title:setColor(cc.c3b(220, 180, 90))
    title:setLocalZOrder(168)
    title:setPosition(self.winSize.width / 2, self.winSize.height - 68)
    self:addChild(title)
    self.m_title = title
end

function NewWorldView:initGuideBtn()
    local size = cc.Director:sharedDirector():getIFWinSize()
    self.guideBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'NewWorld_icon_play.png'))
    self.guideBtn:setPosition(size.width - 56, size.height - 66)
    self.guideBtn:setPreferredSize(cc.size(61, 58))
    self.guideBtn:setLocalZOrder(168)
    self:addChild(self.guideBtn)
    self.guideBtn:setVisible(false)

    self.guideBtn:addHandleOfControlEvent(
        function ()
            LuaScriptGuideController:getInstance():push("54073555")
        end, 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE
    )
end

function NewWorldView:initAearNode()
    

    self.configs =  FactionCtrlIns:getKingdomMapConfig()
    
    if  next(self.configs) == nil  then 
         return 
    end 
    

    local pamars  = {}
    pamars.groupId = self.groupId
    pamars.size = cc.p(250,32)
    self.mWarzoneView = Drequire("game.NewWorld.FactionWarzoneNode"):create(pamars)
    self:addChild(self.mWarzoneView)
    self.mWarzoneView:setLocalZOrder(168)
    self.mWarzoneView:setChangeSelectFunc(function(config)
       --   self:updateRewardByConfig(config)
       self.groupId =  config.id
       if  self.prospectLayer then 
            self.prospectLayer:updateWorldMap(config.id)
       end 

       if  self.mediumLayer then 
            self.mediumLayer:updateWorldMap(config.id)
       end  
         
        if self.buffBtn then 
            self.buffBtn:setVisible((self.mgrIns.groupId == config.id) and  (self.viewType == VIEW_TYPE.Prospect))  
        end 
         
    end )

    self.mWarzoneView:setPosition(self.winSize.width / 2 , self.winSize.height - 120)
end 

function NewWorldView:initBackBtn()
    self.backBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'bnt_02.png'))
    self.backBtn:setPosition(66, self.offestY)
    self.backBtn:setPreferredSize(cc.size(100, 100))
    self.backBtn:setLocalZOrder(168)
    self:addChild(self.backBtn)

    CCLoadSprite:call("doResourceByGeneralIndex", 2)
    local backSp = CCLoadSprite:call("createSprite", "icon_resource_belt.png")
    backSp:setPosition(50, 50)
    self.backBtn:addChild(backSp)

    self.backBtn:addHandleOfControlEvent(
        function ()
            if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD then
                SceneController:call("gotoScene", SCENE_ID_WORLD)
            end
            LogController:sendBiEvent("FactionMap_GotoMinimapView", {type = self.viewType})
            PopupViewController:call("removeAllPopupView")
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("MinimapView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end, 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE
    )
end



function NewWorldView:initViewBuffBtn()

    self.isBuffView = false
    self.buffBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'icon_buff.png'))
    self.buffBtn:setPosition(self.winSize.width / 2 + 110, self.winSize.height - 68)
    self.buffBtn:setPreferredSize(cc.size(54 , 58))
    self.buffBtn:setLocalZOrder(168)
    self:addChild(self.buffBtn)

    self.buffBtn:addHandleOfControlEvent(
        function ()
            gNotifierCenter:trigger("updateBuffView")
        end, 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE
    )
end

function NewWorldView:initSwitchBtn()


    self.switchBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'bnt_02.png'))
    self.switchBtn:setPosition(66, 68)

    self.offestY = 178

    self.switchBtn:setPreferredSize(cc.size(100, 100))
    self.switchBtn:setLocalZOrder(168)
    self:addChild(self.switchBtn)

    local sprName = self.viewType == VIEW_TYPE.Medium and "clash_faction_map_icon.png" or "diqiu.png"
    self.switchSp = utils.getSafeSprite( sprName,"ICON_info_shuaxin.png" )
    self.switchSp:setPosition(50, 50)
    self.switchBtn:addChild(self.switchSp)

    self.switchBtn:addHandleOfControlEvent(
        function ()
            LogController:sendBiEvent("FactionMap_ChangeView", {type = self.viewType})
            self:changeView()
        end, 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE
    )
end

function NewWorldView:initFactionViewBtn()
    self.factionViewBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'bnt_02.png'))
    self.factionViewBtn:setPosition(66, 288)
    self.factionViewBtn:setPreferredSize(cc.size(100, 100))
    self.factionViewBtn:setLocalZOrder(168)
    self:addChild(self.factionViewBtn)

    local sprName = FactionCtrlIns:getStateViewEnterSprName()
    local switchSp = getSafeSprite(sprName, "dragonBattleBtn.png")
    switchSp:setPosition(50, 50)
    self.factionViewBtn:addChild(switchSp)

    self.factionViewBtn:addHandleOfControlEvent(
        function ()
            LogController:sendBiEvent("FactionMap_GotoFactionView")
            PopupViewController:call("removeAllPopupView")
            FactionCtrlIns:showView()
        end, 
        cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE
    )
end

function NewWorldView:changeView()
    if self.viewType == VIEW_TYPE.Medium then
        if not self.prospectLayer then
            self.prospectLayer = Drequire("game.NewWorld.ProspectLayer").new(nil,self.groupId)
            self:addChild(self.prospectLayer)
        end

        self.prospectLayer:setVisible(true)
        self.prospectLayer:setMoveable(true)
        if self.mediumLayer then 
            self.mediumLayer:setVisible(false) 
            self.mediumLayer:setMoveable(false)
        end
        
        self.viewType = VIEW_TYPE.Prospect

        if self.buffBtn then 
            self.buffBtn:setVisible((self.mgrIns.groupId == self.groupId))
        end 

        LuaScriptGuideController:getInstance():push("54073550")

        if self.guideBtn then
            self.guideBtn:setVisible(true)
        end
        
    else
        if not self.mediumLayer then
            self.mediumLayer = Drequire("game.NewWorld.MediumLayer").new(nil,self.groupId)
            self:addChild(self.mediumLayer)
        end

        self.mediumLayer:setVisible(true)
        self.mediumLayer:setMoveable(true)

        if self.prospectLayer then 
            self.prospectLayer:setVisible(false)
            self.prospectLayer:setMoveable(false) 
        end

        self.viewType = VIEW_TYPE.Medium
        if self.buffBtn then 
            self.buffBtn:setVisible(false)
        end 

        if self.guideBtn then
            self.guideBtn:setVisible(false)
        end
       
    end
    local strName = self.viewType == VIEW_TYPE.Medium and getLang("108746") or getLang("52248023")
    self.m_title:setString(strName)
    if self.factionViewBtn then
        self.factionViewBtn:setVisible(self.viewType == VIEW_TYPE.Prospect)
    end
    local sprName = self.viewType == VIEW_TYPE.Medium and "clash_faction_map_icon.png" or "diqiu.png"
    local picFrame = utils.getSafeSpriteFrame( sprName, "ICON_info_shuaxin.png" )
    if picFrame then
        self.switchSp:setSpriteFrame(picFrame)
    end
end

function NewWorldView:onEnter()
    UIComponent:call("showPopupView", 5)

    local eventDispatcher = cc.Director:sharedDirector():getEventDispatcher()
	local imscene = ImperialScene:call("getInstance")
	if imscene then
		imscene:call("setUnMoveScence", true)
		imscene:call("hideBuildBtnView")

		local viewPort = imscene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

	local wrdScene = WorldMapView:call("instance")
	if wrdScene then
		wrdScene:call("setUnMoveScence", true)
		wrdScene:call("closeCurrentTile")

		local viewPort = wrdScene:call("getHFViewport")
		if viewPort then
			eventDispatcher:pauseEventListenersForTarget(viewPort)
		end
	end

    registerScriptObserver(self, self.showGuid, "Msg_Oldking_Information_Icon")
    if self.viewType == VIEW_TYPE.Prospect then
        LuaScriptGuideController:getInstance():push("54073550")
    end
end

function NewWorldView:onExit()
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

    unregisterScriptObserver(self, "Msg_Oldking_Information_Icon")
end

function NewWorldView:showGuid()
    local view = Drequire("game.NewWorld.FactionKingdomFallingStoneView"):create()
	PopupViewController:addPopupView(view)
end

return NewWorldView
