--HeroViewCell部分

local newHeroCellForLua = class("newHeroCellForLua",
	function ()
		return cc.Layer:create()
	end)

newHeroCellForLua.__index = newHeroCellForLua

function newHeroCellForLua:create(heroId)
	local node = newHeroCellForLua.new()
	Drequire("game.newHero.newHeroCellForLua_ui"):create(node) 
	return node
end


function newHeroCellForLua:refreshCell(heroId)
	local info = HeroController:call("getInstance"):call("getHeroInfoByHeroId",heroId)
	if info == nil then
		return false
	end
	self:setData(heroId)
    self.touchLayer = cc.Layer:create()
    self.ui.m_touchNode:removeAllChildren()
    self.ui.m_touchNode:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)       
	return true
end

function newHeroCellForLua:setData(heroId )
	self.m_heroId =  heroId
    local info = HeroController:call("getInstance"):call("getHeroInfoByHeroId",self.m_heroId)
    if info == nil then return end

    self.ui.m_heroNode:removeAllChildren()
    local icon = info:call("getNativeIconStr")
    local sp = CCLoadSprite:call("createSprite",icon)
    self.ui.m_heroNode:addChild(sp)

    local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))
    if minfo == nil then
    	CCCommonUtilsForLua:call("setSpriteGray",sp,true)
    	self.ui.m_heroLockSprite:setVisible(true)
    	self.ui.m_heroLvNode:setVisible(false)
    else
    	self.ui.m_heroLockSprite:setVisible(false)
    	self.ui.m_heroLvNode:setVisible(true)
    	self.ui.m_heroLvLabel:setString(getLang("155052",CC_ITOA(info:call("getLevel"))))
    end


    CCCommonUtilsForLua:call("setSpriteMaxSize",sp,66,true)
end

function newHeroCellForLua:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function newHeroCellForLua:onTouchMoved(x,y)
    -- body
end

function newHeroCellForLua:onTouchEnded(x,y)
    if isTouchInside(self.ui.m_touchNode,x,y) then
        --dump(self.m_heroId,"hanxiao heroId is")
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tostring(self.m_heroId)), "heroId")
        CCSafeNotificationCenter:call("postNotification", "onClickHeroIcon",dict)
    end
end

function newHeroCellForLua:onEnter()

end

function newHeroCellForLua:onExit( ... )
	-- body
end

return newHeroCellForLua