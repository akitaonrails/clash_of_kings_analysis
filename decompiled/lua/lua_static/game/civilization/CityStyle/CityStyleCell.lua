local RaceSettingBarCell = Drequire("game.civilization.raceSetting.RaceSettingBarCell")

local cellHeight = 50
local arrorRotateAngle = 90
local topPosY = 0
local tableViewPosY = 0
local heightAdd = 20
-------------------------------------------- CityStyleCell Start --------------------------------------------
local CityStyleCell = class("CityStyleCell", CCTableViewCell)

function CityStyleCell:ctor()
    self.icon = cc.Sprite:create()
    self.icon:setPosition(58, 64)
    self.selectIcon = CCLoadSprite:createSprite("Style_xuanzhong.png")
    self.selectIcon:setPosition(58, 64)
    self.selectIcon:setVisible(false)
    self:addChild(self.icon)
    self:addChild(self.selectIcon)
    self:registerTouch()

    registerNodeEventHandler(self)
end

function CityStyleCell:registerTouch( ... )
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
          self:onTouchEnded(x, y)
        end
    end
    
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end


function CityStyleCell:refreshCell(info, idx)
    self.info = info

    local sf = CCLoadSprite:call("loadResource", info.icon .. ".png")
    if sf then self.icon:setSpriteFrame(sf) end

    self:checkSelect()
end

function CityStyleCell:getStyle()
    return atoi(self.info.civilization_type)
end

function CityStyleCell:checkSelect()
    if self.info and self.info.cb(self.info.civilization_type) then 
        self.icon:setScale(1.0)
        self.selectIcon:setVisible(true)
    else
        self.icon:setScale(0.8)
        self.selectIcon:setVisible(false)
    end
end

function CityStyleCell:onEnter()
    registerScriptObserver(self, self.checkSelect, "msg.cityStyle.select")
end

function CityStyleCell:onExit()
    unregisterScriptObserver(self, "msg.cityStyle.select")
end

function CityStyleCell:onTouchBegan( x,y )
    if  touchInside(self.icon, x, y) then
        self:setScale(0.95)
        return true
    end
    
    return false
end
  
function CityStyleCell:onTouchEnded( x,y ) 
    if  touchInside(self.icon, x, y) then
        self:setScale(1.0)
        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(self:getStyle()), "style")
        CCSafeNotificationCenter:postNotification("CityStyleView:refreshSelect", dict)
    end
end

-------------------------------------------- CityStyleCell End --------------------------------------------

return CityStyleCell