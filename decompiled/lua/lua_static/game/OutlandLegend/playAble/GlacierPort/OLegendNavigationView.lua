-- 地图导航界面
local OLegendNavigationView = class("OLegendNavigationView",PopupBaseView)
local OLegendNavigationCell = class("OLegendNavigationCell",cc.Layer)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

function OLegendNavigationView:create(params)

    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")
    local view = OLegendNavigationView.new()
    Drequire("game.OutlandLegend.playAble.GlacierPort.OLegendNavigationView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

--miniMap
function OLegendNavigationView:initView(params)
   self.ui.m_pLabelTittle:setString(getLang("52902700"))
   self.chooseIndex = 1
   self.itemCellArr = {}
   self.navigationCfg =  OL_Controller:getOutlandLegendModle():getOutlandNavigationConfig()
   self:registerTouch()
   self:initWarTableView()
   self:refreshCellInfo(self.chooseIndex)

   return true
end

function OLegendNavigationView:refreshCellInfo(chooseIndex)
    self.chooseIndex = chooseIndex
    local cellData = self.navigationCfg[chooseIndex]
    self.ui.m_infoLabel:setString(getLang(cellData.des))
    for index, node in ipairs(self.itemCellArr) do
        if index == chooseIndex then
            node:setSelectStatus(true)
        else
            node:setSelectStatus(false)
        end
    end
end

-- 出航
function OLegendNavigationView:onButtonGo()
    -- body
end

function OLegendNavigationView:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
end

function OLegendNavigationView:onTouchBegan( x,y )
    --可解锁
    return true  
end 

function OLegendNavigationView:onTouchEnded(x, y)

	if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end

end 

function OLegendNavigationView:onTouchMoved(x, y)

end

function OLegendNavigationView:onEnter()
    gNotifierCenter:listen("OLegendNavigationCell_chooseMap", self.refreshCellInfo, self)
end 

function OLegendNavigationView:onExit()
    gNotifierCenter:ignore("OLegendNavigationCell_chooseMap", self.refreshCellInfo, self)
end 

function OLegendNavigationView:onButtonClose()
    self:call("closeSelf")
end 

function OLegendNavigationView:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 


function OLegendNavigationView:cellSizeForTable(tab, idx)
    local luaIndex  = idx + 1
	local itemData =  self.navigationCfg[luaIndex]
	return 480,130
end 

function OLegendNavigationView:tableCellAtIndex(tab, idx)

	if idx >= #self.navigationCfg then return end
    local luaIndex  = idx +1 

	local itemData =  self.navigationCfg[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = OLegendNavigationCell:create() --默认为0
        self.itemCellArr[luaIndex] = cell
	end

	cell:refreshCell(itemData,luaIndex,self.chooseIndex)

	return cell

end 

function OLegendNavigationView:numberOfCellsInTableView()
    return table.nums(self.navigationCfg)
end 

---------------------OLegendNavigationCell-----------------------

function OLegendNavigationCell:create()
	  
    local view = OLegendNavigationCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendNavigationCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function OLegendNavigationCell:init()

	return true 
end 

function OLegendNavigationCell:refreshCell(params,luaIndex,chooseIndex)
    self.index = luaIndex
	self.ui.m_mapName:setString(getLang(params.name))

    local function onButtonChoose()
        gNotifierCenter:trigger("OLegendNavigationCell_chooseMap",self.index)
    end
    self.ui.m_btnChoose:addHandleOfControlEvent(onButtonChoose, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    if self.index == chooseIndex then
        self.ui.m_selectSpr:setVisible(true)
    end

    -- local tbl  = {}

    -- if data then 
    --     equipment.count =  tonumber(data.info.count) 
    --     equipment.uuid = data.info.uuid
    --     tbl = {itemId = equipment.itemId,type = 9, num = data.info.count}
    --     self.ui.m_pLabelNumIntelligence:setString(equipment.count)
    -- else 
    --     equipment.count = 0
    --     tbl = {itemId = equipment.itemId,type = 9, num = 0}
    --     self.ui.m_pLabelNumIntelligence:setString(0)
    -- end 
    -- LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeItem,64, nil,nil, nil, false)
    -- self.ui.m_picNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    -- local img = CCLoadSprite:call("loadResource", monsterIcon..".png")
    -- self.ui.m_groupIcon:setSpriteFrame(img)
end 

function OLegendNavigationCell:setSelectStatus(status)
    self.ui.m_selectSpr:setVisible(status)
end 

return OLegendNavigationView