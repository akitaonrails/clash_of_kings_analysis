local ArtillerySelectCell = class("ArtillerySelectCell",
    function()
        return cc.Layer:create()
    end
)

function ArtillerySelectCell:create(idx)
    local layer = ArtillerySelectCell.new()
    Drequire("game.artillery.ArtillerySelectCell_ui"):create(layer)
    
    local touchLayer = cc.Layer:create()
    layer:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        print("touchHandle", eventType, x, y)
        if eventType == "began" then
            return layer:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            layer:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return layer
end

function ArtillerySelectCell:refreshCell(data, idx)
    self.m_data = data

    self.unlock = self.m_data.buildUnlock and self.m_data.techUnlock and self.m_data.sagaUnlock
    self.unlock = self.m_data.greenUnlock or self.unlock
    self.ui.m_lockNode:setVisible(not self.unlock)
    self.ui.m_nameLabel:setString(getLang(self.m_data.name))
    self.ui.m_numLabel:setString(CC_CMDITOA(self.m_data.num))

    self.ui.m_picNode:removeAllChildren()
    local localPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local jsonPath = localPath .. "artillery_" .. self.m_data.id .. ".json"
    local atlasPath = localPath .. "artillery_" .. self.m_data.id .. ".atlas"

    if (CCFileUtils:sharedFileUtils():isFileExist(jsonPath) and CCFileUtils:sharedFileUtils():isFileExist(atlasPath)) then
        local aniObj = IFSkeletonAnimation:call("create", jsonPath, atlasPath)
        aniObj:setToSetupPose()
        aniObj:setAnimation(0, "animation", true)
        self.ui.m_picNode:addChild(aniObj)

        if self.m_data.id == "9022101" or self.m_data.id == "9022102" then
            self.ui.m_picNode:setPositionY(-66)   
        elseif self.m_data.id == "9022104" then
            self.ui.m_picNode:setPositionY(-52)
        else
            self.ui.m_picNode:setPositionY(-38)
        end
    end
end

function ArtillerySelectCell:onEnter()
    if self.m_data.par.artilleryId == self.m_data.id then
        self.ui.m_selectNode:setVisible(self.unlock)
    else
        self.ui.m_selectNode:setVisible(false)
    end
end

function ArtillerySelectCell:onExit()
    -- body
end

function ArtillerySelectCell:onTouchBegan(x, y)
    Dprint("ArtillerySelectCell:onTouchBegan", self.m_data.id)
    --if isTouchInside(self.m_data.touchArea, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    --end

    --return false
end

function ArtillerySelectCell:onTouchEnded(x, y)
    if ccpDistance(ccp(x, y), self.m_touchPoint) < 10 then
        if isTouchInside(self.ui.m_touchNode, x, y) then
            self.ui.m_selectNode:setVisible(self.unlock)
            if self.m_data.touchFun then
                self.m_data.touchFun(self.m_data.id)
            end
        else
            self.ui.m_selectNode:setVisible(false)
        end
    end
end

return ArtillerySelectCell