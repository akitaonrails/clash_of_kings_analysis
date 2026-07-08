--部队详情
local COSDonateSoldireInfoView = class("COSDonateSoldireInfoView", function()
    return PopupBaseView:create()
end)
COSDonateSoldireInfoView.__index = COSDonateSoldireInfoView

function COSDonateSoldireInfoView.create()
	local view = COSDonateSoldireInfoView.new()
	Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireInfoView_ui"):create(view, 0)

	if view:initView() == false then
		return nil
	end
  	return view
end

function COSDonateSoldireInfoView:initView()
    self.ui.m_flyNode:setVisible(false)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
	self.ctl = COSDataController.getInstance()
    self.ctl:reqSoldireInfo()    

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)    
    self.ui.m_touchLayer:setSwallowsTouches(true)
	return true
end

function COSDonateSoldireInfoView:onEnter()
    registerScriptObserver(self,self.refreshView,"msg.COSDonateSoldireInfoView.refreshView") 
    registerScriptObserver(self,self.getPushMsg,'msg.COSDataChange.refreshView')
end

function COSDonateSoldireInfoView:onExit()
    unregisterScriptObserver(self,"msg.COSDonateSoldireInfoView.refreshView")
    unregisterScriptObserver(self,'msg.COSDataChange.refreshView')
end

function COSDonateSoldireInfoView:refreshView(params)
    local data = dictToLuaTable(params)
    local armyList = data.userArray or {}
    self.TblData = {}    
    --player:1 代表玩家自己 0:别人
    if data.self then
        local armyList = data.self.armyList
        local name = data.self.name
        local column = math.ceil( #armyList/2 )
        local tempTbl = {armyList = armyList,player = 1,name = name,isOpen = true,column = column, parent = self}
        table.insert( self.TblData, tempTbl )       
    end
    local others = data.userArray or {}

    for k, v in pairs(others) do
        v.parent = self
        table.insert( self.TblData,v)
    end    
    self.ui:setTableViewDataSource("m_tableview",self.TblData)
end

-- 点击关闭
function COSDonateSoldireInfoView:onClickBack(  )
	PopupViewController:call("removePopupView", self)
end

function COSDonateSoldireInfoView:onTouchBegan(x, y)
	self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end    
	return true
end

function COSDonateSoldireInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:onClickBack()
    end
end

function COSDonateSoldireInfoView:showArmyList(idx,isOpen,column)
    if idx+1 > #self.TblData then
        return
    end
    local cellData = self.TblData[idx+1]
    cellData.isOpen = isOpen
    cellData.column = column
    local offset = self.ui.m_tableview:getContentOffset()
    if not isOpen then
        offset.y = offset.y + 120*column
    else
        offset.y = offset.y - 120*column
    end
    self.ui.m_tableview:reloadData()
    self.ui.m_tableview:setContentOffset(offset)
end

function COSDonateSoldireInfoView:cellSizeForTable(tbl,idx)
    local wid = 570
    local hei = 70
    local offY = 120
    local cellData = self.TblData[idx+1]
    local column = cellData.column or 0
    local isOpen = cellData.isOpen or false
    if isOpen then
        hei = hei + offY * column
    end
    return wid,hei
end

function COSDonateSoldireInfoView:getPushMsg(dict)
    self.ui.m_flyNode:setVisible(false)
    self.ui.m_flyNode:stopAllActions()
    if dict == nil then
        return
    end
    local data = dictToLuaTable(dict)

    local num = tonumber(data.n) or 0
    if num > 0 then  
        self.ui.m_flyLabel:setString(getLang("182213",tostring(num)))
        self.ui.m_flyNode:setVisible(true)
        self.ui.m_flyNode:setPositionY(200)
        local move_to = cc.MoveTo:create(1.2,ccp(0,380))
        local scale_to = cc.ScaleTo:create(0.1,1.3,1.3)
        local scale_back = cc.ScaleTo:create(1.0,1,1)
        local function callBack()
            self.ui.m_flyNode:setVisible(false)
        end
        local callFunc1 = cc.CallFunc:create(callBack)
        local spwan = cc.Spawn:create(move_to,scale_to)
        local seq = cc.Sequence:create(spwan,scale_back,callFunc1)
        self.ui.m_flyNode:runAction(seq)
    end

end

return COSDonateSoldireInfoView