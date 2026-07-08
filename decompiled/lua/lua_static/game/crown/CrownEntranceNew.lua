
local CrownEntranceNew = class("CrownEntranceNew", 
	function()
        return cc.Layer:create()
	end
	)
CrownEntranceNew.__index =  CrownEntranceNew

function CrownEntranceNew:create()
 local view = CrownEntranceNew.new()
    Drequire("game.crown.CrownEntranceNew_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function CrownEntranceNew:initView()
	dump("CrownEntranceNew:initView+++")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    self.crownManager = require("game.crown.CrownManager")
    return true
end

function CrownEntranceNew:updateView()
    local sourceData = self.crownManager.getCrownSamllCellData(self.crownManager.usedForType_Entrance)
    -- dump(sourceData, "sourceData+++",10)
    if #sourceData > 2 then 
        self.ui:setTableViewDataSource("m_crownTableView", sourceData)
        self.ui.m_nodeLeft:setVisible(#sourceData > 3)
        self.ui.m_nodeRight:setVisible(#sourceData > 3)
        if #sourceData == 3 then 
            self.ui.m_nodeCrownMain:setPositionX(25)
        end
    else
        self:addSamllCrowns(sourceData)
    end
end

function CrownEntranceNew:addSamllCrowns(sourceData)
    self.ui.m_nodeLeft:setVisible(false)
    self.ui.m_nodeRight:setVisible(false)
    for k=1,#sourceData do 
        local crownMainNode = self.ui["m_nodeCrown"..k]
        if crownMainNode then 
            crownMainNode:removeAllChildren()
            local node = Drequire("game.crown.CrownSmallCell"):create()
            if node then 
                node:refreshCell(sourceData[k])
                node:ignoreAnchorPointForPosition(false)
                node:setAnchorPoint(0.5,0.5)
                crownMainNode:addChild(node)
            end
        end
    end
end

function CrownEntranceNew:onEnter()
    self:updateView()
    registerScriptObserver(self, self.updateView, "crown.active")
    registerScriptObserver(self, self.updateView, self.crownManager.msg_getunlockCrownCommand)
end

function CrownEntranceNew:onExit()
    unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, self.crownManager.msg_getunlockCrownCommand)
end

function CrownEntranceNew:onLeftBtnClicked()
    
end

function CrownEntranceNew:onRightBtnClicked()

end

return CrownEntranceNew



