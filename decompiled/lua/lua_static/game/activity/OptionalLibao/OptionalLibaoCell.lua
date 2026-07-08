-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 1级菜单Cell

local OptionalLibaoCell = class("OptionalLibaoCell", cc.TableViewCell)
function OptionalLibaoCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"OptionalLibaoCell.ccbi",0,nil,true)
    self:initCell()
    self:initParticle()
end

function OptionalLibaoCell:initCell()
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function OptionalLibaoCell:initParticle( )
    self.ui.m_nodeLight:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particles={"baoxiang_dian","baoxiang_shine","baoxiang_beig"}
    for k,v in pairs(particles) do
        local particle = ParticleController:call("createParticleForLua", plistPath..v..".plist")
        if particle then 
            particle:setContentSize(cc.size(99999,99999))
            self.ui.m_nodeLight:addChild(particle)
        end
    end
    self.ui.m_bottomNode:removeAllChildren()
    local plistPath2 = rootPath.."skinparticle/baoxiang_diguang.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath2)
    if particle then 
        particle:setContentSize(cc.size(99999,99999))
        self.ui.m_bottomNode:addChild(particle)
    end
end

function OptionalLibaoCell:refreshCell( info, idx )
    self.idx = idx
    if not self.selectCb or not self.selectEvent then
        self.selectCb = info.selectCb
        self.selectEvent = info.selectEvent
        self.selectEvent:remove(self.onSelect ,self)
        self.selectEvent:add(self.onSelect ,self)
    end

    local sf = CCLoadSprite:call("getSF", info.boxSprName)
    if sf then
        self.ui.m_sprBox:setSpriteFrame(sf)
    end

    self.ui.m_discoutTxt:setString(info.discount..'%')

    self:onSelect( )
end

function OptionalLibaoCell:onSelect( )
    if self.selectCb and self.selectCb(self.idx) then
        self.ui.m_nodeLight:setVisible( true )
        self.ui.m_bottomSpr:setVisible( true )
        self.ui.m_bottomNode:setVisible( true )
    else
        self.ui.m_nodeLight:setVisible( false )
        self.ui.m_bottomSpr:setVisible( false )
        self.ui.m_bottomNode:setVisible( false )
    end
end

function OptionalLibaoCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function OptionalLibaoCell:onTouchMoved(x, y)
end

function OptionalLibaoCell:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then 
    	return 
    end
    local tbl = { index = self.idx }
    self.selectEvent:emit(tbl)
end

function OptionalLibaoCell:onCleanup( )
end

function OptionalLibaoCell:onEnter( )
    if self.selectEvent then
        self.selectEvent:add(self.onSelect ,self)
    end
end

function OptionalLibaoCell:onExit( )
    if self.selectEvent then
        self.selectEvent:remove(self.onSelect ,self)
    end
end

return OptionalLibaoCell