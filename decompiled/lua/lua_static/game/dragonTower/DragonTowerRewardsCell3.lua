DragonTowerRewardsCell3 = class("DragonTowerRewardsCell3",
	function()
        return cc.Layer:create()
    end
)

function DragonTowerRewardsCell3:create(param)
    local view = DragonTowerRewardsCell3.new()
    Drequire("game.dragonTower.DragonTowerRewardsCell3_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function DragonTowerRewardsCell3:initView()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    -- self.ui.m_rootNode:setVisible(false)
    -- self.isDeploy = false
    
    return true
end


function DragonTowerRewardsCell3:refreshCell(info)   
    self.layerNum = info
    self.ui.m_pLabelLayerNum:setString(getLang("52512418", info))
end



function DragonTowerRewardsCell3:onTouchBegan(x, y)
    if not self:isVisible(true) then
        return false
    end
    self.m_touchPos = {}
    self.m_touchPos.x = x 
    self.m_touchPos.y = y
    return isTouchInside(self.ui.m_pLayer, x, y) 
end

function DragonTowerRewardsCell3:onTouchMoved(x, y)
	-- dump("hxq cell onTouchMoved")
    
end

function DragonTowerRewardsCell3:onTouchEnded(x, y)
     
    if isTouchInside(self.ui.m_pLayer, x, y)  and   math.abs(self.m_touchPos.y - y) < 5   then
        -- body
        gNotifierCenter:trigger("CHOSE_LAYER_UPDATE", {num = self.layerNum})
    end
   
end

function DragonTowerRewardsCell3:onEnter()
	-- body
end

function DragonTowerRewardsCell3:onExit()
	-- body
end

return DragonTowerRewardsCell3