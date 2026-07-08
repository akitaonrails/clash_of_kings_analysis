--[[ 
    建筑解锁
    @author: Awen
    @date: 2021-03-03
 ]]
local FunBuildUnlockDialog = class("FunBuildUnlockDialog", function() return PopupBaseView:create() end)

function FunBuildUnlockDialog.create(funConfig)
    local view = FunBuildUnlockDialog.new()
    Drequire("game.city.FunBuildUnlockDialog_ui"):create(view, 0)
    view:initView(funConfig)
    return view
end

function FunBuildUnlockDialog:initView(funConfig)
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("loadDynamicResourceByName", "medal")
    CCLoadSprite:call("loadDynamicResourceByName", "Tournament_face")
    CCLoadSprite:call("loadDynamicResourceByName", "RunningRing_face")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Npc_Angel_face")
	loadLuaResource("Imperial/Imperial_22.plist")

    self.funConfig = funConfig
    registerTouchHandler(self)

    local dpath = cc.FileUtils:getInstance():getWritablePath()
	local spineJson = string.format("%sdresource/newchapter.json", dpath)
	local spineAtlas = string.format("%sdresource/sk_FunUnlock_face.atlas", dpath)
    if cc.FileUtils:getInstance():isFileExist(spineJson) and cc.FileUtils:getInstance():isFileExist(spineAtlas) then 
		local animationObj = IFSkeletonAnimation:call("create", spineJson, spineAtlas)
		if animationObj then 
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, "animation1", false)
			self.ui.m_nodeBg:addChild(animationObj)
		end
	end

    local _params = {}
    _params.tblParticles ={"newchapter_lizi_diandian.plist", "newchapter_lizi_guang.plist"}
    _params.tblPositions = {cc.p(0,0),cc.p(0,0)}
    _params.isCreateNewParNode = true
    _params.scale = 1
    self.ui.m_nodeParticle:addChild(createParticlesNode(_params))

    local config = FunOpenController:getFunConfig(self.funConfig.FunctionString)
    if config then
        if config.icon then
            local icon = CCLoadSprite:createSprite(config.icon)
            CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 280, true)
            self.ui.m_nodeIcon:addChild(icon)
    
            icon:setOpacity(0)
            icon:runAction(
                cc.Sequence:create(
                    cc.DelayTime:create(0.5),
                    cc.FadeIn:create(0.5)
                )
            )
        elseif config.json and config.atlas then
            spineJson = string.format("%sdresource/%s", dpath, config.json)
            spineAtlas = string.format("%sdresource/%s", dpath, config.atlas)
            if cc.FileUtils:getInstance():isFileExist(spineJson) and cc.FileUtils:getInstance():isFileExist(spineAtlas) then 
                local animationObj = IFSkeletonAnimation:call("create", spineJson, spineAtlas)
                if animationObj then 
                    animationObj:setToSetupPose()
                    animationObj:setAnimation(0, config.animName, true)
                    self.ui.m_nodeIcon:addChild(animationObj)
    
                    self.ui.m_nodeIcon:runAction(
                        cc.Sequence:create(
                            cc.Hide:create(),
                            cc.DelayTime:create(0.5),
                            cc.Show:create()
                        )
                    )
                end
            end
        end
    end

    if self.funConfig then
        self.ui.m_labelTitle:setString(string.format("%s: %s", getLang("169869"), getLang(self.funConfig.FunctionName)))--169869=解锁
        self.ui.m_labelDesc:setString(getLang(self.funConfig.Functionstr))

        if self.funConfig.Type == "1" or self.funConfig.Type == "4" then
            self:call("setModelLayerDisplay", false)
        end
    end
end

function FunBuildUnlockDialog:onEnter()
end

function FunBuildUnlockDialog:onExit()
    FunOpenController:showFunUnlockDialog()
end

-------------------------------------------------------------- 
function FunBuildUnlockDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_nodeTouch, x, y) then
        return false
    end
    return true
end

function FunBuildUnlockDialog:onTouchMoved(x, y)
end

function FunBuildUnlockDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_nodeTouch, x, y) and 
       not isTouchInsideVis(self.ui.m_nodeTouch, self.touchX, self.touchY) 
    then
        self.ui.m_labelTitle:setVisible(false)
        if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN and (self.funConfig.Type == "1" or self.funConfig.Type == "4") then
            self.ui.m_node:runAction(
                cc.Sequence:create(
                    cc.Hide:create(),
                    cc.CallFunc:create(
                        function()
                            local funId_int = atoi(self.funConfig.FunctionString)
                            local scene = ImperialScene:call("getInstance")
                            if scene then
                                if self.funConfig.Type == "1" then
                                    scene:call("onMoveToBuild", funId_int)
                                elseif self.funConfig.Type == "4" then
                                    scene:call("onMoveToSpeBuildAndPlay", funId_int)
                                end
                            end
                            
                            local buildKey = FunBuildController:call("getMaxLvBuildByType", funId_int)
                            CCSafeNotificationCenter:postNotification("msg_stop_build_shadow", CCString:create(buildKey))
                        end ),
                    cc.DelayTime:create(0.5),
                    cc.CallFunc:create(
                        function()
                            self:closeSelf()
                        end )
                )
            )
        else
            self:closeSelf()
        end
    end
end

return FunBuildUnlockDialog