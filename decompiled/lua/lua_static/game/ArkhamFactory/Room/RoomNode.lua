--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        房间 显示 节点                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomNode = class("RoomNode", cc.Node)

--[[********************************************************************************************
 * initView -- 设置房间 视图                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config       : 房间的配置数据，来源于配置表                                                *
 *       lock         : 房间是否上锁                                                             *
 *       show         : 房间是否显示                                                             *
 *                                                                                             *
 *=============================================================================================]]
function RoomNode:initView(config, lock, show, roomIconNode, roomLockNode, roomTestNode, mapNode)
    self.m_mapNode = mapNode
    self.config = config
    self.lock = lock
    self.handler = Drequire("game.ArkhamFactory.RoomHandler.RoomHandlerFactory").new():createHandlerWithConfig(self.config)
    self.locker = Drequire("game.ArkhamFactory.RoomLockModule.RoomLockModuleFactory").new():createLockModuleWithConfig(self.config)

    self.bg = CCLoadSprite:call("createScale9Sprite", "room_bg.png")
    self:addChild( self.bg )

    local roomWidth = ArkhamFactoryController:getRoomWidth()
    local roomHeight = ArkhamFactoryController:getRoomHeight()
    local scaleX = roomWidth /  self.bg:getContentSize().width
    local scaleY = roomHeight /  self.bg:getContentSize().height

    --dump(roomWidth)
    --dump(bg:getContentSize().width)
    --dump(scaleX)

    self.bg:setScaleX( scaleX )
    self.bg:setScaleY( scaleY )

    if self.config.offsetPos_scale ~= nil then 
        local offsetPos_scale = string.split(self.config.offsetPos_scale,";")
        self.bg:setPosition(cc.p( tonumber(offsetPos_scale[1]), tonumber(offsetPos_scale[2]) ))
        self.bg:setScale( tonumber(offsetPos_scale[3]) )
    end

    self.roomIconNodeLayer = roomIconNode
    if self.config.icon then 
        self.icon = ArkhamFactoryController:getSpriteRes( self.config.icon )
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.icon, ArkhamFactoryController:getRoomIconMaxSize(), true)
        self.icon:setPosition(cc.p(self:getPositionX(), self:getPositionY()))
        roomIconNode:addChild( self.icon )
    end

    if lock then 
        self.lockImg = ArkhamFactoryController:getSpriteRes("room_lock")
        self.lockImg:setPosition(cc.p(self:getPositionX(), self:getPositionY()))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.lockImg, ArkhamFactoryController:getRoomIconMaxSize(), true)
        roomLockNode:addChild( self.lockImg )

        local isShow = ArkhamFactoryController:roomLightVisble(config.areaId,config.id)
        if isShow then
            -- 添加新开节点动效
            self.lightAni = utils.createSpineAnimation("sk_akamu_goldlight.atlas", "akamu_goldlight.json")
            if self.lightAni then
                self.lightAni:setPosition(cc.p(self:getPositionX(), self:getPositionY()))
                roomLockNode:addChild(self.lightAni)
                self.lightAni:setAnimation(0, "animation", true)
            end
        end
    end

    if config.room_module == "1" then 
        -- self.m_lbLevel = cc.Label:createWithSystemFont("MAX" , "Helvetica", 22, cc.size(0.0,0))
        -- self.m_lbLevel:setColor(cc.c3b(251, 235, 187))
        -- self.m_lbLevel:setAnchorPoint(ccp(1, 1))
        -- local size = self.bg:getContentSize()
        -- local scale = self.bg:getScaleX()
        -- self.m_lbLevel:setPosition(cc.p(self:getPositionX() + size.width/2 * scale - 8, self:getPositionY() + size.height/2 * scale - 9))
        -- roomTestNode:addChild(self.m_lbLevel)
        -- self.m_lbLevel:setVisible(self:isMaxLevel(self.m_mapNode:getLevelById(self.config.id)))

        self.m_lbLevel = ArkhamFactoryController:getSpriteRes("Common666_MAXtiaose")
        self.m_lbLevel:setAnchorPoint(ccp(1, 1))
        local size = self.bg:getContentSize()
        local scale = self.bg:getScaleX()
        self.m_lbLevel:setPosition(cc.p(self:getPositionX() + size.width/2 * scale - 6, self:getPositionY() + size.height/2 * scale - 14 + self.m_lbLevel:getContentSize().height))
        roomLockNode:addChild( self.m_lbLevel )
        self.m_lbLevel:setVisible(self:isMaxLevel(self.m_mapNode:getLevelById(self.config.id)))
    end

    -- if utils.isTestServer() then 
    --     self.idlabel = cc.Label:createWithSystemFont(config.id , "Helvetica", 22, cc.size(0.0,0))
    --     self.idlabel:setColor(cc.c3b(255, 0, 255))
    --     self.idlabel:setPosition(cc.p(self:getPositionX(), self:getPositionY()))
    --     roomTestNode:addChild(self.idlabel)
    -- end

    self.isShow = show
    self:setVisible( show )

    --click
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:registerScriptTouchHandler(onTouch)
    self.touchLayer:setSwallowsTouches(false)
