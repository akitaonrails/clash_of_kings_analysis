
local OLegendMPointListView = class("OLegendMPointListView",cc.Layer)
local OLegendMPointCell = class("OLegendMPointCell",cc.Layer)
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_Controller = require('game.OutlandLegend.OutlandLegendController').getInstance()
function OLegendMPointListView:create(areaId) --目前没用 这个是赛季用的 后面需要过滤
    local view = OLegendMPointListView.new()
     Drequire("game.OutlandLegend.mapUi.OLegendMPointListView_ui"):create(view, 0)
	if view:initView(areaId) == false then
		return nil
	end
  	return view
end


function OLegendMPointListView:ctor()
    
end

--miniMap
function OLegendMPointListView:initView(areaId)
   
	registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
	self.selectId = 1
    self.areaId = areaId
	
	self.mapMode = OL_MapController:getMapModule()
     
	self.m_searchName = ""

   -- self:initSearchNode()
    return true
end
function OLegendMPointListView:cleanData()
    self.m_searchName = ""
    self.m_editBox:call("setPlaceHolder", getLang("52903264"))
end 

function OLegendMPointListView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
	if  isTouchInsideVis(self.ui.m_pScale9Sprite6,x,y) then 
		return true
	end 

    return false 
end

function OLegendMPointListView:onTouchMoved(x, y)

end

function OLegendMPointListView:onTouchEnded(x, y)

    
end 

