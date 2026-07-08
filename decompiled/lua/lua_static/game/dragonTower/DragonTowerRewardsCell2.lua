DragonTowerRewardsCell2 = class("DragonTowerRewardsCell2",
    function()
        return cc.Layer:create()
    end
)

function DragonTowerRewardsCell2:create(param)
    local view = DragonTowerRewardsCell2.new()
    Drequire("game.dragonTower.DragonTowerRewardsCell2_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function DragonTowerRewardsCell2:initView()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        print("DragonTowerRewardsCell2 touchHandle", eventType, x, y)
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
    self.ui.m_rootNode:setVisible(false)
    self.isDeploy = false
    
    return true
end

function DragonTowerRewardsCell2:refresh(_type)

    if _type then
        self.ui.m_rootNode:setVisible(true)

        self.ui.m_arrow:setRotation(90)
        if self.ui.m_pNodeTop:getPositionY()==0 then
            self.ui.m_pNodeTop:setPositionY(435)
        end
    else
        self.ui.m_arrow:setRotation(0)
        self.ui.m_rootNode:setVisible(false)
        self.ui.m_pNodeTop:setPositionY(0)
    end
end

function DragonTowerRewardsCell2:onClickShow()
    self.isDeploy = not self.isDeploy
    self:refresh(self.isDeploy)
    self.father:onTouched(self.m_idx)
end

function DragonTowerRewardsCell2:refreshCell(info,idx)
    if info == nil then
        return
    end
    self.father = info.view
    self.m_idx = idx
    -- self.isDeploy = false
    if info.isOpen ==1 then
        self.isDeploy = true
    else
        self.isDeploy = false
    end
    self.easyList = info.easy  --奖励内容
    self.mediumList = info.medium
    self.hardList = info.hard
    self.speEasyList = info.spe_easy
    self.speMediumList = info.spe_medium
    self.speHardList = info.spe_hard
    local level = (self.m_idx+1)*5
    self.ui.m_topLabelTitle:setString(getLang("4200119",level-4,level))
         
    self.ui.m_easyLabel:setString(getLang("4200120"))
    self.ui.m_mediumLabel:setString(getLang("4200121"))
    self.ui.m_hardLabel:setString(getLang("4200122"))

    self.ui.m_easyLabel1:setString(getLang("4200120"))
    self.ui.m_mediumLabel1:setString(getLang("4200121"))
    self.ui.m_hardLabel1:setString(getLang("4200122"))
    self.ui.m_title2:setString(getLang("4200123",level))
    if self.isDeploy then  
        self:setRewardsNodeData(self.ui.m_easyTableView,self.easyList, "m_easyTableView")
        self:setRewardsNodeData(self.ui.m_mediumTableView,self.mediumList, "m_mediumTableView")
        self:setRewardsNodeData(self.ui.m_hardTableView,self.hardList, "m_hardTableView")

        self:setRewardsNodeData(self.ui.m_speEasyTableView,self.speEasyList, "m_speEasyTableView")
        self:setRewardsNodeData(self.ui.m_speMediumTableView,self.speMediumList, "m_speMediumTableView")
        self:setRewardsNodeData(self.ui.m_speHardTableView,self.speHardList, "m_speHardTableView")
    end
    self:refresh(self.isDeploy)
end

function DragonTowerRewardsCell2:setRewardsNodeData(node,table, tableViewStr)
    if nil == node or 0 == #table then
        return
    end
    -- node:removeAllChildren()
    self.ui:setTableViewDataSource(tableViewStr, table)
end

function  DragonTowerRewardsCell2:getRewardsInfo(type,level)
 
end

function DragonTowerRewardsCell2:onTouchBegan(x, y)
    if not self:isVisible(true) then
        return false
    end
    self.m_touchPos = ccp(x, y)
    return isTouchInside(self.ui.m_topLayer, x, y) 
end

function DragonTowerRewardsCell2:onTouchMoved(x, y)
  
end

function DragonTowerRewardsCell2:onTouchEnded(x, y)
    local distance = ccpDistance(self.m_touchPos, ccp(x, y))
    if distance > 20 then return end
    if isTouchInside(self.ui.m_topLayer, x, y) then
        self:onClickShow()
    end
end

function DragonTowerRewardsCell2:onEnter( ... )
    -- body
end

function DragonTowerRewardsCell2:onExit()
    -- body
end

return DragonTowerRewardsCell2