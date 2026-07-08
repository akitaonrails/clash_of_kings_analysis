-- 直接升级node
local DirectUpNode = class("DirectUpNode", cc.Node)

function DirectUpNode:create(params)
	local node = DirectUpNode.new(params)
	utils.getExtendClass( "Template_ui" ):create(node,"DirectUpNode.ccbi",0,nil,true,{"onClickDirectUp"})
	if node:initNode(params) then
        return node
    end
end

function DirectUpNode:initNode(params)
    self.data = params or {}
    if not params then return end
	local upCostStr = self.data.directCostStr or ""
    self.upCostStr = upCostStr

    local showDirectUp = not string.isNilOrEmpty(upCostStr)
    self.ui.m_directUpNode:setVisible(showDirectUp)
    if showDirectUp then
        local arr1 = upCostStr:split(";")
        self.directUpNeedId = tonumber(arr1[1]) or 0
        self.directUpNeedCount = tonumber(arr1[2]) or 0
        self:refreshItem()
    end

	return true
end

function DirectUpNode:refreshItem()
	local directUpItemCount = 0
    local _tInfo = ToolController:call("getToolInfoByIdForLua", self.directUpNeedId)
    if _tInfo then
        self.ui.m_directUpSp:setSpriteFrame(CCLoadSprite:call("loadResource", _tInfo:getProperty("icon") .. ".png"))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_directUpSp, 60, true)
        directUpItemCount = _tInfo:call("getCNT")
    end
    self.directUpItemCount = directUpItemCount
    self.ui.m_directUpCount:setString("x"..CC_ITOA_2K(self.directUpNeedCount))
    self.counstEnough = directUpItemCount >= self.directUpNeedCount

    if self.data.canUpFunc then 
        self.isCanDirectUp = (self.data.canUpFunc() and  self.counstEnough)
    else 
        self.isCanDirectUp  =  self.counstEnough
    end 
    
     
    if self.counstEnough then
        self.ui.m_directUpCount:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_directUpCount:setColor(cc.c3b(150, 58, 58))
    end

    local spName = self.isCanDirectUp and "Common666_icon_directup_1.png" or "Common666_icon_directup_2.png"
    self.ui.m_directSpr:setSpriteFrame(CCLoadSprite:call("loadResource", spName))
end

function DirectUpNode:onClickDirectUp()
    if self.isCanDirectUp then
        if self.data.confirmFunc then
            self.data.confirmFunc()
        end
    else
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.directUpNeedId))
    end
end

function DirectUpNode:onEnter()
    registerScriptObserver(self, self.refreshItem, MSG_TOOL_CHANGE)
end

function DirectUpNode:onExit()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

return DirectUpNode