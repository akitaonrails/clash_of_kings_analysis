--战场预览
local FactionWarzoneNode = class('FactionWarzoneNode', function()
    return CCNode:create()
end)

local FactionWarzoneCell = class('FactionWarzoneCell', function()
    return CCLayer:create()
end)

local  ctl =  require('game.NewWorld.FactionController').getInstance()
function FactionWarzoneNode:create(params)
    local view = FactionWarzoneNode.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FactionWarzoneNode.ccbi",0,nil,true, {"onControlView"})
    if view:initView(params) then
        return view
    end
    return ret
end

function FactionWarzoneNode:initView(params)
    self.mGroupId  = params.groupId
    self.warZhoneList = ctl:getKingdomMapConfig()
    self.size = params.size 
    local config, selectId  =  ctl:getSelfServerConfig(self.mGroupId)
    self.ui.m_pLabelViewName:setString(getLang(config.name))

    self.ui.m_pSpriteClose:setVisible(false)
    self.ui.m_pSpriteOpen:setVisible(true)
    --self:updateView(config)
    self.selectId = selectId
    self.isView = false 
    self.ui.m_pNodeMap:setVisible(self.isView)
    
    self:updateBackView(params.size)
    self:m_pScale9SpriteBack(params.size,#self.warZhoneList)
    self.ui.m_pSpriteOpen:setPositionX(params.size.x/2 - 20)
    self.ui.m_pSpriteClose:setPositionX(params.size.x/2 - 20)

    self:updateHelpTable()

    local function touchHandle( eventType, x, y )
		if eventType == "began" then
             if  isTouchInsideVis(self.ui.m_pLayerTouch, x, y)  then 
                return true 
             else 
                self:updateView(false)
             end 
            return false
		elseif eventType == "moved" then
		else
		end
	end
	self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
	self.ui.m_pLayerTouch:setTouchEnabled(true)
	self.ui.m_pLayerTouch:setSwallowsTouches(true)

    gNotifierCenter:listen("MSG_CHANGE_UI", self.changeUI, self) 
    return true
end

function FactionWarzoneNode:updateBackView(size)
    local  mbackImgWidth =  self.ui.m_pSpriteImg:getContentSize().width 
    local  mbackImgHeight = self.ui.m_pSpriteImg:getContentSize().height
    local sx =  size.x / mbackImgWidth
    local sy =  size.y / mbackImgHeight
    self.ui.m_pNodeView:setScaleX(sx)
    self.ui.m_pNodeView:setScaleY(sy)
end 

function FactionWarzoneNode:m_pScale9SpriteBack(size,num)
    local   width =  size.x 
    local  mNum  = math.min(5,num)
    local  height =  32 *  mNum + 20

    local size = cc.size(width,height)
    local sizeTouch =  cc.size(width,height + 32)
    self.ui.m_pScale9SpriteBack:setContentSize(size)
    self.ui.m_pNodeAearList:setContentSize(size)
    self.ui.m_pLayerTouch:setContentSize(sizeTouch)
    self.ui.m_pLayerColor15:setContentSize(size)
end 

function FactionWarzoneNode:updateView(config)
    self.ui.m_pLabelViewName:setString(getLang(config.name))
end 

function FactionWarzoneNode:setChangeSelectFunc(func)
    self.changeSelect =  func
end 

function FactionWarzoneNode:changeUI()
    self:updateView(false)
end 

function FactionWarzoneNode:onCleanup()
   
    gNotifierCenter:ignore("MSG_CHANGE_UI", self.changeUI, self) 
end

function FactionWarzoneNode:updateView(isview)
    self.ui.m_pSpriteClose:setVisible(isview)
    self.ui.m_pSpriteOpen:setVisible(not isview)
    self.ui.m_pNodeMap:setVisible(isview)
    self.ui.m_pLayerTouch:setVisible(isview)
    self.isView = isview
end 

function FactionWarzoneNode:onControlView()
    self.isView =  not self.isView
    self:updateView(self.isView)
end 

function FactionWarzoneNode:updateHelpTable()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeAearList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW) 
       -- self.m_tableView:registerScriptHandler(function(tab) self:scrollViewDidScorll(tab) end,cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.ui.m_pNodeAearList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end

function FactionWarzoneNode:tableCellAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.warZhoneList then return end
    local cell = tab:dequeueCell()
    local itemData = self.warZhoneList[luaIdx]
    if not cell then 
        cell = FactionWarzoneCell:create(self.size.x) 
        local function setSelect(index)
            if (index) == self.selectId then
                return 
            end
            if not self.isView then
                return 
            end
            cell:setViewSelect(true) 
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                cell:setViewSelect(false) 
            end
            self.selectId = index
            self:updateBySet()
        end
        cell:setSelectFun(setSelect)
    end   
    cell:refreshCell(itemData,luaIdx,self.selectId == luaIdx )
	return cell
end

function FactionWarzoneNode:updateBySet()
    local config = self.warZhoneList[self.selectId] 
    self.ui.m_pLabelViewName:setString(getLang(config.name))
    if  self.changeSelect then 
        self.changeSelect(config)
    end 
end

function FactionWarzoneNode:onSureBtn()
end

function FactionWarzoneNode:numberOfCellsInTableView(tabView)
	return #self.warZhoneList
end

function FactionWarzoneNode:cellSizeForTable()
    return self.size.width, 32
end

function FactionWarzoneCell:create(params)
    local view = FactionWarzoneCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FactionWarzoneCell.ccbi",0,nil,true, nil)
    if view:initView(params) then
        return view
    end
    return nil
end

function FactionWarzoneCell:initView(params)
    self.ui.m_pSpriteSelect:setVisible(false)
    
    self.width = params
    self.ui.m_pNodeRoot:setPositionX(self.width/2)
    self.ui.m_pNodeRoot:setPositionY(8)
    
   
    self.ui.m_pSpriteSelect:setContentSize(cc.size(self.width - 10,30))
    self.ui.m_pSpriteTouch:setContentSize(cc.size(self.width - 10 ,30))
    -- self.ui.m_pSpriteSelect:setPositionX(self.width/2)
    -- self.ui.m_pSpriteTouch:setPositionX(self.width/2)
    
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

    return true
end 

function FactionWarzoneCell:refreshCell(config,index,isView)
    self.config = config
    self.index = index
    self.ui.m_pSpriteSelect:setVisible(isView)

    self.ui.m_pLabelTTF5:setString(getLang(config.name))
end 

function FactionWarzoneCell:setSelectFun(func)
    self.setSelectDelegate = func
end 

function FactionWarzoneCell:setViewSelect(select)
    self.ui.m_pSpriteSelect:setVisible(select)
end

function FactionWarzoneCell:getConfig()
    return self.config
end 

function FactionWarzoneCell:onTouchBegan(x, y) 
    if (isTouchInside(self.ui.m_pSpriteTouch, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end
    return false
end 

function FactionWarzoneCell:onTouchEnded(x, y)  
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    if self.setSelectDelegate then
        self.setSelectDelegate(self.index)
    end
end

return FactionWarzoneNode