function OLegendMPointListView:setMapData()
    self.rootMapList = {}
    self.viewMapList = {}

    local mapList =  OL_MapController:getMapPointData(OL_Controller.m_OLAreaId)

    for _ , v in pairs(mapList) do 
        if v.status == OL_MapController.MPointState.LOCKED or  v.status == OL_MapController.MPointState.UNLOCKED then 
            self.rootMapList[#self.rootMapList + 1] = v
        end 
    end 

	table.sort(self.rootMapList,function(a,b) 
        if tonumber(a.status) > tonumber(b.status) then 
            return true
        elseif tonumber(a.status) < tonumber(b.status) then
            return false 
        else  
            return tonumber(a.baseData.point_Id) < tonumber(b.baseData.point_Id)
        end 
         
    end)
     
    self.selectId = 1
    for index = 1,#self.rootMapList do 

        if OL_Controller.currPointId == self.rootMapList[index].baseData.point_Id then 
            self.selectId = index
        end 
        
    end 
    self.viewMapList =  self.rootMapList
end 

function OLegendMPointListView:updateView()
	self:setMapData()
	self:initTableView()
end 
function OLegendMPointListView:onEnter()
    self:updateView()
end 


function OLegendMPointListView:initSearchNode()

    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = InputFieldMultiLine:call("create", editSize, "BG_danse04.png", 24)
    self.m_editBox:call("setAddH", 5)
    self.m_editBox:call("setMaxChars", 68)
    self.m_editBox:call("setLineNumber", 1)  
    self.m_editBox:call("setMoveFlag", true)
    self.m_editBox:call("setcalCharLen", true)
    self.m_editBox:call("setOnlySingleLine", true)
    self.m_editBox:call("setPlaceHolder", getLang("52903264"))

    local editNode = tolua.cast(self.m_editBox, "cc.Node")
    if editNode then
        editNode:setPosition(ccp(0, 0))
        editNode:setAnchorPoint(ccp(0, 0))
        self.ui.m_editNode:addChild(editNode)
    end

    tolua.cast(self.m_editBox, "InputFieldMultiLine")

end


function OLegendMPointListView:onExit()

end 


function OLegendMPointListView:initTableView()
     
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function OLegendMPointListView:tableCellAtIndex(tab, idx)

	local luaIdx = idx + 1
    if luaIdx > #self.viewMapList then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = OLegendMPointCell:create()
		local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:cellAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:updateSelect(false) 
            end
            self.selectId = index
			 local point_Id = self.viewMapList[self.selectId].baseData.point_Id
			gNotifierCenter:trigger("outlandLegend_select_map_point",point_Id)
        end
        cell:setSelectFun(setSelect)

    end
    cell:refreshCell(self.viewMapList[luaIdx],luaIdx,self.selectId)
    return cell
end

function OLegendMPointListView:numberOfCellsInTableView(tab)
    return #self.viewMapList
end

function OLegendMPointListView:cellSizeForTable(tab, idx)
    return 310, 80
end

function OLegendMPointListView:onButtonClean()
	self.m_searchName = ""
    self.m_editBox:call("setText", "")
	self.viewMapList = self.rootMapList
	self.m_tableView:reloadData()
end 

function OLegendMPointListView:onClickSearch()
	self.m_searchName = self.m_editBox:call("getText")
	
	
	if self.m_searchName == "" then 
		return
	end 

	self.viewMapList = {}

	for k,v in pairs(self.rootMapList) do 

	   local name = getLang(v.baseData.area_name)
	   local nameFilter = string.find(name, self.m_searchName)

	   if nameFilter then 
		table.insert(self.viewMapList,v)
	   end 
	end 

	self.m_tableView:reloadData()
end 
-------------------------------------------------------------
function OLegendMPointCell:create()
	  
    local view = OLegendMPointCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendMPointCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function OLegendMPointCell:init()

	self:initTouchHandle()

	return true 
end 

function OLegendMPointCell:initTouchHandle()

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

end 
function OLegendMPointCell:refreshCell(params,index,selectId)

     self.config = params.baseData
	 self.index = index 
	 
     if self.config.point_Id == "1001" then 
        Dprint()
     end 
	 self:updateSelect(self.index == selectId)
     
	 self.ui.m_pMarqueeName:setString(getLang(self.config.area_name))
	--self.ui.m_pMarqueeName:setString(self.config.point_Id)
     local color = (self.index == selectId) and cc.c3b(255,245,187) or cc.c3b(163,166,171)
     self.ui.m_pMarqueeName:setColor(color)
    self.ui.m_pNodeIcon:removeAllChildren()

   
    if params.status == OL_MapController.MPointState.LOCKED then 

        local img = CCLoadSprite:createSprite(self.config.area_icon..".png")  
        CCCommonUtilsForLua:call("setSpriteGray",img,true)--蛋糕置灰
        img:setScale(0.48)
        self.ui.m_pNodeIcon:addChild(img)

    elseif params.status == OL_MapController.MPointState.UNLOCKED or params.status == OL_MapController.MPointState.UNLOCKED_CAN_PLAY then 

        local img = CCLoadSprite:createSprite(self.config.area_icon..".png")  
        img:setScale(0.48)
        self.ui.m_pNodeIcon:addChild(img)
    elseif params.status == OL_MapController.MPointState.UNACAILBLE then

        local img = CCLoadSprite:createSprite("ui_oLegend_witansuo.png")  
        img:setScale(0.48)
        self.ui.m_pNodeIcon:addChild(img)

    elseif params.status == OL_MapController.MPointState.LOCKED_CANNOT_PLAY then
       
        local img = CCLoadSprite:createSprite(self.config.area_icon..".png")  
        img:setScale(0.48)
        CCCommonUtilsForLua:call("setSpriteGray",img,true)--蛋糕置灰
        self.ui.m_pNodeIcon:addChild(img)
         
        local img1 = CCLoadSprite:createSprite("ui_oLegend_suo.png")  
        img1:setScale(0.48)
        self.ui.m_pNodeIcon:addChild(img1)
       
    end 

	
end 
function OLegendMPointCell:setSelectFun(fun)
	self.selectFun = fun
end 
function OLegendMPointCell:updateSelect(isSelect)

	self.ui.m_pSpriteBg:setVisible(not isSelect)
	self.ui.m_pSpriteBg1:setVisible( isSelect)
    
    local color = (isSelect) and cc.c3b(255,245,187) or cc.c3b(163,166,171)
    self.ui.m_pMarqueeName:setColor(color)

end 
function OLegendMPointCell:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
	if  isTouchInsideVis(self.ui.m_pLayerTouch,x,y) then 
		return true
	end 
    return false  
end

function OLegendMPointCell:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function OLegendMPointCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

	if self.selectFun then 
		self.selectFun(self.index)
	end 

	self: updateSelect(true)

end 

return OLegendMPointListView