--联盟旗帜

local SBFRankWarzoneNode = class('SBFRankWarzoneNode', function()
    return CCNode:create()
end)

local SBFRankWarzoneCell = class('SBFRankWarzoneCell', function()
    return CCLayer:create()
end)

local  ctl =  require('game.NewWorld.FactionController').getInstance()


--viewList {
--cellViewString 
--cellRealKey
--}

--changeEventKey 
function SBFRankWarzoneNode:create(params)
    local view = SBFRankWarzoneNode.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SBFRankWarzoneNode.ccbi",0,nil,true, {"onControlView"})
    if view:initView(params) then
        return view
    end
    return ret
end


function SBFRankWarzoneNode:m_pScale9SpriteBack(mNum)  --这里需
    
    
    local  height =  32 *  mNum + 10
    local  width =  self.ui.m_pScale9Sprite9:getContentSize().width 
    local size = cc.size(width,height)
    local sizeTouch =  cc.size(width,height + 32)
    self.ui.m_pScale9Sprite9:setContentSize(size)
    self.ui.m_pNodeAearList:setContentSize(size)
    self.ui.m_pLayerTouch:setContentSize(sizeTouch)
end 

function SBFRankWarzoneNode:initView(params)
    
    
    self.warZhoneList = params.arr

    local choseData = self.warZhoneList[params.choseIndex]
    self.ui.m_pLabelViewName:setString(choseData.valueString)
    
    self.selectId =  params.choseIndex
    self.ui.m_pSpriteClose:setVisible(false)
    self.ui.m_pSpriteOpen:setVisible(true)
 
    self:m_pScale9SpriteBack(#self.warZhoneList)
    self:updateHelpTable()
     
    self.isView = false 
    self.ui.m_pNodeMap:setVisible(self.isView)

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

    return true
end

function SBFRankWarzoneNode:updateView(config)  --这里需
     
    self.ui.m_pLabelViewName:setString(getLang(config.name))

end 

function SBFRankWarzoneNode:setChangeSelectFunc(func)
    self.changeSelect =  func
end 


function SBFRankWarzoneNode:onCleanup()
   
  --     gNotifierCenter:ignore("MSG_CHANGE_UI", self.changeUI, self) 
end

function SBFRankWarzoneNode:updateView(isview)

    self.ui.m_pSpriteClose:setVisible(isview)
    self.ui.m_pSpriteOpen:setVisible(not isview)
     
    self.ui.m_pNodeMap:setVisible(isview)
    self.ui.m_pLayerTouch:setVisible(isview)
    self.isView = isview
    
end 

function SBFRankWarzoneNode:onControlView()
   
    self.isView =  not self.isView
    self:updateView(self.isView)

    --更新
end 

function SBFRankWarzoneNode:updateHelpTable()
	-- body
    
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


function SBFRankWarzoneNode:tableCellAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.warZhoneList then return end
    
    local cell = tab:dequeueCell()
    local itemData = self.warZhoneList[luaIdx]

    if not cell then 
        cell = SBFRankWarzoneCell:create(luaIdx) 
        local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                -- body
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
function SBFRankWarzoneNode:updateBySet()
     
    local config = self.warZhoneList[self.selectId] 
    self.ui.m_pLabelViewName:setString(config.valueString)

    if  self.changeSelect  then 

        self.changeSelect(config)
    end 
end

function SBFRankWarzoneNode:onSureBtn()
     
   
    
end

function SBFRankWarzoneNode:numberOfCellsInTableView(tabView)
	return #self.warZhoneList
end


function SBFRankWarzoneNode:cellSizeForTable()
    return 120, 31
end

function SBFRankWarzoneCell:create(params)
    local view = SBFRankWarzoneCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SBFRankWarzoneCell.ccbi",0,nil,true, nil)
    if view:initView(params) then
        return view
    end
    return nil
end

function SBFRankWarzoneCell:initView(params)
    self.ui.m_pSpriteSelect:setVisible(false)
    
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

function SBFRankWarzoneCell:refreshCell(config,index,isView)
    self.config = config
    self.index = index
    self.ui.m_pSpriteSelect:setVisible(isView)

    self.ui.m_pLabelTTF5:setString(self.config.valueString)
end 

function SBFRankWarzoneCell:setSelectFun(func)
    self.setSelectDelegate = func
end 


function SBFRankWarzoneCell:setViewSelect(select)
    self.ui.m_pSpriteSelect:setVisible(select)

end

function SBFRankWarzoneCell:getConfig()
    return self.config
end 

function SBFRankWarzoneCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_pSpriteTouch, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function SBFRankWarzoneCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
    if self.setSelectDelegate then
        -- body
        self.setSelectDelegate(self.index)
    end
    
    self.ui.m_pSpriteSelect:setVisible(true)
end

return SBFRankWarzoneNode