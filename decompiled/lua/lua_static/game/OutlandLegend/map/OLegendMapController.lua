---- 异界传奇
local OLegendMapController = class("OLegendMapController")
local _OLMapInstance = nil


OLegendMapController.MPointState = {
    LOCKED = 0, --未解锁  --加锁 --灰
    UNLOCKED = 1,--已解锁
    UNACAILBLE = 2,--不可解锁
    LOCKED_CANNOT_PLAY = 3,--互斥不可进入
    UNLOCKED_CAN_PLAY = 4,--互斥可进入
}

function OLegendMapController.getInstance()
    if not _OLMapInstance then
        _OLMapInstance = OLegendMapController.new()
        _OLMapInstance:init()
    end

    return _OLMapInstance
end

function OLegendMapController:ctor()
   
end


function OLegendMapController:init()
    -- model
    self.mapModule = require('game.OutlandLegend.map.OLegendMapModule'):create()
    self.mapPointList = {}
end

--判断是否在某个状态
function OLegendMapController:isMPointStatus(id,status)
    return tonumber(self:getMPointStatus(id))  == status
end 

--地图点状态
function OLegendMapController:getMPointStatus(id)
    return  self.mapModule:getMPointStatus(id)
end 
function OLegendMapController:getMapModule()
    return self.mapModule
end 


function OLegendMapController:getMapPointInfo(pointId)
     
    local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

    local mapConfig = self.mapModule:getMapConfig() 
    local pointArr = mapConfig[OL_Controller.m_OLAreaId] 
    
    if not pointArr then 
        return
    end 

    local data  = {}
    data.baseData = pointArr[pointId] or  {} 
    data.status = self.mapModule:getMPointStatus(pointId)

    
    return  data
end  
function OLegendMapController:getMapPointData(m_OLAreaId)

    
    if self.mapPointList[m_OLAreaId]  then 
        return self.mapPointList[m_OLAreaId]
    end 
    self.mapPointList[m_OLAreaId] = {}
    local mapConfig = self.mapModule:getMapConfig() 
    for k, v in pairs(mapConfig[m_OLAreaId] or {}) do 
		local data = {}
		data.baseData = v 
		data.status = self.mapModule:getMPointStatus(k)
        self.mapPointList[m_OLAreaId][v.point_Id] = data
		--table.insert(self.mapPointList[m_OLAreaId],data)
	end 
   
    return self.mapPointList[m_OLAreaId]
end 


function OLegendMapController:updateMapPoint(node,pointId,status)
    
    local config = self:getMapPointInfo(pointId)
    local baseData = config.baseData
    if  node:getChildByTag(1001) then 
        node:getChildByTag(1001):removeFromParent()
    end 

    if  node:getChildByTag(1002) then 
        node:getChildByTag(1002):removeFromParent()
    end 

    local pngName = baseData.area_icon
    local bg = node:getChildByTag(999)

    if status == self.MPointState.LOCKED then 
         
        local icon = CCLoadSprite:createSprite(pngName..".png")
        CCCommonUtilsForLua:call("setSpriteGray",icon,true)--蛋糕置灰
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)

        local img1 = CCLoadSprite:createSprite("ui_oLegend_suo.png")  
        img1:setAnchorPoint(ccp(0.5,0.5))
        img1:setTag(1002)
        img1:setPositionY(bg:getContentSize().height/2 + 36)
        node:addChild(img1)

    elseif status == self.MPointState.UNLOCKED or status == self.MPointState.UNLOCKED_CAN_PLAY then 

        local icon = CCLoadSprite:createSprite(pngName..".png")
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)
 
    elseif status == self.MPointState.UNACAILBLE then
         
        local icon = CCLoadSprite:createSprite("ui_oLegend_witansuo.png")
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)

      

    elseif status == self.MPointState.LOCKED_CANNOT_PLAY then
       
        local icon = CCLoadSprite:createSprite(pngName..".png")
        CCCommonUtilsForLua:call("setSpriteGray",icon,true)--蛋糕置灰
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001) 
        node:addChild(icon)
         
      
       
    end 
end 
function OLegendMapController:getMapPointIcon(config,status,selectId)
    
    local node = CCNode:create()

    local bg = CCLoadSprite:createSprite("ui_oLegend_dibiao_da.png")
	bg:setAnchorPoint(ccp(0.5,0))
    bg:setTag(999)
    node:addChild(bg)

    
  --  config.area_icon
     local pngName = config.area_icon
    

    if status == self.MPointState.LOCKED then 
         
        local icon = CCLoadSprite:createSprite(pngName..".png")
        CCCommonUtilsForLua:call("setSpriteGray",icon,true)--蛋糕置灰
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)
         
        local img1 = CCLoadSprite:createSprite("ui_oLegend_suo.png")  
        img1:setAnchorPoint(ccp(0.5,0.5))
        img1:setTag(1002)
        img1:setPositionY(bg:getContentSize().height/2 + 36)
        node:addChild(img1)
        
    elseif status == self.MPointState.UNLOCKED or status == self.MPointState.UNLOCKED_CAN_PLAY then 

        local icon = CCLoadSprite:createSprite(pngName..".png")
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)
 
    elseif status == self.MPointState.UNACAILBLE then
         
        local icon = CCLoadSprite:createSprite("ui_oLegend_witansuo.png")
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)

      

    elseif status == self.MPointState.LOCKED_CANNOT_PLAY then
       
        local icon = CCLoadSprite:createSprite(pngName..".png")
        CCCommonUtilsForLua:call("setSpriteGray",icon,true)--蛋糕置灰
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPositionY(bg:getContentSize().height/2 + 36)
        icon:setTag(1001)
        node:addChild(icon)
        
    end 

    local nodeName = CCNode:create()
    nodeName:setTag(1003)
    node:addChild(nodeName)

    local nameBg = CCLoadSprite:createSprite("ui_oLegend_diming_da.png")
    nameBg:setAnchorPoint(ccp(0.5,0.5))
    nameBg:setScale(1.5)
    nameBg:setPositionY(-20)
    nodeName:addChild(nameBg)
    
    local label = CCLabelIF:call("create1", getLang(config.area_name))
    label:call("setFontSize", 36)
    label:call("setColor",cc.c3b(251,235,187))
    label:setPositionY(-20)
    label:setAnchorPoint(ccp(0.5, 0.5))
    nodeName:addChild(label)
    
    
    local bg1 = CCLoadSprite:createSprite("ui_oLegend_dibiao_xz.png")
	bg1:setAnchorPoint(ccp(0.5,0))
    bg1:setTag(998)
    bg1:setZOrder(999)
    bg1:setScale(2)
    bg1:setVisible(config.point_Id == selectId)
    node:addChild(bg1)
    

    return node 

end 


return OLegendMapController
