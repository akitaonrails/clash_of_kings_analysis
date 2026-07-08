--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           区域节点                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryAreaNode = class("ArkhamFactoryAreaNode", cc.Node)


--[[********************************************************************************************
 * initView -- 根据配置文件初始化区域节点图像                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config : 区域配置信息                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNode:initView(config)
    self.config = config
    --dump(config)
    --icon图
    local pos_scale = string.split(self.config.pos_scale,";")
    self.icon = ArkhamFactoryController:getSpriteRes(config.icon)
    self.icon:setScale( tonumber(pos_scale[3]) )
    self:addChild(self.icon)

    self.minX = tonumber(pos_scale[1]) - tonumber(pos_scale[3]) * self.icon:getContentSize().width/2
    self.maxX = tonumber(pos_scale[1]) + tonumber(pos_scale[3]) * self.icon:getContentSize().width/2
    self.minY = tonumber(pos_scale[2]) - tonumber(pos_scale[3]) * self.icon:getContentSize().height/2
    self.maxY = tonumber(pos_scale[2]) + tonumber(pos_scale[3]) * self.icon:getContentSize().height/2

    --标题
    local name_offset = string.split(self.config.name_offset,";")
    self.titleLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.titleLabel:setColor(cc.c3b(140, 123, 69))
    self.titleLabel:setPosition(cc.p(tonumber(name_offset[1]), tonumber(name_offset[2])))
    self.titleLabel:setString( getLang(self.config.area_name) )

    -- if utils.isTestServer() then 
    --     self.titleLabel:setString( getLang(self.config.area_name) .. self.config.id )
    -- end

    --标题背景
    local namebg = CCLoadSprite:call("createScale9Sprite", "Common666_xinxiBG_02.png")
    namebg:setPosition(cc.p(tonumber(name_offset[1]), tonumber(name_offset[2])))
    if self.titleLabel:getContentSize().width > namebg:getContentSize().width then 
        local size = self.titleLabel:getContentSize()
        size.height = namebg:getContentSize().height
        size.width = size.width + 40
        namebg:setContentSize( size )
    end

    self:addChild(namebg)
    self:addChild(self.titleLabel)

    --根据namebg的包围盒尺寸跟 icon 的比较一下，计算出最终的包围盒
    local labelMinX = tonumber(pos_scale[1]) + tonumber(name_offset[1]) - self.titleLabel:getContentSize().width/2
    local labelMaxX = tonumber(pos_scale[1]) + tonumber(name_offset[1]) + self.titleLabel:getContentSize().width/2
    local labelMinY = tonumber(pos_scale[2]) + tonumber(name_offset[2]) - self.titleLabel:getContentSize().height/2
    local labelMaxY = tonumber(pos_scale[2]) + tonumber(name_offset[2]) + self.titleLabel:getContentSize().height/2

    if labelMinX < self.minX then 
        self.minX = labelMinX
    end
    if labelMaxX > self.maxX then 
        self.maxX = labelMaxX
    end
    if labelMinY < self.minY then 
        self.minY = labelMinY
    end
    if labelMaxY > self.maxY then 
        self.maxY = labelMaxY
    end

    

    --自身坐标
    self:setPosition(cc.p( tonumber(pos_scale[1]), tonumber(pos_scale[2]) ))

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

function ArkhamFactoryAreaNode:reDraw()
    self:setVisible(not self.lock)
end

--[[********************************************************************************************
 * setLock -- 设置当前区域锁定状态， 状态应该来源于服务器                                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       lock : 锁定状态                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNode:setLock(lock)
    self.lock = lock
    -- CCCommonUtilsForLua:call("setSpriteGray", self.icon, lock)
    self:setVisible(not lock)
end

function ArkhamFactoryAreaNode:creatLightAnim(areaId)
    local isShow = ArkhamFactoryController:areaLightVisble(areaId)
    if isShow then 
        -- 添加新开节点动效
        local spineNode = cc.Node:create()
        self.lightAni = utils.createSpineAnimation("sk_akamu_goldlight.atlas", "akamu_goldlight.json")
        if self.lightAni then
            self:addChild(self.lightAni)
            self.lightAni:setAnimation(0, "animation", true)
        end
    end
end

function ArkhamFactoryAreaNode:setLightVisible(areaId)
    if self.lightAni then
        local isShow = ArkhamFactoryController:areaLightVisble(areaId)
        self.lightAni:setVisible(isShow)
    end
end

 --[[********************************************************************************************
 * onTouchBegan -- 按钮点击                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaNode:onTouchBegan(x, y)
    if isTouchInside(self.icon, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)
	else
		self.onTouch = false
	end
	return self.onTouch
end

function ArkhamFactoryAreaNode:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.icon, x, y) and not self.lock then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		ArkhamFactoryController:enterRoomMapWithAreaId(self.config.id)
	end
end


return ArkhamFactoryAreaNode