local ArmyReformSelectCell = class("ArmyReformSelectCell",function ( )
    return CCTableViewCell:create()
end)

function ArmyReformSelectCell:create()
    local cell = ArmyReformSelectCell.new()
    Drequire("game.productionSoldier.armysReform.ArmyReformSelectCell_ui"):create(cell)
    cell:registerEvent()
    return cell
end

function ArmyReformSelectCell:registerEvent()
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(false)

    local parNode = cc.Node:create()
    parNode:setTag(3)
    parNode:setScale(1.2)
    self.ui.m_particleNode:removeAllChildren()
    self.ui.m_particleNode:addChild(parNode)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local plistPath = rootPath .. "skinparticle/"
    local itemSize = 999
    local tblParticle = {
        {"4zhounian_1.plist", itemSize*0.5, itemSize*0.5-10},
        -- {"4zhounian_2.plist", itemSize*0.5, itemSize*0.5},
        {"4zhounian_3.plist", itemSize*0.5, itemSize*0.5},
        {"4zhounian_4.plist", itemSize*0.5, itemSize*0.5}
    }
    for k, v in pairs(tblParticle) do
        local particle = ParticleController:call("createParticleForLua", plistPath .. v[1])
        if particle then
            parNode:addChild(particle)
        end
    end

end

function ArmyReformSelectCell:onTouchBegan(x,y)
    self.onTouch = nil
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = ccp(x,y)
        return true
    end    
end

function ArmyReformSelectCell:onTouchMoved(x,y)

end

function ArmyReformSelectCell:onTouchEnded(x,y)
    if self.onTouch and ccpDistance(self.onTouch, cc.p(x, y)) < 10 and isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = nil
        self:onClickSelf()
    end       
end

function ArmyReformSelectCell:refreshCell(info,idx)
    self.m_info = info
    self.parent = info.parent
    self.index = info.index
    self.isSelected = self.index == self.parent.selectIndex
    if self.isSelected then
        self.ui.m_rootNode:setScale(1.23)
        self.ui.m_particleNode:setVisible(true)
    else
        self.ui.m_rootNode:setScale(1.0)
        self.ui.m_particleNode:setVisible(false)
    end
    self.originArmyId = info[1].arms_id    
    self.armyInfo = GlobalData:call("getArmyInfoById", self.originArmyId)
    local icon = nil              
    icon = SoldierIconCell:call("create", self.armyInfo:call("getHeadIcon"), 110,self.originArmyId,true,0,false)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)
    local count = self.armyInfo:getProperty("free")
    self.ui.m_num:setString(CC_CMDITOA(count))
end

function ArmyReformSelectCell:onClickSelf()
    if self.isSelected then
        return
    end
    self.isSelected = true
    self.parent:updateSelectIndex(self.index)
end

return ArmyReformSelectCell