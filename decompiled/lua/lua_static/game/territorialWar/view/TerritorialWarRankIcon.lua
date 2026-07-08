--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          积分排行版入口                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarRankIcon = class("TerritorialWarRankIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarRankIcon.create(nodeSize, contentSize)
    local view = TerritorialWarRankIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end
    return false
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRankIcon:initView(nodeSize, contentSize)
    local serverType = PlayerInfoController:getServerType()
    -- dump(serverType)
	if serverType ~= ServerType.SERVER_TERRITORIAL_WAR then
        return false
    end

    self.onTouchTime = 0
    self:setContentSize(nodeSize)
    --背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    self:addChild(bg)
    --头像
    self.m_icon = getSafeSprite("item006.png", "item006.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 3)
    CCCommonUtilsForLua:setSpriteMaxSize(self.m_icon, 65, true)
    self:addChild(self.m_icon)
    self.m_sceneId = SceneController:call("getCurrentSceneId")
    self:onSceneChanged(self.m_sceneId)
    return true
end

--[[********************************************************************************************
* onSceneChanged -- 场景变化时调用                                                               *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRankIcon:onSceneChanged(sceneId)
    self.m_sceneId = sceneId
    self:setVisible(false)
    if TerritorialWarController == nil then 
        require("game.territorialWar.TerritorialWarController")
    end
    TerritorialWarController.getInstance():hideLogView()
    TerritorialWarController.getInstance():hideSeedTimeBar()
    TerritorialWarController.getInstance():hideCountDownPanel()
    if sceneId == SCENE_ID_WORLD and self:isOpenInBattleField() then
        self:setVisible(true)
        TerritorialWarController.getInstance():reqAllBuildLog()
        TerritorialWarController.getInstance():getCarriageInfo()
        TerritorialWarController.getInstance():showLogView()

        TerritorialWarController.getInstance():checkAndPlayGuide()
        local prepareEndTime = GlobalData:call("shared"):getProperty("TWPrepareEndTime") / 1000
        TerritorialWarController.getInstance():showSeedTimeBar( math.ceil(prepareEndTime) )
    end
end

--[[********************************************************************************************
* isOpenInBattleField -- 判断当前是否在战场地图                                                   *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRankIcon:isOpenInBattleField()
    local isOpen = false
    local serverType = PlayerInfoController:getServerType()
    if serverType == ServerType.SERVER_TERRITORIAL_WAR then
        isOpen = true
    end
    return isOpen
end

--[[********************************************************************************************
* touchEvent -- 点击打开 积分面板                                                                *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarRankIcon:touchEvent()
    --防止点爆
    local curTime = getTimeStamp()
    if curTime - self.onTouchTime < 1 then        
        return
    end
    self.onTouchTime = curTime
    TerritorialWarController.getInstance():openScoreInfoWindow()
end

return TerritorialWarRankIcon