end

--[[********************************************************************************************
 * isMaxLevel -- 判断传入的等级是否是最高等级                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       level : 要判断的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function RoomNode:isMaxLevel(level)
    if self.maxLevel == nil then 
        self.maxLevel = 0
        if not self.levelConfig then
            self.levelConfig = ArkhamFactoryController:findRoomLevelConfigByGroupId(self.config.upgrade_group)
        end
        if not self.levelConfig then
            return false
        end
        for _, v in pairs(self.levelConfig) do
            if tonumber(v.level) > self.maxLevel then 
                self.maxLevel = tonumber(v.level)
            end
        end
    end
    return tonumber(level) >= tonumber(self.maxLevel)
end

--[[********************************************************************************************
 * unLock -- 解锁房间                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function RoomNode:unLock()
    if self.lockImg ~= nil then 
        self.lockImg:removeFromParent()
        self.lockImg = nil
    end
    if self.lightAni then
        self.lightAni:removeFromParent()
        self.lightAni = nil
    end
    self.lock = false
end

--[[********************************************************************************************
 * setShow -- 设置房间是否显示                                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       show : 是否显示                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function RoomNode:setShow(show)
    self.isShow = show
    self:setVisible( show )
    if self.icon ~= nil then 
        self.icon:setVisible( show )
    end
    if self.lockImg ~= nil then 
        self.lockImg:setVisible( show )
    end
    if self.lightAni ~= nil then
        self.lightAni:setVisible(show)
    end
    if self.idlabel ~= nil then 
        self.idlabel:setVisible( show )
    end
    if self.m_lbLevel ~= nil then 
        self.m_lbLevel:setVisible( show and self:isMaxLevel(self.m_mapNode:getLevelById(self.config.id)) )
    end
end

function RoomNode:setUpdateFlag(flag)
    -- if flag then 
    --     if self.flagimg == nil then 
    --         self.flagimg = CCLoadSprite:call("createSprite", "Common666_datanhao.png")
    --         self.flagimg:setPosition(cc.p(self:getPositionX(), self:getPositionY()))
    --         self.roomIconNodeLayer:addChild( self.flagimg )
    --     end
    -- else
    --     if self.flagimg ~= nil then 
    --         self.flagimg:removeFromParent()
    --         self.flagimg = nil
    --     end
    -- end

    if self.m_lbLevel then
        self.m_lbLevel:setVisible(self:isMaxLevel(self.m_mapNode:getLevelById(self.config.id)))
    end

    if flag then 
        if self.canUpdateAnim ~= nil then return end
        self.canUpdateAnim = utils.createSpineAnimation("sk_akamu_tanhao.atlas", "akamu_tanhao.json")
        if self.canUpdateAnim then
            self.canUpdateAnim:setPosition(cc.p(self:getPositionX(), self:getPositionY()))
            self.roomIconNodeLayer:addChild( self.canUpdateAnim )
            self.canUpdateAnim:setAnimation(0, "animation", true)
        end
    else
        if self.canUpdateAnim == nil then return end
        self.canUpdateAnim:removeFromParent()
        self.canUpdateAnim = nil
    end
end

--[[********************************************************************************************
 * reDraw -- 更具当前数据状态重绘视图                                                              *
 *                                                                                             *
 *=============================================================================================]]
function RoomNode:reDraw()
    self:setVisible( self.isShow )
    if not self.lock and self.lockImg ~= nil then 
        self.lockImg:removeFromParent()
        self.lockImg = nil
    end
end

--[[********************************************************************************************
 * enter -- 进入当前房间                                                                         *
 *                                                                                             *
 *=============================================================================================]]
function RoomNode:enter()
    if self.locker:canLock() then 
        self.handler:doAction(self.lock)
    else
        self.locker:doAction()
    end
end

--[[********************************************************************************************
* onTouchBegan -- 按钮点击, 如果点中了图标，且当前房间可显示，则进入房间                               *
*                                                                                             *
*=============================================================================================]]
function RoomNode:onTouchBegan(x, y)
    if isTouchInside(self.bg, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)
	else
		self.onTouch = false
	end
	return self.onTouch
end

function RoomNode:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.bg, x, y) and self:isVisible() then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self:enter()
	end
end

return RoomNode